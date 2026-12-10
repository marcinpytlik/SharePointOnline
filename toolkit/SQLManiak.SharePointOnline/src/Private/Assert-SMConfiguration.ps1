function Assert-SMConfiguration {
 param([Parameter(Mandatory)][System.Collections.IDictionary]$Config)
 $keys = @('SchemaVersion','TenantId','TenantName','ClientId','Environment','ApprovedSites')
 if ($Config.Count -ne $keys.Count) { throw 'Unexpected configuration fields.' }
 foreach ($key in $keys) {
  if (-not (@($Config.Keys) -ccontains $key)) { throw "Missing configuration field: $key" }
 }
 if ($Config.SchemaVersion -isnot [long] -and $Config.SchemaVersion -isnot [int]) { throw 'Invalid schema type.' }
 if ($Config.SchemaVersion -ne 1) { throw 'Unsupported schema.' }
 foreach ($key in @('TenantId','ClientId')) {
  $parsed = [guid]::Empty
  if ($Config[$key] -isnot [string] -or -not [guid]::TryParseExact($Config[$key],'D',[ref]$parsed) -or $parsed -eq [guid]::Empty) { throw "Invalid GUID: $key" }
 }
 if ($Config.TenantName -isnot [string] -or $Config.TenantName -cnotmatch '^[a-z0-9][a-z0-9-]{0,61}[a-z0-9]$') { throw 'Invalid tenant name.' }
 if ($Config.Environment -isnot [string] -or $Config.Environment -cne 'Lab') { throw 'Only Lab environment is supported.' }
 if ($Config.ApprovedSites -isnot [array] -or $Config.ApprovedSites.Count -lt 1 -or $Config.ApprovedSites.Count -gt 100) { throw 'Invalid approved sites array.' }
 $hostName = $Config.TenantName + '.sharepoint.com'
 $pattern = '^https://' + [regex]::Escape($hostName) + '/sites/LAB55238-[A-Za-z0-9-]+$'
 $seen = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
 foreach ($site in $Config.ApprovedSites) {
  if ($site -isnot [string] -or $site -cnotmatch $pattern -or -not $seen.Add($site)) { throw 'Invalid or duplicate approved site.' }
 }
}
