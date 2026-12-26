#!/usr/bin/env bash
set -euo pipefail
test -n "${INTEL_BROAD_FIXTURE:-}"
test -n "${INTEL_BROAD_PY:-}"
test -d "$INTEL_BROAD_FIXTURE"
test "$(stat -c %U "$INTEL_BROAD_FIXTURE")" = intel-broad-ci
uid="$(id -u intel-broad-ci)"
sudo iptables -C OUTPUT -m owner --uid-owner "$uid" -j REJECT
sudo ip6tables -C OUTPUT -m owner --uid-owner "$uid" -j REJECT
case "$PWD" in
  "$GITHUB_WORKSPACE") work="$INTEL_BROAD_FIXTURE";;
  "$GITHUB_WORKSPACE/"*) work="$INTEL_BROAD_FIXTURE/${PWD#"$GITHUB_WORKSPACE/"}";;
  *) exit 1;;
esac
sudo -u intel-broad-ci test -d "$work"
args=(HOME=/home/intel-broad-ci PATH="$(dirname "$INTEL_BROAD_PY"):/usr/bin:/bin")
# Only exact disposable fixture inputs; never provider credentials or workflow token.
case "${AURORA_TEST_DATABASE_URL:-}" in
  '') ;;
  postgresql://aurora:aurora-test-password@127.0.0.1:5432/aurora_identity|postgresql://aurora:aurora-test-password@127.0.0.1:5432/aurora_test) args+=("AURORA_TEST_DATABASE_URL=$AURORA_TEST_DATABASE_URL");;
  *) exit 1;;
esac
if [[ "${PGPASSWORD:-}" == aurora-test-password ]]; then args+=("PGPASSWORD=aurora-test-password"); fi
args+=(AURORA_GROQ_ENABLED=false AURORA_ENERGY_FEED_URL= AURORA_FRED_API_KEY=)
sudo -u intel-broad-ci env -i "${args[@]}" /bin/bash -c 'cd "$1" || exit 1; exec /bin/bash -euo pipefail -s' intel-broad-ci "$work"

