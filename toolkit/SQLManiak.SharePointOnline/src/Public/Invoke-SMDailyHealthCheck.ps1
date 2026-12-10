function Invoke-SMDailyHealthCheck {
 [CmdletBinding()]
 param(
 [Parameter(Mandatory)][System.Collections.IDictionary]$Configuration,
 [Parameter(Mandatory)][guid]$RunId,
 [Parameter(Mandatory)][System.Collections.IDictionary]$Evidence,
 [Parameter(Mandatory)][datetimeoffset]$AsOfUtc,
 [Parameter(Mandatory)][datetimeoffset]$AuditStartUtc,
 [Parameter(Mandatory)][datetimeoffset]$AuditEndUtc
 )
 $ErrorActionPreference='Stop'
 Assert-SMConfiguration -Config $Configuration
 if($RunId -eq [guid]::Empty -or $AsOfUtc.Offset -ne [timespan]::Zero -or $AuditStartUtc.Offset -ne [timespan]::Zero -or $AuditEndUtc.Offset -ne [timespan]::Zero -or $AuditEndUtc -gt $AsOfUtc -or $AuditEndUtc -le $AuditStartUtc -or ($AuditEndUtc-$AuditStartUtc).TotalHours -gt 24){throw 'Invalid run or UTC window.'}
 $names=@('Inventory','Security','Storage','Metadata','Search','Audit','Drift')
 foreach($key in $Evidence.Keys){if($key -cnotin $names){throw 'Unexpected evidence section.'}}
 $sections=[System.Collections.Generic.List[object]]::new()
 $all=[System.Collections.Generic.List[object]]::new()
 $globalIds=[System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
 $statuses=@('PASS','WARN','FAIL','UNKNOWN','BLOCKED','NOT RUN')
 $started=[datetime]::UtcNow
 foreach($name in $names){
  $timer=[diagnostics.stopwatch]::StartNew()
  $state='Completed';$complete='Partial';$checks=@();$detail=$null
  if(-not (@($Evidence.Keys) -ccontains $name) -or $null -eq $Evidence[$name]){
   $state='NotRun'
   $checks=@(New-SMCheckResult -RunId $RunId -CheckId ('DHC.'+$name+'.Execution') -Status 'NOT RUN' -ReasonCode EVIDENCE_NOT_SUPPLIED)
  }else{
   try{
    $p=@{Configuration=$Configuration;RunId=$RunId}
    $inputData=$Evidence[$name]
    switch($name){
     Inventory {$detail=Get-SMSiteInventory @p -Observations $inputData;$checks=@($detail.Check)}
     Security {$detail=Get-SMPermissionsAnalysis @p -Observations $inputData;$checks=@($detail.Checks)}
     Storage {
      $capacity=@(Get-SMStorageAnalysis @p -Observations $inputData -AsOfUtc $AsOfUtc)
      $growth=@(Get-SMStorageGrowth @p -Observations $inputData -AsOfUtc $AsOfUtc)
      $forecast=@(Get-SMStorageForecast @p -Observations $inputData -AsOfUtc $AsOfUtc)
      $checks=@(foreach($row in @($capacity+$growth+$forecast)){$row.Check})
      $detail=[pscustomobject]@{Capacity=$capacity;Growth=$growth;Forecast=$forecast;Completeness=$(if(@($checks | Where-Object Status -eq UNKNOWN).Count){'Partial'}else{'Complete'})}
     }
     Metadata {$detail=Get-SMMetadataSummary @p -Snapshot $inputData;$checks=@($detail.Checks)}
     Search {$detail=Get-SMSearchSummary @p -Observations $inputData;$checks=@($detail.Checks)}
     Audit {$detail=Get-SMAuditSummary @p -Observations $inputData -StartUtc $AuditStartUtc -EndUtc $AuditEndUtc;$checks=@($detail.Checks)}
     Drift {
      if($inputData -isnot [System.Collections.IDictionary] -or $inputData.Count -ne 2 -or -not (@($inputData.Keys) -ccontains 'Baseline') -or -not (@($inputData.Keys) -ccontains 'Current')){throw 'Invalid drift envelope.'}
      if([datetimeoffset]$inputData.Current.CapturedUtc -gt $AsOfUtc){throw 'Future current snapshot.'}
      $detail=Compare-SMConfigurationBaseline @p -Baseline $inputData.Baseline -Current $inputData.Current;$checks=@($detail.Checks)
     }
    }
    $localIds=[System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
    if($checks.Count -eq 0){throw 'Empty diagnostic result.'}
    foreach($check in $checks){
     if($null -eq $check -or $check.SchemaVersion -ne 1 -or $check.RunId -cne $RunId.ToString('D') -or $check.Status -cnotin $statuses -or -not $localIds.Add($check.CheckId) -or $globalIds.Contains($check.CheckId)){throw 'Invalid section result contract.'}
    }
    $complete=if($detail.Completeness -ceq 'Complete' -and -not @($checks | Where-Object Status -in @('UNKNOWN','BLOCKED','NOT RUN')).Count){'Complete'}else{'Partial'}
   }catch{
    # Never export exception text: provider or input diagnostics can contain sensitive data.
    $state='Error';$complete='Partial';$detail=$null
    $checks=@(New-SMCheckResult -RunId $RunId -CheckId ('DHC.'+$name+'.Execution') -Status UNKNOWN -ReasonCode SECTION_EXECUTION_ERROR)
   }
  }
  $timer.Stop()
  foreach($check in $checks){[void]$globalIds.Add($check.CheckId);$all.Add($check)}
  $sections.Add([pscustomobject]@{Name=$name;Execution=$state;Completeness=$complete;DurationMs=$timer.ElapsedMilliseconds;Checks=$checks;Detail=$detail})
 }
 $counts=[ordered]@{}
 foreach($status in $statuses){$counts[$status]=@($all.ToArray() | Where-Object Status -ceq $status).Count}
 $partial=@($sections.ToArray() | Where-Object Completeness -ne Complete).Count -gt 0
 $overall=if($counts.FAIL){'FAIL'}elseif($counts.WARN){'WARN'}elseif($partial){'UNKNOWN'}else{'PASS'}
 [pscustomobject][ordered]@{
  SchemaVersion=1;RunId=$RunId.ToString('D');Source='Synthetic';Scope='ApprovedSites';TenantWide=$false;RuntimeEnabled=$false
  AsOfUtc=$AsOfUtc.ToString('o');StartedUtc=$started.ToString('o');FinishedUtc=[datetime]::UtcNow.ToString('o')
  Execution=$(if(@($sections.ToArray() | Where-Object Execution -ne Completed).Count){'Partial'}else{'Complete'})
  Completeness=$(if($partial){'Partial'}else{'Complete'});OverallStatus=$overall
  Sections=@($sections.ToArray());Checks=@($all.ToArray());StatusCounts=$counts
 }
}
