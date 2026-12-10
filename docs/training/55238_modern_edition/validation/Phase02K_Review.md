# Phase 02K – Static release review

2026-12-10. Release target: main, Instructor Edition draft, NOT tenant-certified.
Scope reviewed: compare main against feature branch at Phase 02J head 2faf29f: 110 commits ahead, 0 behind, changes confined to course directory and root README. Inventory: nine instructor modules, 26 demos (M01 two, M02–M09 three each), nine runbooks, twelve operational scripts. User evidence: first nine scripts parser PASS at 92b8fa1; three M09 scripts pending. File inventory and selected code review are not exhaustive source/link verification.

## Release gates
| Gate | State |
|---|---|
| Module/demo/runbook coverage | PASS inventory |
| Change scope | PASS |
| M01–M08 parser | PASS user evidence |
| M09 parser and offline regression | NOT RUN |
| All tenant tests | NOT RUN |
| SPFx package v1/v2/rollback | BLOCKED pending build |
| Licensing and source verification | PARTIAL; recheck before delivery |
| Student labs / production certification | out of scope |

## Deferred technical checks
- M01/M02 SPO module compatibility, identity and scopes; M02 verify association through Get-SPOSite HubSiteId, not hub lookup by associated site.
- M03 CSV schema and Graph report cmdlet.
- M04 Graph column facets and approval/timeout behavior.
- M05 CSOM FieldLinks and taxonomy GUID, PnP connection cleanup.
- M06 PnP result shape, TrimDuplicates parameter and positive/negative controls.
- M07 actual packages and catalog version properties.
- M08 Exchange connection Organization property and audit filter completeness.
- M09 SPO snapshot properties, comparison schema, quota and lock state; DHC requires two connections and leaves service health/recovery UNKNOWN.
- Full relative-link audit, external documentation and feature availability; validate using real module versions and lab tenant.

Merge permitted as documentation draft by request, not approval of scripts for production. No release tag implying runtime validation. Phase 03 student labs, Phase 04 toolkit, Phase 05 enterprise governance, Phase 06 runtime validation, Phase 07 final release remain separate.

## Post-merge evidence
User executed Test-Phase02Syntax.ps1 after merge a3769f3: 12/12 PASS. This supersedes pending M09 parser status only. Offline functional regression and tenant runtime remain NOT RUN.
