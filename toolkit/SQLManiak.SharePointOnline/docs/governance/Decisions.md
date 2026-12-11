# Architecture decision records – Phase05A

Accepted design decisions for subsequent implementation, not evidence of working runtime.

| ADR | Decision | Rationale / tradeoff |
|---|---|---|
| ADR-0501 | Separate governance from analysis and provider adapters | Retain existing offline contract; more explicit interfaces and validation. |
| ADR-0502 | Lab-only exact scope, fail closed | Avoid accidental production operations. No production enablement by config editing. |
| ADR-0503 | Separate identity per approved capability, verify context | Avoid blanket privileges; provider-specific supported auth must be verified in 05B/06. |
| ADR-0504 | Secret references only; no inline secrets | Broker implementation in 05C; references are not authorization. |
| ADR-0505 | Private minimized versioned history | Prefer pluggable persistence; initial backend selection in 05F based on durability, concurrency, recovery, isolation. No database provisioned. |
| ADR-0506 | Explicit coverage and provenance | UNKNOWN/BLOCKED/NOT RUN never become PASS merely because findings are absent. |
| ADR-0507 | Approved schedule and per-scope lease | No overlapping runs; stale lease reconciliation and bounded retry required in 05E. |
| ADR-0508 | Durable outbox and human remediation | Deduplicate stable event keys, audit attempts, acknowledge uncertainty after ambiguous sends; at-least-once not exactly-once. |
| ADR-0509 | UTC and immutable run identity | Correlation and chronology; source timestamps distinct from collection time. |
| ADR-0510 | Separate operational acceptance from live readiness | Offline PASS never authorizes production; explicit Phase06 and Phase07 gates. |

Deferred: provider permission names and exact auth methods, secret backend, SQL/storage choice, scheduler host, retention durations, alert channels, thresholds, licensing and production scope. Owner approval required before adopting each operational decision.
