# Intel Tripwire — isolated development verification and support

This repository contains an active development monitoring system and multiple historical phase implementations. Live-source acquisition, external feeds, data rights, operational deployment and database changes are separate gated activities. Do not connect production databases, customer records, provider keys, or live external services for this guide.

## Dependencies

The root legacy requirements.txt pins direct versions of Flask, Flask-CORS, requests, feedparser and gunicorn. The active aurora-live/requirements.txt declares version ranges for gunicorn, psycopg, Pillow, websocket-client and certifi; this is not a fully locked transitive environment. Keep the legacy and aurora-live contexts separate. The existing AURORA LIVE and platform CI matrices cover Python 3.10–3.13. Record exact interpreter, dependency versions, lock/source and test boundary. Do not install dependencies without an approved isolated environment and source; no paid services.

## Safe local verification

The existing AURORA LIVE CI compiles the source and runs unittest discovery in the aurora-live tests directory. Its platform CI also contains offline worker, SQLite fixture and separately isolated PostgreSQL paths. Only a reviewed safe subset with disposable fixture state, network/provider access blocked and no production configuration may be executed locally. The following are existing CI commands, not newly run or accepted in this documentation pass:

```sh
python -m py_compile aurora-live/app.py
python -m unittest discover -s aurora-live/tests -p "test_*.py" -v
```

The second command may run database/provider-related cases; inspect test selection and sandbox boundaries first. Do not execute the full suite against real configuration. An isolated repair candidate root-caused five hosted failures: 11/11 deterministic timestamp checks, 33 broader local passes and one PostgreSQL skip. A subsequent source-only merge of PR #88, commit 3666cab8e8bf832020d285f7de316e4dabd0054c, passed all 16 applicable hosted main workflows, including 322 isolated PostgreSQL-suite test passes, one retained skip and three passing subtests, plus local disposable database durability, restore and migration-smoke checks. These fixture-only results do not certify live-source qualification, production migration or deployment. Existing CI evidence and the isolated safe subset remain the authoritative accepted receipts; deployment and destructive migration/refresh workflows are not established as safely operational by this guide. Never run staging or production migration, truncation, scheduled refresh, deployment or provider-worker operations without their separate acceptance and explicit authority.

Use the phase/capability documentation in aurora-live/docs/ and the source comments to identify the exact scope. Record command, commit, runtime, fixture identities, exit status and sanitized output. Report privately via SECURITY.md and current README contact. Do not reveal credentials, restricted telemetry or customer records. No automatic release, service SLA or live-data guarantee is authorized.
