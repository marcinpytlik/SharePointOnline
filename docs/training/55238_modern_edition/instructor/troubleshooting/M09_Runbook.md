# M09 – Runbook
| Symptom | Evidence | Action |
|---|---|---|
| Quota warning | usage, quota, storage mode, versions, PHL | owner/Compliance, no blind trim |
| Drift | same schema/tenant, approved change record | review, no auto remediation |
| ReadOnly | lock state, storage and policy | approved incident path |
| Missing file | version history, recycle bin, retention | smallest supported restore |
| Widespread overwrite | incident scope, restore points | isolate impact and approved recovery |
| Service unavailable | M01 Service Health, independent user tests | correlate UTC and escalate |
| DHC UNKNOWN | permission, module, API, input | investigate; no green status |

Preserve evidence and measure recovery. Do not remove hold or permanently delete content to regain quota.
