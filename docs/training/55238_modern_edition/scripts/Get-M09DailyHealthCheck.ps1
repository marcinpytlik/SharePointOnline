#Requires -Version 5.1
[CmdletBinding()]
param(
 [Parameter(Mandatory)][uri]$TenantAdminUrl,
 [Parameter(Mandatory)][uri]$SiteUrl,
 [Parameter(Mandatory)][string]$BaselinePath
)
$ErrorActionPreference = 'Stop'
if ($env:OS -ne 'Windows_NT') { throw 'Windows required.' }
if ($TenantAdminUrl.Scheme -ne 'https' -or $TenantAdminUrl.Host -notmatch '^[a-z0-9-]+-admin\.sharepoint\.com$' -or $TenantAdminUrl.AbsolutePath -ne '/' -or $TenantAdminUrl.Query -or $TenantAdminUrl.Fragment -or $TenantAdminUrl.UserInfo -or -not $TenantAdminUrl.IsDefaultPort) { throw 'Invalid admin URL.' }
$expected = $TenantAdminUrl.Host -replace '-admin\.sharepoint\.com$','.sharepoint.com'
if ($SiteUrl.Scheme -ne 'https' -or $SiteUrl.Host -ne $expected -or $SiteUrl.AbsolutePath -notmatch '^/sites/LAB55238-M09-Ops/?$' -or $SiteUrl.Query -or $SiteUrl.Fragment -or $SiteUrl.UserInfo -or -not $SiteUrl.IsDefaultPort) { throw 'Invalid lab site URL.' }
function New-Check($Name,$Status,$Detail) {
 [pscustomobject]@{ Check=$Name; Status=$Status; Detail=$Detail; CapturedUtc=[datetime]::UtcNow.ToString('o') }
}
$temp = [IO.Path]::Combine([IO.Path]::GetTempPath(),([guid]::NewGuid().ToString()+'.json'))
try {
 try {
  $null = & (Join-Path $PSScriptRoot 'Get-M09TenantBaseline.ps1') -TenantAdminUrl $TenantAdminUrl -OutputPath $temp
  $diff = @(& (Join-Path $PSScriptRoot 'Compare-M09TenantBaseline.ps1') -BaselinePath $BaselinePath -CurrentPath $temp)
  $drift = @($diff | Where-Object Status -eq 'DRIFT').Count
  New-Check 'Configuration' $(if ($drift) {'WARN'} else {'PASS'}) "Changed settings: $drift"
 } catch { New-Check 'Configuration' 'UNKNOWN' 'Baseline capture or comparison failed.' }
 $connected = $false
 try {
  Connect-SPOService -Url $TenantAdminUrl.AbsoluteUri -UseSystemBrowser $true
  $connected = $true
  $site = Get-SPOSite -Identity $SiteUrl.AbsoluteUri
  if (-not $site -or ([uri]$site.Url).AbsoluteUri.TrimEnd('/') -ne $SiteUrl.AbsoluteUri.TrimEnd('/')) { throw 'Unexpected site.' }
  if ($null -eq $site.StorageQuota -or $null -eq $site.StorageUsageCurrent -or $site.StorageQuota -le 0 -or $site.StorageUsageCurrent -lt 0) { New-Check 'SiteQuotaRatio' 'UNKNOWN' 'Quota data unavailable.' }
  else {
   $ratio = 100.0 * $site.StorageUsageCurrent / $site.StorageQuota
   $status = if ($ratio -ge 90) {'FAIL'} elseif ($ratio -ge 80) {'WARN'} else {'PASS'}
   New-Check 'SiteQuotaRatio' $status ('{0:N1}% of reported site quota; not tenant utilization' -f $ratio)
  }
  $lock = [string]$site.LockState
  if ($lock -eq 'Unlock') { New-Check 'LockState' 'PASS' $lock }
  elseif ($lock -in @('NoAccess','ReadOnly','NoAdditions')) { New-Check 'LockState' 'WARN' $lock }
  else { New-Check 'LockState' 'UNKNOWN' 'Unrecognized lock state.' }
 } catch {
  New-Check 'SiteRead' 'UNKNOWN' 'Site read failed.'
 } finally { if ($connected) { Disconnect-SPOService } }
 New-Check 'ServiceHealth' 'UNKNOWN' 'Run M01 Service Health separately.'
 New-Check 'RecoveryReadiness' 'UNKNOWN' 'Review latest approved restore test manually.'
} finally { if (Test-Path -LiteralPath $temp) { Remove-Item -LiteralPath $temp -Force } }
