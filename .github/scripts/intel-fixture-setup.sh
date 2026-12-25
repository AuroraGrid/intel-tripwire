#!/usr/bin/env bash
set -euo pipefail
# Hosted disposable job only. Trusted package installation precedes this step.
test "${RUNNER_OS:-}" = Linux
test "${GITHUB_ACTIONS:-}" = true
sudo useradd --system --user-group --create-home intel-broad-ci
uid="$(id -u intel-broad-ci)"
root="$(mktemp -d /tmp/intel-broad-fixture.XXXXXX)"
git -C "$GITHUB_WORKSPACE" archive HEAD | tar -x -C "$root"
sudo chown -R intel-broad-ci:intel-broad-ci "$root"
sudo iptables -I OUTPUT 1 -m owner --uid-owner "$uid" -j REJECT
sudo iptables -I OUTPUT 1 -m owner --uid-owner "$uid" -o lo -j ACCEPT
sudo ip6tables -I OUTPUT 1 -m owner --uid-owner "$uid" -j REJECT
sudo ip6tables -I OUTPUT 1 -m owner --uid-owner "$uid" -o lo -j ACCEPT
if [[ -n "${FIXTURE_CONTAINER_ID:-}" ]]; then
  pg_ips="$(docker inspect --format '{{range .NetworkSettings.Networks}}{{.IPAddress}} {{end}}' "$FIXTURE_CONTAINER_ID")"
  test -n "$pg_ips"
  for ip in $pg_ips; do
    python -c 'import ipaddress,sys; a=ipaddress.ip_address(sys.argv[1]); assert a.version==4 and a.is_private' "$ip"
    sudo iptables -I OUTPUT 1 -m owner --uid-owner "$uid" -d "$ip" -p tcp --dport 5432 -j ACCEPT
  done
fi
py="$(command -v python)"
# Verify rules and actual rejected connections to documentation-only addresses.
sudo iptables -C OUTPUT -m owner --uid-owner "$uid" -j REJECT
sudo ip6tables -C OUTPUT -m owner --uid-owner "$uid" -j REJECT
sudo -u intel-broad-ci env -i HOME=/home/intel-broad-ci PATH=/usr/bin:/bin "$py" - <<'PY'
import os,socket
assert os.geteuid()!=0
for family,address in [(socket.AF_INET,("192.0.2.1",443)),(socket.AF_INET6,("2001:db8::1",443,0,0))]:
    try:
        with socket.socket(family,socket.SOCK_STREAM) as s:
            s.settimeout(2);s.connect(address)
    except OSError:continue
    raise SystemExit("nonfixture connection unexpectedly allowed")
PY
if [[ -n "${FIXTURE_DATABASE_URL:-}" ]]; then
  case "$FIXTURE_DATABASE_URL" in
    postgresql://aurora:aurora-test-password@127.0.0.1:5432/aurora_identity|postgresql://aurora:aurora-test-password@127.0.0.1:5432/aurora_test|postgresql://aurora:aurora-test-password@127.0.0.1:5432/aurora_source) ;;
    *) exit 1;;
  esac
  test -n "${FIXTURE_CONTAINER_ID:-}"
  sudo -u intel-broad-ci env -i HOME=/home/intel-broad-ci PATH=/usr/bin:/bin "$py" - "$FIXTURE_DATABASE_URL" <<'PY'
import psycopg,sys
with psycopg.connect(sys.argv[1],connect_timeout=5) as c:
    assert c.execute("select current_database()").fetchone()[0]==sys.argv[1].rsplit("/",1)[1]
PY
fi
printf 'INTEL_BROAD_FIXTURE=%s\n' "$root" >> "$GITHUB_ENV"
printf 'INTEL_BROAD_PY=%s\n' "$py" >> "$GITHUB_ENV"
