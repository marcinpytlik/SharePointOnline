# Phase 03L – Student Edition technical review

2026-12-10 | Documentation draft; tenant runtime NOT RUN.
Reviewed baseline 1bc6533; user confirmed clean synchronized branch, 12/12 script syntax, 14 foundation files, 263 local links, 11 blocks / 470 minutes, complete LAB00–LAB09 + CAPSTONE regression. Capstone 16 requirements, 30 tests, 100 points and dependencies 4/4 purchase, 8/8 search.
GitHub comparison main...feature at baseline: 157 ahead, 0 behind, 88 changed files, +2076/-1, no removals or changes outside course folder.

## Gates
| Gate | State |
|---|---|
| Student instructions / offline alternatives / capstone | PASS inventory and user regression |
| Delivery schedule | PASS review: 420 min/day, 1260 total; lecture 425, demo 335, labs 470, retrospective 30 |
| Capstone scoring and dependencies | PASS user regression |
| Selected technical source review | PARTIAL |
| PnP cleanup M05/M06 | FIXED statically; final local regression PASS (user evidence) |
| All tenant tests | NOT RUN |
| Delivery artifacts | BLOCKED, see readiness register |
| Merge | Local acceptance PASS; documentation draft merge authorized |
| Production certification | Out of scope |

## Findings and decisions
- R01: Disconnect-PnPOnline has no Connection parameter. M05/M06 use explicit ReturnConnection; release reference in finally and close dedicated process. This does not revoke tokens or clear persisted login. Do not mix A/B processes. Source https://pnp.github.io/powershell/cmdlets/Disconnect-PnPOnline .
- R02: Microsoft Get-SPOHubSite documents lookup of associated site's hub through Identity. Earlier Phase02K suspicion not confirmed; retain demo, optionally cross-check HubSiteId. Source https://learn.microsoft.com/en-us/powershell/module/microsoft.online.sharepoint.powershell/get-spohubsite .
- R03: ACS/Add-ins retirement on 2026-04-02 confirmed; no revival via secret renewal. Source https://learn.microsoft.com/en-us/sharepoint/dev/sp-add-ins/add-ins-and-azure-acs-retirements-faq .
- R04: ObjectIds wildcard example in Search-UnifiedAuditLog documented; still bounded diagnostic sample, verify actual EXO Organization and operation behavior. Source https://learn.microsoft.com/powershell/module/exchange/search-unifiedauditlog .
- R05: M02 demo A/B baseline differs from LAB02; use demo as separate scenario and explicitly reset/revalidate student ACL before lab.
- R06: M05/M06 resources must be retained for Capstone if reused; registry clarifies approval before cleanup.
- R07: Capstone rubric requires all mandatory runtime tests plus security gate, so 75 points alone is insufficient. Report partial or fail according to actual observations, no full PASS for substituted tabletop.
- R08: Syntax and exact fixtures are not integration tests; final acceptance includes structural checks and actual offline negative mutations for Capstone. No claim of complete external-source audit or Pester/tenant validation.

## Acceptance
Run Test-Phase03Regression.ps1, then Test-Phase03L.ps1. The latter runs full regression and checks all exercise section timings, score totals, explicit PnP cleanup contract and rejection of two mutated Capstone fixtures in isolated temporary copies. No cloud connections intended. Final local execution PASS (user evidence).
[Runtime readiness](Phase03L_Runtime_Readiness.md). Release only as documentation draft after local acceptance; toolkit Phase04, governance Phase05, runtime Phase06 and release Phase07 separate.

## Final local acceptance – 2026-12-10
After hotfix 2f1e272 (regex repair and duplicated tail removal), user reported Test-Phase03L.ps1 PASS: 12/12 syntax, 14 foundation files, 266 local links, 11 blocks / 470 minutes, LAB00–LAB09 + CAPSTONE, 16 requirements, 30 tests, 100 points, purchase 4/4, search 8/8, timed sections 10/10, scoring 9/9, PnP cleanup contract 2/2, negative Capstone mutations 2/2. Tenant runtime NOT RUN. User explicitly authorized PR #2 merge as documentation draft. Documentation-only status changes after test; post-merge regression required.
