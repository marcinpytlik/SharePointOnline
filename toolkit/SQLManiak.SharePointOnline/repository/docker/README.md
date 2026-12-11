# Phase05F.2 Docker lab

Dedicated SQL Server 2022 Developer on localhost:15439. Docker Desktop Linux containers, PowerShell 7.4+, at least 4 GiB available to this container. Image tag 2022-latest is floating; record actual version and image digest for reproducibility. No production use.

From this directory, check docker ps and Get-NetTCPConnection -LocalPort 15439 -State Listen -ErrorAction SilentlyContinue. Do not stop unrelated containers. Set $env:SPO_LAB_SA_PASSWORD = Read-Host 'Lab SA password' -MaskInput (strong unique lab password). Run docker compose -p sqlmaniak-spo-history up -d --wait --wait-timeout 360. Then run ./Initialize-Lab.ps1 in the same session. Password remains in container environment and is visible to Docker administrators; do not use production credentials or print compose config/inspect environment. Self-signed certificate trust (-C) is lab-only.

Initialization refuses an existing database; partial install requires manual inspection, never automatic deletion. Stop with docker compose -p sqlmaniak-spo-history stop. Do not use down -v unless intentionally discarding this lab volume. Reuse original password with existing volume. SQL runtime and concurrency acceptance pending. See [repository design](../../docs/governance/Historical_Repository.md).
