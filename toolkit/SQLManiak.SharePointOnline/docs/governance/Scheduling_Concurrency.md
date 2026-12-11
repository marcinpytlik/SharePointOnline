# Phase05E – Scheduling & Concurrency

Separate SchedulingPolicy.psm1 exports Get-SMGScheduleDecision, New-SMGLeaseState and Invoke-SMGLeaseTransition. Pure in-memory synthetic model; no actual scheduler, process launch, lock, network or filesystem operation. Core API unchanged.

## Schedule

Caller supplies a scheduled UTC slot and explicit AsOfUtc. Before slot = NotDue; from slot through inclusive grace boundary = Due; later = Missed. NextScheduledUtc is one interval after supplied slot, not a catch-up algorithm. Interval 1–10080 minutes; grace 0 through interval minus one. UTC only, no DST conversion. No automatic replay. Future production scheduler must independently establish valid slots, approval, identity and missed-run review.

## Lease

One authoritative lease record per tenant for the entire DHC, conservatively avoiding overlapping site scopes. ScheduleId and numeric policy parameters are bound to state; changes require controlled migration. State is returned as a new dictionary, not mutated in place. ExpectedRevision is a compare-and-swap precondition for the model. Fence increments only on Acquire and is retained after release. Renewal and release require exact RunId and Fence. No clock regression. Claimed slots cannot be replayed after release. Renewal never extends past the original run deadline.

Idle -> Active -> Idle on valid release. Active -> RecoveryRequired upon detected expiry or timeout. RecoveryRequired never automatically returns to Idle: an expired lease does not prove that the original worker stopped. Recovery requires external process/fencing evidence and a separately implemented controlled reconciliation transaction. No recovery reset in 05E. Reconcile only detects expiry or reports blocked status.

## Real concurrency boundary

Two callers can compute identical successful transitions from the same snapshot. Actual exclusion requires an atomic compare-and-swap transaction in a trusted durable store keyed by tenant and operation, with persisted fencing generation and revision, trusted time, stable schedule identity and worker enforcement before any side effect. A caller-supplied state is not an authoritative lock or approval. No scheduler integration, persistent slot history, actual process timeout/cancellation or cross-host recovery tested here. Phase05F must define durable storage and Phase06 must verify runtime integration. All outputs have RuntimeEnabled=false and ExecutionAuthorized=false.

[Architecture](Architecture.md) · [Acceptance](../../validation/Phase05E_Acceptance.md).
