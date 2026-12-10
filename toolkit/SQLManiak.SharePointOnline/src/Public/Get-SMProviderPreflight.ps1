function Get-SMProviderPreflight {
 [CmdletBinding()]
 param([Parameter(Mandatory)][ValidateSet('PnP','SPO','Graph','EXO')][string]$Provider,[Parameter(Mandatory)][version]$MinimumVersion)
 $moduleName = switch ($Provider) {
  'PnP' {'PnP.PowerShell'}
  'SPO' {'Microsoft.Online.SharePoint.PowerShell'}
  'Graph' {'Microsoft.Graph.Authentication'}
  'EXO' {'ExchangeOnlineManagement'}
 }
 $available = @(Get-Module -ListAvailable -Name $moduleName | Sort-Object Version -Descending)
 $version = if ($available.Count) { $available[0].Version.ToString() } else { $null }
 $status = if ($Provider -eq 'SPO' -and -not $IsWindows) {'BLOCKED'} elseif (-not $available.Count) {'BLOCKED'} elseif ($available[0].Version -lt $MinimumVersion) {'BLOCKED'} else {'UNKNOWN'}
 $reason = if ($Provider -eq 'SPO' -and -not $IsWindows) {'WINDOWS_REQUIRED'} elseif (-not $available.Count) {'MODULE_MISSING'} elseif ($available[0].Version -lt $MinimumVersion) {'VERSION_TOO_LOW'} else {'RUNTIME_COMPATIBILITY_UNVERIFIED'}
 [pscustomobject][ordered]@{Provider=$Provider;ModuleName=$moduleName;InstalledVersion=$version;MinimumVersion=$MinimumVersion.ToString();Status=$status;ReasonCode=$reason}
}
