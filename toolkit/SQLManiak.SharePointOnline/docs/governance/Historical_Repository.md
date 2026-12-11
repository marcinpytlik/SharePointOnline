# Phase05F – Historical Repository

SQL Server 2022, dedicated empty SQLManiakSPOHistoryLab database. Synthetic only. Ten tables and one history view. Schema scripts do not create or delete databases. Initial schema is install-once; no upgrade migration. Use a disposable lab, never production.

## Design

gov.Tenant / PolicyRevision bind tenant and policy; ops.Schedule defines one UTC anchor and interval per tenant; ops.Lease holds one lease per tenant; ops.Run has unique tenant/slot and fence. dhc.RunSummary, SectionResult, CheckResult normalize Phase04K minimized reports; dhc.StatusHistory is a view, not redundant storage. AuditEvent and AuditCheckpoint now have a separate Phase05F.4 procedure layer (local SQL acceptance pending). Independently protected anchors are NOT implemented. Do not write to these tables directly.

ops.TransitionLease serializes on the tenant lease row with UPDLOCK/HOLDLOCK and commits run and lease together. Server UTC time sampled after acquiring lock. ExpectedRevision is a CAS precondition, Fence increases on acquisition; old owner cannot renew or release. Expiry enters RecoveryRequired; no automatic recovery reset. The schedule anchor checks actual slot alignment. Unlike Phase05E, database expiry is detected on every valid-revision action. A SQL lease does not prove a worker has stopped. No real provider work or scheduler integration.

dhc.StoreReport accepts the Phase04K JSON projection, verifies structure, counts, coverage and statuses; locks the same lease row, requires active matching fence for a new write. Summary and children committed together. SHA2_256 over exact nvarchar bytes, not canonical JSON: byte-equivalent replay returns ALREADY_STORED (also after release), different valid payload conflicts. No raw JSON persisted. No arbitrary report details, tokens or provider payload. Symbolic identifiers still require trusted generation; not general-purpose redaction.

## Install and test

Use SSMS or sqlcmd with stop-on-error (-b), target an explicitly created empty SQLManiakSPOHistoryLab on SQL Server 2022. Execute scripts 01–05 sequentially in that database, 04 and 05 immediately together (five-minute grace). The 60-second lease is deliberately short; run smoke in one batch. Never reuse an existing production database. No hardcoded passwords or automated Docker provisioning. Smoke is a single-session test; two-session CAS contention, actual least privilege, failure rollback injection, backup/restore and independent audit checkpoint tests remain mandatory before full 05F acceptance.

Security roles are lab-only: writer executes procedures, reader reads view. They are NOT tenant-isolated, no users provisioned; production security needs per-tenant authorization and verified identity independent of caller-provided IDs. No retention deletion or backup configuration. No live authorization.

[Architecture](Architecture.md) · [Acceptance](../../validation/Phase05F_Acceptance.md).

## Phase05F.3

[Docker lab and concurrency test](../../repository/docker/README.md). Two independent sqlcmd sessions share a server UTC barrier; the harness verifies distinct SPIDs, one acquisition, one revision conflict, one run, monotonic fencing and blocked stale writes. Expiry fixture retains RecoveryRequired for inspection. This is a lab race test, not proof of all possible interleavings. Actual lock-wait instrumentation, worker termination and controlled reset remain pending.

## Phase05F.4 audit persistence

AuditHash uses the Phase05D fixed LF-separated field order, canonical lowercase GUIDs, integer decimal sequence, UTC seconds with Z, uppercase hex previous hash. All valid v1 fields are ASCII, so varchar bytes equal UTF-8 bytes. The tenant ID is a relational binding, not part of the v1 hash; the external anchor must bind tenant and run independently. Append validates the supplied hash and full existing chain, locks lease then run, requires active matching fence, and rejects invalid lifecycle transitions or sequence. Identical event replay is allowed only with an active lease. Verify and checkpoint serialize on run row; checkpoints bind a verified count/hash and remain after subsequent append. Checkpoint creation is not granted to writer or reader. Reader may inspect all lab tenants; not a tenant isolation boundary.

The chain records supplied synthetic claims, not independently observed lifecycle events. Existing run FK and active-lease gate prevent recording rejected pre-acquisition admission attempts or appending after release/expiry; a separate pre-admission/recovery audit path is future work. CapturedUtc is fixture-supplied; no trusted time attestation. Full-chain validation per append is conservative but quadratic over a full run; performance tests pending. An unkeyed hash and same-database checkpoint cannot prevent privileged rewrite; external independently secured anchor and retention policy remain required. GetAuditChain is a read operation, not a transactional verified export; caller must verify readback. See [Docker lab](../../repository/docker/README.md).
