# DEMO-M09-01 – Baseline & Drift
12 min. Fresh Windows PowerShell process or PS7 compatibility. Dedicated tenant, explicit admin URL, approved MFA.
1. Run Get-M09TenantBaseline.ps1 with TenantAdminUrl and OutputPath outside Git. Save original JSON.
2. Repeat to a different file; Compare-M09TenantBaseline.ps1 with BaselinePath and CurrentPath. Verify same tenant/schema.
3. For synthetic drift only, copy JSON to third file and change Settings.SharingCapability to a different valid enum string. Compare; expect DRIFT. Never modify real tenant just to demonstrate drift.
4. Check invalid/missing schema, missing field and mismatched tenant rejection. Store evidence locally; no secrets or tenant JSON in public repo.
Rollback: delete local synthetic copy if approved; no tenant changes. NOT RUN.
