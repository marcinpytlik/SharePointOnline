#Requires -Version 7.0
[CmdletBinding()]
param(
    [Parameter(Mandatory)][uri]$SiteUrl,
    [Parameter(Mandatory)][guid]$ClientId,
    [ValidateSet('Site','Tenant')][string]$Scope = 'Site',
    [switch]$AllowTenantCatalogRead
)
$ErrorActionPreference = 'Stop'
if ($ClientId -eq [guid]::Empty) { throw 'Specify an approved Entra application client ID.' }
if ($SiteUrl.Scheme -ne 'https' -or
    $SiteUrl.Host -notmatch '^[a-z0-9-]+\.sharepoint\.com$' -or
    $SiteUrl.AbsolutePath -notmatch '^/sites/LAB55238-M07-Apps/?$' -or
    $SiteUrl.Query -or $SiteUrl.Fragment -or $SiteUrl.UserInfo -or
    -not $SiteUrl.IsDefaultPort) { throw 'Expected the explicit M07 lab site URL.' }
if ($Scope -eq 'Tenant' -and -not $AllowTenantCatalogRead) {
    throw 'Tenant catalog read requires explicit opt-in in the dedicated lab tenant.'
}
Import-Module PnP.PowerShell -ErrorAction Stop
# Run in a fresh process; use current connection for compatible cleanup.
Connect-PnPOnline -Url $SiteUrl.AbsoluteUri -Interactive -ClientId $ClientId.ToString()
try {
    $web = Get-PnPWeb -Includes Url
    if (([uri]$web.Url).AbsoluteUri.TrimEnd('/') -ne $SiteUrl.AbsoluteUri.TrimEnd('/')) {
        throw 'Unexpected site identity.'
    }
    $apps = @(Get-PnPApp -Scope $Scope)
    foreach ($app in $apps) {
        [pscustomobject]@{
            Scope = $Scope
            AppId = $app.Id
            Title = $app.Title
            CatalogVersion = $app.AppCatalogVersion
            InstalledVersion = $app.InstalledVersion
            Deployed = $app.Deployed
            CapturedUtc = [datetime]::UtcNow.ToString('o')
        }
    }
    if ($apps.Count -eq 0) { Write-Warning 'No apps returned; verify catalog existence and access.' }
} finally {
    Disconnect-PnPOnline
}
