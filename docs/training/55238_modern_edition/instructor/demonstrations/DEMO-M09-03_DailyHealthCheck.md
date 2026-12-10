# DEMO-M09-03 – Daily Health Check
10 min. Fresh Windows process, lab tenant and approved baseline.
1. Run Get-M09DailyHealthCheck.ps1 with TenantAdminUrl, SiteUrl and BaselinePath. Site must be LAB55238-M09-Ops.
2. Review configuration drift, storage quota ratio and lock state. Thresholds 80/90 percent are training examples, not Microsoft defaults.
3. Run M01 Service Health separately with Graph delegated consent; record availability independently. Review latest restore evidence (manual).
4. Simulate an incident using a synthetic baseline with drift; do not alter tenant. UNKNOWN is not healthy.
5. Write incident note: UTC, impact, evidence, owner, next action. No automated remediation.
NOT RUN.
