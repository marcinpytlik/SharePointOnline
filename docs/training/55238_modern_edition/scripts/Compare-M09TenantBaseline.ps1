#Requires -Version 5.1
[CmdletBinding()]
param(
 [Parameter(Mandatory)][string]$BaselinePath,
 [Parameter(Mandatory)][string]$CurrentPath
)
$ErrorActionPreference = 'Stop'
$a = Get-Content -LiteralPath $BaselinePath -Raw | ConvertFrom-Json
$b = Get-Content -LiteralPath $CurrentPath -Raw | ConvertFrom-Json
$names = @('SharingCapability','OneDriveSharingCapability','DefaultSharingLinkType','DefaultLinkPermission','StorageQuota')
foreach ($s in @($a,$b)) {
 if ($s.SchemaVersion -ne 1 -or $s.TenantAdminHost -notmatch '^[a-z0-9-]+-admin\.sharepoint\.com$' -or -not $s.Settings) { throw 'Invalid snapshot identity or schema.' }
 if (@($s.Settings.PSObject.Properties.Name).Count -ne $names.Count) { throw 'Unexpected settings count.' }
 foreach ($n in $names) {
  $p = $s.Settings.PSObject.Properties[$n]
  if (-not $p -or $p.Value -isnot [string] -or [string]::IsNullOrWhiteSpace($p.Value)) { throw "Missing or invalid setting: $n" }
 }
}
if ($a.TenantAdminHost -ne $b.TenantAdminHost) { throw 'Different tenant hosts.' }
foreach ($n in $names) {
 [pscustomobject]@{ Setting = $n; Baseline = $a.Settings.$n; Current = $b.Settings.$n; Status = if ($a.Settings.$n -ceq $b.Settings.$n) { 'MATCH' } else { 'DRIFT' } }
}
