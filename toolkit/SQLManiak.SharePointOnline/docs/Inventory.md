# Phase04C – Tenant & Site Inventory

Offline normalization only, source Synthetic. Four public functions accept explicit observations; no arbitrary scriptblock, provider calls or file writes. Real provider adapter deferred until identity and scope can be verified. Get-SMTenantInventory is a scoped summary envelope, NOT RUN for tenant-wide discovery; not a claim that discovery occurred.

Observation contract: IDictionary with Url, Template, StorageUsageMB, StorageQuotaMB, SharingCapability, LockState. Missing required key rejects malformed input; explicit null represents unknown. Additional fields ignored and never exported. Exact allowlist, duplicate site rejection. Integer MB only (0–1,000,000,000); zero quota unknown, usage above quota preserved. Unknown enum values retained and marked unknown. Unknown template values not verified against provider catalog. Output URL is private; never publish real data.

Complete = all approved sites observed once and no unknown required values. Partial = missing site or unknown field; UNKNOWN result. Malformed or out-of-scope observations throw, no partial success. PASS means synthetic contract completeness only, not healthy tenant. Summary sums known values and exposes their counts; partial sums are not totals for unobserved sites. No aggregate quota ratio because coverage may differ. No health thresholds until 04E.

Example fixture has two sites: usage 26624 MB, quota 40960 MB, ratios 40% and 90%, two templates, one ReadOnly. All synthetic. Runtime NOT RUN. See Configuration_Connection.md.
