#Requires -Version 5.1
[CmdletBinding()]
param(
    [Parameter(Mandatory)][guid]$TenantId,
    [ValidateSet('D7','D30','D90','D180')][string]$Period = 'D30'
)
$ErrorActionPreference = 'Stop'
if ($TenantId -eq [guid]::Empty) { throw 'Specify a lab tenant GUID.' }
Import-Module Microsoft.Graph.Authentication -ErrorAction Stop
Import-Module Microsoft.Graph.Reports -ErrorAction Stop
if (Get-MgContext) { throw 'Start a fresh PowerShell session.' }
$temp = $null
try {
    Connect-MgGraph -TenantId $TenantId.ToString() -Scopes 'Reports.Read.All' -ContextScope Process -NoWelcome
    $context = Get-MgContext
    if (-not $context -or $context.TenantId -ne $TenantId.ToString() -or $context.AuthType -ne 'Delegated') {
        throw 'Unexpected Graph context.'
    }
    $temp = [System.IO.Path]::GetTempFileName()
    Get-MgReportOneDriveUsageStorage -Period $Period -OutFile $temp
    $rows = @(Import-Csv -LiteralPath $temp)
    if ($rows.Count -eq 0) { throw 'No report rows; check report availability.' }
    $required = @('Report Refresh Date','Site Type','Storage Used (Byte)','Report Date','Report Period')
    foreach ($column in $required) {
        if ($rows[0].PSObject.Properties.Name -notcontains $column) { throw "Missing report column: $column" }
    }
    foreach ($row in $rows) {
        $bytes = 0L
        if (-not [long]::TryParse([string]$row.'Storage Used (Byte)', [ref]$bytes) -or $bytes -lt 0) {
            throw 'Invalid storage value in report.'
        }
        [pscustomobject]@{
            ReportRefreshDate = $row.'Report Refresh Date'
            ReportDate = $row.'Report Date'
            SiteType = $row.'Site Type'
            StorageUsedBytes = $bytes
            StorageUsedGiB = [math]::Round($bytes / 1GB, 3)
            ReportPeriod = $row.'Report Period'
        }
    }
} finally {
    try {
        if ($temp -and (Test-Path -LiteralPath $temp)) { Remove-Item -LiteralPath $temp -Force }
    } finally {
        if (Get-MgContext) { Disconnect-MgGraph | Out-Null }
    }
}
