function Get-SMSiteInventory {
 [CmdletBinding()]
 param(
 [Parameter(Mandatory)][System.Collections.IDictionary]$Configuration,
 [Parameter(Mandatory)][guid]$RunId,
 [Parameter(Mandatory)][AllowEmptyCollection()][System.Collections.IDictionary[]]$Observations
 )
 Assert-SMConfiguration -Config $Configuration
 if($RunId -eq [guid]::Empty){throw 'RunId must not be empty.'}
 if($Observations.Count -gt $Configuration.ApprovedSites.Count){throw 'Too many observations.'}
 $seen=[System.Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
 $records=[System.Collections.Generic.List[object]]::new()
 foreach($observation in $Observations){
  $record=ConvertTo-SMSiteRecord -Configuration $Configuration -Observation $observation
  if(-not $seen.Add($record.Url)){throw 'Duplicate site observation.'}
  $records.Add($record)
 }
 $missing=@($Configuration.ApprovedSites | Where-Object {-not $seen.Contains($_)})
 $incomplete=@($records.ToArray() | Where-Object {$_.UnknownFields.Count -gt 0})
 $complete=($missing.Count -eq 0 -and $incomplete.Count -eq 0)
 $status=if($complete){'PASS'}else{'UNKNOWN'}
 $reason=if($complete){'APPROVED_SCOPE_COMPLETE'}else{'APPROVED_SCOPE_INCOMPLETE'}
 [pscustomobject][ordered]@{
 SchemaVersion=1;RunId=$RunId.ToString('D');Source='Synthetic';Scope='ApprovedSites';TenantWide=$false
 ExpectedCount=$Configuration.ApprovedSites.Count;ObservedCount=$records.Count
 Completeness=if($complete){'Complete'}else{'Partial'}
 MissingSites=$missing;IncompleteRecordCount=$incomplete.Count;Records=@($records.ToArray())
 Check=(New-SMCheckResult -RunId $RunId -CheckId Inventory.ApprovedSites -Status $status -ReasonCode $reason)
 }
}
