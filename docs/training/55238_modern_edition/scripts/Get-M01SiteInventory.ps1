#Requires -Version 5.1
[CmdletBinding()]
param([Parameter(Mandatory)][uri]$TenantAdminUrl)
$ErrorActionPreference = 'Stop'
if ($env:OS -ne 'Windows_NT') { throw 'SPO Management Shell requires Windows for this lab.' }
if ($TenantAdminUrl.Scheme -ne 'https' -or $TenantAdminUrl.Host -notmatch '^[a-z0-9-]+-admin\.sharepoint\.com$' -or $TenantAdminUrl.AbsolutePath -ne '/' -or $TenantAdminUrl.Query -or $TenantAdminUrl.Fragment -or $TenantAdminUrl.UserInfo -or -not $TenantAdminUrl.IsDefaultPort) {
    throw 'Specify a commercial-cloud SharePoint admin center root URL.'
}
if ($PSVersionTable.PSEdition -eq 'Core') {
    Import-Module Microsoft.Online.SharePoint.PowerShell -UseWindowsPowerShell -ErrorAction Stop
} else {
    Import-Module Microsoft.Online.SharePoint.PowerShell -ErrorAction Stop
}
if (-not (Get-Command Connect-SPOService).Parameters.ContainsKey('UseSystemBrowser')) {
    throw 'Update SPO Management Shell before using this demo.'
}
Write-Verbose "Target admin center: $($TenantAdminUrl.Host)"
$connected = $false
try {
    Connect-SPOService -Url $TenantAdminUrl.AbsoluteUri -UseSystemBrowser $true
    $connected = $true
    $sites = @(Get-SPOSite -Limit All -IncludePersonalSite $false)
    if ($sites.Count -eq 0) { throw 'No sites returned; verify scope and access.' }
    $sites | Group-Object Template | ForEach-Object {
        [pscustomobject]@{
            Template = $_.Name
            SiteCount = $_.Count
            StorageUsageMB = ($_.Group | Measure-Object -Property StorageUsageCurrent -Sum).Sum
        }
    } | Sort-Object Template
} finally {
    if ($connected) { Disconnect-SPOService }
}
