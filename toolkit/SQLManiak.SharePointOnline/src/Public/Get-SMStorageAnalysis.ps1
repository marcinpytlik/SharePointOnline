function Get-SMStorageAnalysis {
 [CmdletBinding()]
 param(
 [Parameter(Mandatory)][System.Collections.IDictionary]$Configuration,[Parameter(Mandatory)][guid]$RunId,
 [Parameter(Mandatory)][AllowEmptyCollection()][System.Collections.IDictionary[]]$Observations,
 [Parameter(Mandatory)][datetimeoffset]$AsOfUtc,
 [ValidateRange(1,99)][decimal]$WarningPercent=80,[ValidateRange(1,100)][decimal]$CriticalPercent=90,
 [ValidateRange(1,720)][int]$MaxAgeHours=48)
 if($RunId -eq [guid]::Empty -or $WarningPercent -ge $CriticalPercent){throw 'Invalid run or threshold ordering.'}
 $series=@(Get-SMStorageSeries -Configuration $Configuration -Observations $Observations -AsOfUtc $AsOfUtc)
 $index=0
 foreach($entry in $series){
  $index++;$latest=$null;$ratio=$null;$age=$null;$usage=$null;$quota=$null;$free=$null
  $status='UNKNOWN';$reason='STORAGE_OBSERVATION_MISSING'
  if($entry.Samples.Count){
   $latest=$entry.Samples[-1];$age=($AsOfUtc-$latest.CapturedUtc).TotalHours
   $usage=$latest.StorageUsageMB;$quota=$latest.StorageQuotaMB
   if($null -eq $usage -or $null -eq $quota -or $quota -eq 0){$reason='STORAGE_VALUE_UNKNOWN'}
   else{
    $ratio=[decimal]$usage*100/[decimal]$quota;$free=[long]$quota-[long]$usage
    if($age -gt $MaxAgeHours){$reason='STORAGE_OBSERVATION_STALE'}
    elseif($ratio -ge $CriticalPercent){$status='FAIL';$reason='STORAGE_CRITICAL'}
    elseif($ratio -ge $WarningPercent){$status='WARN';$reason='STORAGE_WARNING'}
    else{$status='PASS';$reason='STORAGE_BELOW_WARNING'}
   }
  }
  [pscustomobject][ordered]@{
   SchemaVersion=1;RunId=$RunId.ToString('D');Source='Synthetic';Url=$entry.Url;AsOfUtc=$AsOfUtc.ToString('o')
   ObservedUtc=$(if($null -ne $latest){$latest.CapturedUtc.ToString('o')}else{$null})
   AgeHours=$age;StorageUsageMB=$usage;StorageQuotaMB=$quota;FreeMB=$free;UsedPercent=$ratio
   WarningPercent=$WarningPercent;CriticalPercent=$CriticalPercent
   Check=(New-SMCheckResult -RunId $RunId -CheckId ('Storage.Site'+$index+'.Capacity') -Status $status -ReasonCode $reason)
  }
 }
}
