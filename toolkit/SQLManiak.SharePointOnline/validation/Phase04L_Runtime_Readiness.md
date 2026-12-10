# Runtime readiness gates

All runtime gates remain NOT RUN or BLOCKED; offline acceptance cannot satisfy them.

| Gate | Required evidence | State |
|---|---|---|
| R01 | Approved isolated lab tenant, licensing, named identities, least privilege and provider versions | NOT RUN |
| R02 | Real connection adapters, tenant/identity verification, pagination and error boundaries | BLOCKED |
| R03 | Approved-site inventory and effective permission evidence; sharing semantics | BLOCKED |
| R04 | Storage units, quota modes, history persistence and forecast calibration | BLOCKED |
| R05 | Term Store and content type identity mapping, propagation checks | BLOCKED |
| R06 | Controlled KeyQL queries, exact identity and security trimming | BLOCKED |
| R07 | Purview roles, audit ingestion latency, pagination, deduplication semantics | BLOCKED |
| R08 | Live configuration capture and independently approved baseline | BLOCKED |
| R09 | Unified real DHC, service health, coverage and cross-source consistency | BLOCKED |
| R10 | Private export ACLs, retention, filesystem threat model and operational scheduling | NOT RUN |
| R11 | Release packaging, deployment, rollback, supported platform/version validation | NOT RUN |

Phase05 governance, Phase06 live validation, Phase07 release. No production authorization. No compliance certification. PowerShell 7.4 is declared minimum, actual user evidence is 7.6.11 on Windows; other platforms/versions need testing.