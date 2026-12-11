#Requires -Version 7.4
[CmdletBinding()]
param()
$ErrorActionPreference='Stop'
$compose=Join-Path $PSScriptRoot 'compose.yaml'
function Invoke-LabSql([string[]]$Arguments){
 & docker compose -p sqlmaniak-spo-history -f $compose exec -T sql sh -c 'export SQLCMDPASSWORD="$MSSQL_SA_PASSWORD"; exec /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -C -b "$@"' sh @Arguments
 if($LASTEXITCODE -ne 0){throw 'SQL lab command failed. Stop; inspect output before retrying.'}
}
$health=& docker inspect --format '{{.State.Health.Status}}' sqlmaniak-spo-history
if($LASTEXITCODE -ne 0 -or $health -ne 'healthy'){throw 'Lab container must be healthy.'}
Invoke-LabSql @('-d','master','-Q',"IF DB_ID(N'SQLManiakSPOHistoryLab') IS NOT NULL THROW 51000,'Lab database already exists; no automatic reset.',1;")
Invoke-LabSql @('-d','master','-Q','CREATE DATABASE SQLManiakSPOHistoryLab;')
Invoke-LabSql @('-d','master','-Q','ALTER DATABASE SQLManiakSPOHistoryLab SET COMPATIBILITY_LEVEL = 160;')
foreach($name in @('01-schema.sql','02-procedures.sql','03-security.sql','04-lab-seed.sql','05-smoke.sql')){
 Write-Host "Executing $name"
 Invoke-LabSql @('-d','SQLManiakSPOHistoryLab','-i',"/lab/sql/$name")
}
Write-Host 'PASS Phase05F.2 SQL initialization and single-session smoke; concurrency NOT RUN.'
