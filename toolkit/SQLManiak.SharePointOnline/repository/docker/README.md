# Phase05F.2 Docker lab

Dedicated SQL Server 2022 Developer on localhost:15439. Docker Desktop Linux containers, PowerShell 7.4+, at least 4 GiB available to this container. Image tag 2022-latest is floating; record actual version and image digest for reproducibility. No production use.

From this directory, check docker ps and Get-NetTCPConnection -LocalPort 15439 -State Listen -ErrorAction SilentlyContinue. Do not stop unrelated containers. Set $env:SPO_LAB_SA_PASSWORD = Read-Host 'Lab SA password' -MaskInput (strong unique lab password). Run docker compose -p sqlmaniak-spo-history up -d --wait --wait-timeout 360. Then run ./Initialize-Lab.ps1 in the same session. Password remains in container environment and is visible to Docker administrators; do not use production credentials or print compose config/inspect environment. Self-signed certificate trust (-C) is lab-only.

Initialization refuses an existing database; partial install requires manual inspection, never automatic deletion. Stop with docker compose -p sqlmaniak-spo-history stop. Do not use down -v unless intentionally discarding this lab volume. Reuse original password with existing volume. SQL runtime and concurrency acceptance pending. See [repository design](../../docs/governance/Historical_Repository.md).

## Phase05F.3 concurrency test

After successful initialization, run `./Test-Concurrency.ps1` in PowerShell. It upgrades only the repository procedures, generates two new synthetic tenants, synchronizes independent sqlcmd workers on server UTC, and validates fencing, slot replay, stale report rejection and expiry/recovery blocking. It may wait for the next two-minute schedule slot. No database or volume reset; each invocation retains its own test records. Do not run simultaneously with other lab setup or maintenance. No actual provider worker is killed; expiry is simulated by leaving a short lease unrenewed. SQL execution pending.

## Phase05F.4 audit persistence test

Run `./Test-AuditPersistence.ps1` against the healthy existing lab. Installs only audit procedures/functions and grants, creates one new synthetic tenant/run, generates ten canonical audit events using OperationalAudit.psm1, checks PowerShell/SQL SHA256 parity and validates append/replay, checkpoint and tamper gates. Fault injection is transactionally rolled back in the generated fixture. No reset. Checkpoints in this database are not independent evidence. SQL execution pending.

## Phase05F.5 adapter test

In PowerShell 7, load a compatible Microsoft.Data.SqlClient and all dependencies (for example via an installed compatible SqlServer module). Check that 'Microsoft.Data.SqlClient.SqlConnection' -as [type] resolves. The adapter does not install or load drivers automatically. Run `./Test-RepositoryAdapter.ps1 -Credential (Get-Credential -UserName sa -Message 'Local lab only')`. Existing smoke and audit fixture required; fresh generated tenant for writes. No reset. See [adapter contract](../../docs/governance/Repository_Adapter.md).
