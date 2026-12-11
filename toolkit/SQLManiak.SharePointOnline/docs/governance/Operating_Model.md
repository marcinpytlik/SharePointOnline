# Operating model

## Responsibilities

| Role | Responsibility | Prohibited by default |
|---|---|---|
| Governance owner | Approve scope, policy, retention, escalation, risk acceptance | Treating offline test as production approval |
| Identity/security owner | Approve identity, consent, secret lifecycle and revocation | Unbounded privilege, exporting tokens |
| Tenant administrator | Provision approved lab prerequisites and independently verify scope | Automatic remediation by toolkit |
| Operator | Request read-only run, review findings, track limitations | Expanding scope or self-granting role |
| Scheduler identity | Execute approved capability within explicit schedule and scope | Interactive admin privileges, changing policy |
| History custodian | Protect storage, backup, restore, retention and access audit | Mixing tenants or publishing private data |
| Notification owner | Approve channels, recipients, thresholds, investigate failure | Sending unrestricted provider payload |
| Reviewer | Independently review evidence and disposition | Reclassifying missing evidence as healthy |

Roles are logical responsibilities, not Microsoft Entra built-in roles. One person may hold multiple roles in isolated lab; production separation and approvals need explicit review.

## Operational workflow

1. Register synthetic or approved lab scope, owner and policy revision outside Git. Verify identity and data handling before execution.
2. Preflight provider capability, dependency and identity; deny unavailable or unknown context. Collect only approved scope with limits.
3. Analyze normalized data using existing DHC contract; preserve execution and coverage separately from health.
4. Export minimized evidence. Commit history idempotently per run ID; conflicts require explicit review, never silent overwrite.
5. Evaluate alert rules on comparable evidence, track missed runs and data gaps separately from findings. Persist outbox before attempt.
6. Human reviews actionable events and runbook, records acknowledgment and resolution. Toolkit does not change Microsoft 365.
7. Periodically review permissions, credentials, schedule, restore proof, retention and open incidents. Document exception expiry and owner.

## Failure semantics

Denied admission: Blocked/no collection. Incomplete evidence: UNKNOWN or partial coverage, never false PASS. Failed persistence: operational incident, not tenant health. Lost acknowledgment: reconcile outbox before resend. Provider throttle: bounded retry respecting provider guidance; exhaustion yields coverage gap. Tenant mismatch: abort affected run; no alternate tenant fallback.

## Acceptance and audit

Store safe symbolic correlation IDs, approved policy version, start/end UTC, outcome and owner reference. No credentials, real user identities or raw payloads in repository. History and audit records need ACL, integrity, backup/restore and retention gates; no implementation in 05A.
