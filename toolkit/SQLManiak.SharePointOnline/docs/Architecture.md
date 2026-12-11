# Toolkit architecture

Separate root toolkit/SQLManiak.SharePointOnline; no changes to legacy scripts or existing course contracts. Core PS7.4+; provider compatibility verified individually. Explicit public exports; no implicit imports of arbitrary scripts. Private helpers and provider adapters added in later phases.

Layers: public commands -> scope/configuration guards -> provider adapters -> normalized collectors -> result contract -> reporting. Read-only default. No automatic remediation. Connection and configuration functions begin 04B. A provider adapter may use SPO/PnP/Graph/EXO only after approved scope, dependency version and identity are checked. Do not mix delegated users or reuse unverified global sessions. Use explicit connection objects where supported and fresh isolated processes when not.

Phase04A implements only Get-SMToolkitInfo and New-SMCheckResult. No cloud functionality, no installer, no scheduler, no persistent history. Future collectors must distinguish transport errors, authorization, unavailable data, truncation and actual observed failures. Do not derive PASS from missing observations. Report completeness separately in future reporting schema; no claim of exhaustive inventory from a bounded result.

[Result contract](Result_Contract.md) · [Safety](Safety.md) · [Roadmap](Roadmap.md)

## Phase04B increment
Strict configuration, exact scope and data-only provider plans now implemented; see [Configuration & Connection](Configuration_Connection.md). Live authentication remains disabled.

## Phase04C increment
Synthetic observation normalization, approved-site coverage and known-value summaries. [Inventory](Inventory.md). Tenant-wide discovery and live provider adapters remain disabled.

## Phase04D increment
Synthetic permission and link observations, independent coverage and finding status, no effective-access or compliance claim. [Permissions & Sharing](Permissions_Sharing.md). Live provider adapters remain disabled.

## Phase04E increment
Capacity, historical growth, bounded linear forecast and paired-value summary. [Storage & Capacity](Storage_Capacity.md). Synthetic only; provider runtime remains disabled.

## Phase04F increment
Declared metadata inventories, dependency validation and baseline comparison. [Metadata](Metadata.md). Live providers remain disabled.

## Phase04G increment
Controlled search observations, schema diagnostics and positive-control trimming assessment. [Search](Search.md). Live providers remain disabled.

## Phase04H increment
Synthetic audit event deduplication, explicit UTC window and independent coverage/activity checks. [Audit](Audit.md). Live providers remain disabled.

## Phase04I increment
Canonical snapshot fingerprint and explicit baseline comparison with independent coverage. [Configuration Drift](Configuration_Drift.md). Live providers remain disabled.

## Phase04J increment
Seven offline analyzers orchestrated with one RunId, isolated section errors and independent execution/coverage/status. [Daily Health Check](Daily_Health_Check.md). Live providers remain disabled.

## Phase04K increment
Validated minimized health report projection and explicit JSON/CSV/HTML export outside Git, SHA-256 and no overwrite. [Reporting](Reporting.md). Live providers remain disabled.

## Phase05A increment

[Enterprise governance architecture](governance/Architecture.md) defines separate admission, identity, persistence, alerting and operating responsibilities. These are design contracts, not implemented services. Existing public API unchanged.
