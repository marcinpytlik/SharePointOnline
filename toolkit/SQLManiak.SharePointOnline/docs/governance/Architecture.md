# Phase 05A – Enterprise Governance Architecture

Status: proposed architecture implemented as documentation and offline contracts; acceptance pending. Baseline: Phase04L 0.12.0-alpha, 33 public functions, result schema 1, 123 Pester tests. No provider runtime.

## Goals and boundaries

Build an operator-controlled read-only administration platform. Separate observed facts, interpretation, governance policy and operator decisions. Maintain explicit tenant scope and named responsibility. Phase05 designs governance and implements offline operational components incrementally; Phase06 verifies live adapters; Phase07 releases. Existing configuration schema 1 permits only exact commercial lab URLs, environment Lab. No production allowlist expansion in 05A. A plan or policy is not authorization. No automatic remediation, consent, role assignment, tenant policy change or deletion.

## Components and trust boundaries

```mermaid
flowchart TD
  O[Operator / approved scheduler] --> G[Governance admission gate]
  G --> C[Configuration and scope]
  G --> I[Identity and secret references]
  C --> A[Isolated provider adapters - Phase06]
  I --> A
  A --> N[Normalized observations]
  N --> D[Phase04 DHC analyzers]
  D --> R[Minimized report projection]
  R --> H[Private historical repository]
  R --> L[Alert policy evaluation]
  H --> L
  L --> Q[Durable notification outbox]
  Q --> B[Approved notification channel]
  B --> U[Human review / runbook]
```

Operator/scheduler boundary: approve tenant, scope, capability, policy version, identity reference, time window and run purpose. Gate rejects unknown or mismatched context before provider call. No implicit consent. Identity binding must be independently verified by the adapter. Use separate process for provider sessions with global state; no cross-tenant reuse.

Data boundary: adapters supply normalized observations and completeness, not arbitrary scripts or provider exceptions. Retain provenance, capture UTC, source and limitations in a separate versioned envelope. Never relabel synthetic fixture as live. Phase04K currently accepts Synthetic only; a separately versioned live projection must be implemented and validated before live ingestion. Do not silently relax validation.

Persistence boundary: history is private; minimize values before storing; identity/scope aliases are not security controls. Tenant isolation and least privilege enforced by storage and access layer. Store no tokens, credentials, raw audit payload or document content. Retention and deletion require independent approval, legal hold awareness and operational review. No automatic deletion in 05A.

Notification boundary: evaluation proposes a finding, does not certify compliance or change tenant. Approved recipients and minimal symbolic payload only. No raw tenant URLs, UPNs, raw errors or secrets. Delivery failure is not health failure; independently tracked. An outbox with stable event key and reconciliation supports at-least-once attempts, not guaranteed exactly-once delivery.

## Run lifecycle

Requested -> Admitted -> Collecting -> Analyzing -> Reporting -> Persisting -> Evaluating -> Completed. Explicit Blocked, Failed, Cancelled, Partial terminals. This is a proposed operational lifecycle, separate from the existing DHC Execution, Completeness and OverallStatus. A report failure cannot convert FAIL into PASS; a missed schedule or transport outage cannot imply tenant is unhealthy. Admission denied yields no collection. Interrupted run retained for review; do not silently retry with expanded privileges. Scheduler must prevent overlapping runs per approved tenant/scope/operation and reconcile stale leases. UTC for all machine time; separate scheduled, started, observed and completed timestamps. Explicit cancellation and timeout. No scheduler in 05A.

## Compatibility

Preserve module manifest and 33 exports in 05A. No change to 04L tests, source, check result schema 1 or synthetic DHC. Governance design contract is separate schema 1, not a runtime configuration or permission grant. Later changes require versioned migration, negative cases and cumulative regression.

## Decisions and contracts

[Decision log](Decisions.md) · [Operating model](Operating_Model.md) · [Control matrix](Control_Matrix.csv) · [Design contract](../../governance/architecture-contract.json) · [Acceptance](../../validation/Phase05A_Acceptance.md).
