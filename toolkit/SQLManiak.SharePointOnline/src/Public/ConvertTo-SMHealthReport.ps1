function ConvertTo-SMHealthReport {
 [CmdletBinding()]
 param([Parameter(Mandatory)]$HealthCheck)
 $ErrorActionPreference='Stop'
 $h=$HealthCheck
 $id=[guid]::Empty
 if($h.SchemaVersion -ne 1 -or -not [guid]::TryParseExact($h.RunId,'D',[ref]$id) -or $id -eq [guid]::Empty -or $h.Source -cne 'Synthetic' -or $h.Scope -cne 'ApprovedSites' -or $h.TenantWide -isnot [bool] -or $h.TenantWide -or $h.RuntimeEnabled -isnot [bool] -or $h.RuntimeEnabled){throw 'Unsupported health report envelope.'}
 $names=@('Inventory','Security','Storage','Metadata','Search','Audit','Drift')
 $states=@('PASS','WARN','FAIL','UNKNOWN','BLOCKED','NOT RUN')
 $counts=[ordered]@{}
 foreach($s in $states){$counts[$s]=0}
 $rows=[System.Collections.Generic.List[object]]::new()
 $sections=[System.Collections.Generic.List[object]]::new()
 $ids=[System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
 if(@($h.Sections).Count -ne 7){throw 'Invalid section count.'}
 $i=0
 foreach($section in $h.Sections){
  if($section.Name -cne $names[$i] -or $section.Execution -cnotin @('Completed','Error','NotRun') -or $section.Completeness -cnotin @('Complete','Partial') -or $section.DurationMs -lt 0){throw 'Invalid section envelope.'}
  $i++
  $sc=[ordered]@{}
  foreach($s in $states){$sc[$s]=0}
  if(@($section.Checks).Count -eq 0){throw 'Empty section.'}
  foreach($c in $section.Checks){
   if($c.SchemaVersion -ne 1 -or $c.RunId -cne $h.RunId -or $c.Status -cnotin $states -or $c.CheckId -isnot [string] -or $c.CheckId -cnotmatch '^[A-Za-z][A-Za-z0-9._-]{0,79}$' -or $c.ReasonCode -isnot [string] -or $c.ReasonCode -cnotmatch '^[A-Z][A-Z0-9_]{0,79}$' -or -not $ids.Add($c.CheckId)){throw 'Invalid check contract.'}
   $sc[$c.Status]++;$counts[$c.Status]++
   $rows.Add([pscustomobject][ordered]@{RunId=$id.ToString('D');Section=$section.Name;CheckId=$c.CheckId;Status=$c.Status;ReasonCode=$c.ReasonCode})
  }
  if($section.Execution -ceq 'NotRun' -and ($sc['NOT RUN'] -ne 1 -or @($section.Checks).Count -ne 1)){throw 'Invalid not-run section.'}
  if($section.Execution -ceq 'Error' -and ($sc.UNKNOWN -ne 1 -or @($section.Checks).Count -ne 1)){throw 'Invalid error section.'}
  if($section.Execution -ceq 'Completed' -and $sc['NOT RUN']){throw 'Invalid completed section.'}
  if($section.Completeness -eq 'Complete' -and ($section.Execution -ne 'Completed' -or $sc.UNKNOWN -or $sc.BLOCKED -or $sc['NOT RUN'])){throw 'Contradictory section completeness.'}
  $sections.Add([pscustomobject][ordered]@{Name=$section.Name;Execution=$section.Execution;Completeness=$section.Completeness;CheckCount=@($section.Checks).Count;StatusCounts=$sc})
 }
 if(@($h.Checks).Count -ne $rows.Count){throw 'Flattened check count mismatch.'}
 for($j=0;$j -lt $rows.Count;$j++){
  $c=$h.Checks[$j];$v=$rows[$j]
  if($c.RunId -cne $v.RunId -or $c.CheckId -cne $v.CheckId -or $c.Status -cne $v.Status -or $c.ReasonCode -cne $v.ReasonCode){throw 'Flattened check mismatch.'}
 }
 if($h.StatusCounts -isnot [System.Collections.IDictionary] -or $h.StatusCounts.Count -ne 6){throw 'Invalid status counts.'}
 foreach($s in $states){if(-not (@($h.StatusCounts.Keys) -ccontains $s) -or ($h.StatusCounts[$s] -isnot [int] -and $h.StatusCounts[$s] -isnot [long]) -or $h.StatusCounts[$s] -ne $counts[$s]){throw 'Status count mismatch.'}}
 $execution=if(@($sections.ToArray() | Where-Object Execution -ne Completed).Count){'Partial'}else{'Complete'}
 $coverage=if(@($sections.ToArray() | Where-Object Completeness -ne Complete).Count){'Partial'}else{'Complete'}
 $overall=if($counts.FAIL){'FAIL'}elseif($counts.WARN){'WARN'}elseif($coverage -eq 'Partial'){'UNKNOWN'}else{'PASS'}
 if($h.Execution -cne $execution -or $h.Completeness -cne $coverage -or $h.OverallStatus -cne $overall){throw 'Health status mismatch.'}
 $stamp=[datetimeoffset]::MinValue
 if($h.AsOfUtc -isnot [string] -or $h.AsOfUtc -cnotmatch '^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(?:\.\d{1,7})?(?:Z|\+00:00)$' -or -not [datetimeoffset]::TryParse($h.AsOfUtc,[cultureinfo]::InvariantCulture,[System.Globalization.DateTimeStyles]::None,[ref]$stamp) -or $stamp.Offset -ne [timespan]::Zero){throw 'Invalid report time.'}
 [pscustomobject][ordered]@{SchemaVersion=1;RunId=$id.ToString('D');Source='Synthetic';Scope='ApprovedSites';TenantWide=$false;RuntimeEnabled=$false;AsOfUtc=$stamp.ToString('o');Execution=$execution;Completeness=$coverage;OverallStatus=$overall;StatusCounts=$counts;Sections=@($sections.ToArray());Checks=@($rows.ToArray())}
}
