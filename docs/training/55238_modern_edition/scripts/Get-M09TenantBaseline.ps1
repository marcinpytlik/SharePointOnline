#Requires -Version 5.1
[CmdletBinding()]
param(
 [Parameter(Mandatory)][uri]$TenantAdminUrl,
 [string]$OutputPath
)
$ErrorActionPreference = 'Stop'
if ($env:OS -ne 'Windows_NT') { throw 'Windows required.' }
if ($TenantAdminUrl.Scheme -ne 'https' -or $TenantAdminUrl.Host -notmatch '^[a-z0-9-]+-admin\.sharepoint\.com$' -or $TenantAdminUrl.AbsolutePath -ne '/' -or $TenantAdminUrl.Query -or $TenantAdminUrl.Fragment -or $TenantAdminUrl.UserInfo -or -not $TenantAdminUrl.IsDefaultPort) { throw 'Invalid admin URL.' }
if ($PSVersionTable.PSEdition -eq 'Core') { Import-Module Microsoft.Online.SharePoint.PowerShell -UseWindowsPowerShell } else { Import-Module Microsoft.Online.SharePoint.PowerShell }
if (-not (Get-Command Connect-SPOService).Parameters.ContainsKey('UseSystemBrowser')) { throw 'Update SPO module.' }
$connected = $false
try {
 Connect-SPOService -Url $TenantAdminUrl.AbsoluteUri -UseSystemBrowser $true
 $connected = $true
 $tenant = Get-SPOTenant
 $settings = [ordered]@{}
 foreach ($name in @('SharingCapability','OneDriveSharingCapability','DefaultSharingLinkType','DefaultLinkPermission','StorageQuota')) {
  $prop = $tenant.PSObject.Properties[$name]
  if (-not $prop -or $null -eq $prop.Value) { throw "Missing tenant property: $name" }
  $settings[$name] = [string]$prop.Value
 }
 $snapshot = [pscustomobject]@{ SchemaVersion = 1; TenantAdminHost = $TenantAdminUrl.Host; CapturedUtc = [datetime]::UtcNow.ToString('o'); Settings = [pscustomobject]$settings }
 if ($OutputPath) {
  $full = [IO.Path]::GetFullPath($OutputPath)
  $json = $snapshot | ConvertTo-Json -Depth 5
  $bytes = [Text.UTF8Encoding]::new($false).GetBytes($json)
  $stream = [IO.File]::Open($full,[IO.FileMode]::CreateNew,[IO.FileAccess]::Write)
  try { $stream.Write($bytes,0,$bytes.Length) } finally { $stream.Dispose() }
 }
 $snapshot
} finally { if ($connected) { Disconnect-SPOService } }
