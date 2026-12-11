# Phase05D – Operational Security & Audit

Separate opt-in module OperationalAudit.psm1 exports New-SMGOperationalAuditEvent and Test-SMGOperationalAuditChain. This is an in-memory synthetic event chain for one RunId, distinct from Purview audit observations in Phase04H. No writes, real identity verification, provider calls or automated logging of Phase05B/C decisions. The caller supplies synthetic outcomes; a valid chain is not proof that the events occurred.

## Contract

SchemaVersion 1, Source Synthetic, canonical lowercase nonempty GUID EventId and RunId, sequence starting at 1, UTC timestamp with second precision, fixed EventType/Outcome/ReasonCode combinations, PreviousHash and EventHash. No arbitrary message, URL, identity name, exception or credential fields. IDs must be generated for correlation, not encode sensitive data.

Hash is SHA-256 uppercase hexadecimal over UTF-8 bytes of the fixed field sequence SchemaVersion, Source, EventId, RunId, Sequence, CapturedUtc, EventType, Outcome, ReasonCode, PreviousHash, joined by LF with no trailing delimiter. Integers invariant. Genesis is 64 zeros. One chain per run; time nondecreasing (same second permitted), unique EventId, sequence contiguous, maximum 10000 events.

## State transitions

Requested -> Identity Accepted -> Secret Ready/Warn/NotRequired -> Admitted -> Collecting -> Analyzing -> Reporting -> Persisting -> Evaluating -> Completed. Identity Denied and Secret Denied/Unknown require Blocked (or explicit Cancelled). Failed and Cancelled supported; Partial only after collection starts. No append after terminal. A warning permits synthetic planning only. Operational status is separate from DHC health.

## Integrity and threat model

Validate all events before append and on read. Optional externally supplied ExpectedHeadHash and ExpectedCount must appear together. Without an independently trusted checkpoint a valid prefix can be truncated and a whole chain can be rewritten/rehashed. Hashes are not signatures or authenticated timestamps. Valid means structural consistency, not authenticity, completeness, actual authorization or compliant retention. Empty valid chain is not completed. No trusted checkpoint store is implemented. Phase05F must define protected storage, append atomicity, concurrency, integrity anchors, backups and recovery; Phase06 must verify live event origin and actual admissions. No automatic purge or production enablement.

[Architecture](Architecture.md) · [Acceptance](../../validation/Phase05D_Acceptance.md).
