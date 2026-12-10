#Requires -Version 5.1
[CmdletBinding()]
param(
    [Parameter(Mandatory)][uri]$TenantAdminUrl,
    [Parameter(Mandatory)][uri]$SiteUrl
)
$ErrorActionPreference = 'Stop'
if ($env:OS -ne 'Windows_NT') { throw 'Windows is required for this lab.' }
if ($TenantAdminUrl.Scheme -ne 'https' -or
    $TenantAdminUrl.Host -notmatch '^[a-z0-9-]+-admin\.sharepoint\.com$' -or
    $TenantAdminUrl.AbsolutePath -ne '/' -or $TenantAdminUrl.Query -or
    $TenantAdminUrl.Fragment -or $TenantAdminUrl.UserInfo -or
    -not $TenantAdminUrl.IsDefaultPort) { throw 'Invalid commercial-cloud admin URL.' }
$expectedHost = $TenantAdminUrl.Host -replace '-admin\.sharepoint\.com$', '.sharepoint.com'
if ($SiteUrl.Scheme -ne 'https' -or $SiteUrl.Host -ne $expectedHost -or
    $SiteUrl.AbsolutePath -notmatch '^/sites/LAB55238-M02-[a-zA-Z0-9-]+/?$' -or
    $SiteUrl.Query -or $SiteUrl.Fragment -or $SiteUrl.UserInfo -or
    -not $SiteUrl.IsDefaultPort) { throw 'Expected an explicit M02 lab site in the same tenant.' }
if ($PSVersionTable.PSEdition -eq 'Core') {
    Import-Module Microsoft.Online.SharePoint.PowerShell -UseWindowsPowerShell -ErrorAction Stop
} else {
    Import-Module Microsoft.Online.SharePoint.PowerShell -ErrorAction Stop
}
if (-not (Get-Command Connect-SPOService).Parameters.ContainsKey('UseSystemBrowser')) {
    throw 'Update SPO Management Shell.'
}
$connected = $false
try {
    Connect-SPOService -Url $TenantAdminUrl.AbsoluteUri -UseSystemBrowser $true
    $connected = $true
    $tenant = Get-SPOTenant
    # Identity rather than Limit/Filter: some policy properties otherwise default.
    $site = Get-SPOSite -Identity $SiteUrl.AbsoluteUri
    if (-not $site -or ([uri]$site.Url).AbsoluteUri.TrimEnd('/') -ne $SiteUrl.AbsoluteUri.TrimEnd('/')) {
        throw 'Unexpected site identity.'
    }
    $rank = @{
        Disabled = 0
        ExistingExternalUserSharingOnly = 1
        ExternalUserSharingOnly = 2
        ExternalUserAndGuestSharing = 3
    }
    $tenantSharing = [string]$tenant.SharingCapability
    $siteSharing = [string]$site.SharingCapability
    if (-not $rank.ContainsKey($tenantSharing) -or -not $rank.ContainsKey($siteSharing)) {
        throw 'Unknown sharing capability; review module and policy.'
    }
    $ceiling = if ($rank[$tenantSharing] -le $rank[$siteSharing]) { $tenantSharing } else { $siteSharing }
    [pscustomobject]@{
        TenantSharingCapability = $tenantSharing
        SiteSharingCapability = $siteSharing
        ConfiguredSharingCeiling = $ceiling
        SiteTemplate = $site.Template
        LockState = $site.LockState
        CapturedUtc = [datetime]::UtcNow.ToString('o')
        Scope = 'Configuration only; not effective access'
    }
} finally {
    if ($connected) { Disconnect-SPOService }
}
