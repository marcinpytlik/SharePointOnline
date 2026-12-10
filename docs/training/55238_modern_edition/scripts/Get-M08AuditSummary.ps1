#Requires -Version 5.1
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$UserPrincipalName,
    [Parameter(Mandatory)][ValidatePattern('^[a-zA-Z0-9-]+\.onmicrosoft\.com$')][string]$Organization,
    [Parameter(Mandatory)][uri]$SiteUrl,
    [Parameter(Mandatory)][datetimeoffset]$StartUtc,
    [Parameter(Mandatory)][datetimeoffset]$EndUtc
)
$ErrorActionPreference = 'Stop'
if ($StartUtc.Offset.TotalMinutes -ne 0 -or $EndUtc.Offset.TotalMinutes -ne 0 -or
    $EndUtc -le $StartUtc -or ($EndUtc - $StartUtc).TotalHours -gt 24 -or
    $EndUtc -gt [datetimeoffset]::UtcNow) { throw 'Specify a valid past UTC interval of at most 24 hours.' }
if ($SiteUrl.Scheme -ne 'https' -or
    $SiteUrl.Host -notmatch '^[a-z0-9-]+\.sharepoint\.com$' -or
    $SiteUrl.AbsolutePath -notmatch '^/sites/LAB55238-M08-Compliance/?$' -or
    $SiteUrl.Query -or $SiteUrl.Fragment -or $SiteUrl.UserInfo -or
    -not $SiteUrl.IsDefaultPort) { throw 'Expected an explicit M08 lab site URL.' }
# The caller must independently verify the lab tenant and approved audit role.
Import-Module ExchangeOnlineManagement -ErrorAction Stop
if (@(Get-ConnectionInformation).Count -gt 0) { throw 'Start a fresh PowerShell process.' }
$connected = $false
try {
    Connect-ExchangeOnline -UserPrincipalName $UserPrincipalName -ShowBanner:$false
    $connected = $true
    $connections = @(Get-ConnectionInformation)
    if ($connections.Count -ne 1 -or $connections[0].UserPrincipalName -ne $UserPrincipalName -or
        $connections[0].Organization -ne $Organization) {
        throw 'Unexpected or unverifiable Exchange connection organization; review module behavior.'
    }
    $prefix = $SiteUrl.AbsoluteUri.TrimEnd('/') + '/'
    $operations = @('FileUploaded','FileAccessed','FileModified')
    # One bounded request, not a complete audit export. ObjectIds supports wildcard filtering.
    $records = @(Search-UnifiedAuditLog -StartDate $StartUtc.UtcDateTime -EndDate $EndUtc.UtcDateTime `
        -RecordType SharePointFileOperation -Operations $operations -ObjectIds ($prefix + '*') -ResultSize 5000)
    $seen = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
    $counts = @{}
    $unmatched = 0
    foreach ($record in $records) {
        $data = $record.AuditData | ConvertFrom-Json
        $objectId = [string]$data.ObjectId
        if (-not $objectId.StartsWith($prefix, [StringComparison]::OrdinalIgnoreCase)) { $unmatched++; continue }
        if ([string]::IsNullOrWhiteSpace([string]$data.Id)) { throw 'Audit record missing stable identifier.' }
        if (-not $seen.Add([string]$data.Id)) { continue }
        $op = [string]$data.Operation
        if ($operations -notcontains $op) { throw 'Unexpected audit operation.' }
        $counts[$op] = 1 + [int]$counts[$op]
    }
    if ($records.Count -ge 5000) { Write-Warning 'Result limit reached; narrow the interval. Report is incomplete.' }
    foreach ($op in $operations) {
        [pscustomobject]@{
            Operation = $op
            MatchedUniqueRecords = [int]$counts[$op]
            ReturnedRecords = $records.Count
            UnmatchedScopeRecords = $unmatched
            LimitReached = ($records.Count -ge 5000)
            StartUtc = $StartUtc.UtcDateTime.ToString('o')
            EndUtc = $EndUtc.UtcDateTime.ToString('o')
            Scope = 'Bounded diagnostic sample; zero is not proof of no activity'
        }
    }
} finally {
    if ($connected) { Disconnect-ExchangeOnline -Confirm:$false }
}
