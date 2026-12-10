function Get-SMAuditAnalysis {
 [CmdletBinding()]
 param([Parameter(Mandatory)][System.Collections.IDictionary]$Configuration,[Parameter(Mandatory)][guid]$RunId,
 [Parameter(Mandatory)][AllowEmptyCollection()][System.Collections.IDictionary[]]$Observations,
 [Parameter(Mandatory)][datetimeoffset]$StartUtc,[Parameter(Mandatory)][datetimeoffset]$EndUtc,
 [ValidateRange(1,10000)][int]$DeleteWarningCount=1)
 Assert-SMConfiguration -Config $Configuration
 if($RunId -eq [guid]::Empty -or $StartUtc.Offset -ne [timespan]::Zero -or $EndUtc.Offset -ne [timespan]::Zero -or $EndUtc -le $StartUtc -or ($EndUtc-$StartUtc).TotalHours -gt 24){throw 'Invalid audit window or run.'}
 function RequireKeys($row,$keys){
  if($row -isnot [System.Collections.IDictionary]){throw 'Invalid audit object.'}
  foreach($key in $keys){if(-not (@($row.Keys) -ccontains $key)){throw "Missing audit field: $key"}}
 }
 function AssertSymbol($v){
  if($v -isnot [string] -or $v -cnotmatch '^[A-Za-z0-9][A-Za-z0-9_-]{0,79}$'){throw 'Invalid audit symbolic identifier.'}
 }
 $sites=[System.Collections.Generic.Dictionary[string,object]]::new([StringComparer]::Ordinal)
 $globalIds=[System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
 foreach($o in $Observations){
  RequireKeys $o @('Url','Complete','LimitReached','ControlEventId','Events')
  if($o.Url -isnot [string] -or -not(Test-SMSiteScope -Configuration $Configuration -SiteUrl $o.Url) -or $sites.ContainsKey($o.Url)){throw 'Invalid or duplicate audit site.'}
  if($o.Complete -isnot [bool] -or $o.LimitReached -isnot [bool] -or $o.Events -isnot [array] -or $o.Events.Count -gt 10000){throw 'Invalid audit coverage or collection.'}
  AssertSymbol $o.ControlEventId
  $events=[System.Collections.Generic.Dictionary[string,object]]::new([StringComparer]::OrdinalIgnoreCase)
  $duplicates=0
  foreach($e in $o.Events){
   RequireKeys $e @('Id','Utc','Actor','Operation','Resource')
   foreach($key in @('Id','Actor','Operation','Resource')){AssertSymbol $e[$key]}
   $stamp=[datetimeoffset]::MinValue
   if($e.Utc -isnot [string] -or $e.Utc -cnotmatch '^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(?:\.\d{1,7})?(?:Z|\+00:00)$' -or -not [datetimeoffset]::TryParse($e.Utc,[cultureinfo]::InvariantCulture,[System.Globalization.DateTimeStyles]::None,[ref]$stamp) -or $stamp.Offset -ne [timespan]::Zero -or $stamp -lt $StartUtc -or $stamp -ge $EndUtc){throw 'Audit timestamp outside UTC window.'}
   $record=[pscustomobject]@{Id=$e.Id;Utc=$stamp;Actor=$e.Actor;Operation=$e.Operation;Resource=$e.Resource}
   if($events.ContainsKey($e.Id)){
    $old=$events[$e.Id]
    if($old.Utc -ne $record.Utc -or $old.Actor -cne $record.Actor -or $old.Operation -cne $record.Operation -or $old.Resource -cne $record.Resource){throw 'Conflicting duplicate audit event.'}
    $duplicates++;continue
   }
   if(-not $globalIds.Add($e.Id)){throw 'Audit event repeated across sites.'}
   $events.Add($e.Id,$record)
  }
  $rows=@($events.Values)
  $known=@('FileUploaded','FileAccessed','FileModified','FileDeleted','FileDownloaded','FileRecycled')
  $unknown=@($rows | Where-Object Operation -cnotin $known).Count
  $control=$events.ContainsKey($o.ControlEventId)
  $complete=($o.Complete -and -not $o.LimitReached -and $control -and $unknown -eq 0)
  $deletes=@($rows | Where-Object Operation -cin @('FileDeleted','FileRecycled')).Count
  $sites.Add($o.Url,[pscustomobject]@{RawCount=$o.Events.Count;UniqueCount=$events.Count;DuplicateCount=$duplicates;ControlFound=$control;Complete=$complete;LimitReached=$o.LimitReached;UnknownOperationCount=$unknown;DeleteCount=$deletes;ByOperation=@($rows | Group-Object -Property Operation -CaseSensitive | Sort-Object Name | Select-Object Name,Count);ByActor=@($rows | Group-Object -Property Actor -CaseSensitive | Sort-Object Name | Select-Object Name,Count)})
 }
 $index=0
 foreach($url in $Configuration.ApprovedSites){
  $index++
  if(-not $sites.ContainsKey($url)){
   [pscustomobject]@{Url=$url;Observed=$false;Complete=$false;RawCount=0;UniqueCount=0;DuplicateCount=0;ControlFound=$false;LimitReached=$null;UnknownOperationCount=0;DeleteCount=0;ByOperation=@();ByActor=@();Checks=@((New-SMCheckResult -RunId $RunId -CheckId "Audit.Site$index.Coverage" -Status UNKNOWN -ReasonCode AUDIT_SITE_MISSING),(New-SMCheckResult -RunId $RunId -CheckId "Audit.Site$index.DeleteActivity" -Status UNKNOWN -ReasonCode AUDIT_SITE_MISSING))}
   continue
  }
  $s=$sites[$url]
  $coverageReason=if($s.LimitReached){'AUDIT_LIMIT_REACHED'}elseif(-not $s.ControlFound){'AUDIT_CONTROL_MISSING'}elseif(-not $s.Complete){'AUDIT_EVIDENCE_INCOMPLETE'}else{'AUDIT_DECLARED_SCOPE_COMPLETE'}
  $activityStatus=if($s.DeleteCount -ge $DeleteWarningCount){'WARN'}elseif($s.Complete){'PASS'}else{'UNKNOWN'}
  $activityReason=if($activityStatus -eq 'WARN'){'DELETE_THRESHOLD_OBSERVED'}elseif($activityStatus -eq 'PASS'){'DELETE_BELOW_THRESHOLD'}else{'AUDIT_EVIDENCE_INCOMPLETE'}
  [pscustomobject]@{Url=$url;Observed=$true;Complete=$s.Complete;RawCount=$s.RawCount;UniqueCount=$s.UniqueCount;DuplicateCount=$s.DuplicateCount;ControlFound=$s.ControlFound;LimitReached=$s.LimitReached;UnknownOperationCount=$s.UnknownOperationCount;DeleteCount=$s.DeleteCount;ByOperation=$s.ByOperation;ByActor=$s.ByActor;Checks=@((New-SMCheckResult -RunId $RunId -CheckId "Audit.Site$index.Coverage" -Status $(if($s.Complete){'PASS'}else{'UNKNOWN'}) -ReasonCode $coverageReason),(New-SMCheckResult -RunId $RunId -CheckId "Audit.Site$index.DeleteActivity" -Status $activityStatus -ReasonCode $activityReason))}
 }
}
