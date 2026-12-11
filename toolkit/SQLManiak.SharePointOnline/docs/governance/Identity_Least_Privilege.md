# Phase05B – Identity & Least Privilege

Separate opt-in offline module governance/IdentityPolicy.psm1. One exported command Test-SMGIdentityAdmission; original Toolkit 33 exports and 0.12.0-alpha remain unchanged. No provider connections. PlanAccepted means only a synthetic request matches a declared grant; ExecutionAuthorized and RuntimeEnabled always false. A caller-supplied policy is not proof of consent, signed approval, authenticated identity or actual privileges.

## Capability matrix (initial conservative subset)

| Capability | Scope | Mode allowed in synthetic policy | Permission evidence to verify in Phase06 |
|---|---|---|---|
| Graph.ServiceHealth.Read | Tenant | DelegatedInteractive / ApplicationCertificate | Graph ServiceHealth.Read.All; delegated role and actual token audience/context |
| SPO.SiteInventory.Read | Tenant | DelegatedInteractive | Administrator access and exact approved admin host; tenant-wide collection approval |
| PnP.SiteMetadata.Read | Site | DelegatedInteractive / ApplicationCertificate | Appropriate resource-specific grants and exact site; validate each cmdlet and API audience |
| EXO.Audit.Read | Tenant | DelegatedInteractive | View-Only Audit Logs role and approved audit query; assess Management Activity API for scheduled collection |

Permission labels in the offline contract are symbolic capability labels, not a deployment consent list. No Global Administrator, broad write permissions, legacy ACS, password or client-secret authentication. SPO certificate authentication exists in documented Connect-SPOService but intentionally not enabled in the synthetic capability matrix pending command/role validation. EXO app-only also intentionally deferred; do not infer Search-UnifiedAuditLog support from connection support. PnP site metadata is not proof of effective permissions or security trimming. Search actor probes need distinct actual delegated identities in Phase06.

References checked 2026-12-11:
- https://learn.microsoft.com/en-us/graph/api/serviceannouncement-list-healthoverviews?view=graph-rest-1.0
- https://learn.microsoft.com/en-us/powershell/module/microsoft.online.sharepoint.powershell/connect-sposervice?view=sharepoint-ps
- https://learn.microsoft.com/powershell/module/exchange/search-unifiedauditlog?view=exchange-ps
- https://learn.microsoft.com/en-us/microsoft-365/compliance/audit-log-search-script?view=o365-worldwide
- https://learn.microsoft.com/en-us/powershell/exchange/app-only-auth-powershell-v2?view=exchange-ps

## Admission contract

Strict field allowlists; exact tenant and client ID, capability, identity alias, principal ID, target, permission labels, policy revision, grant ID and explicit UTC validity [from, until). Site scope exact configuration allowlist. Tenant scope separate explicit approval, never implied by site approval. Each alias has one grant in this version. Same client ID as Phase04 configuration is a deliberate compatibility limit; production multi-client identity registry deferred. No inline credentials or arbitrary extra fields. Synthetic only, no network or disk writes by admission. Denied outputs contain symbolic reason only.

Call with imported lab configuration and in-memory dictionaries from synthetic fixture. No JSON policy importer exposed here; raw JSON duplicate-key detection and authenticated policy store remain future work. Configuration checks mirror Phase04 schema to avoid importing core or altering existing module; regression must detect divergence. Real identity verification, token claims, permission enumeration, consent, revocation, provider isolation and independent approval must be implemented before live execution. A PlanAccepted result cannot be reused as an authorization token.

[Architecture](Architecture.md) · [Acceptance](../../validation/Phase05B_Acceptance.md).
