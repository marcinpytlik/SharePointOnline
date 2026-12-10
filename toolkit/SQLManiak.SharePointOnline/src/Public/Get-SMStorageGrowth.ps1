function Get-SMStorageGrowth {
 [CmdletBinding()]
 param(
 [Parameter(Mandatory)][System.Collections.IDictionary]$Configuration,[Parameter(Mandatory)][guid]$RunId,
 [Parameter(Mandatory)][AllowEmptyCollection()][System.Collections.IDictionary[]]$Observations,
 [Parameter(Mandatory)][datetimeoffset]$AsOfUtc,
 [ValidateRange(1,720)][int]$MaxAgeHours=48,[ValidateRange(1,720)][int]$MaxGapHours=48,
 [ValidateRange(1,1000000000)][decimal]$SpikeMBPerDay=2048)
 if($RunId -eq [guid]::Empty){throw 'RunId must not be empty.'}
 $series=@(Get-SMStorageSeries -Configuration $Configuration -Observations $Observations -AsOfUtc $AsOfUtc)
 $index=0
 foreach($entry in $series){
  $index++;$samples=$entry.Samples;$rate=$null;$peak=$null;$days=$null;$latest=$null;$quotaChanged=$false
  $status='UNKNOWN';$reason='INSUFFICIENT_HISTORY'
  if($samples.Count){$latest=$samples[-1]}
  if($samples.Count -ge 3){
   $days=($latest.CapturedUtc-$samples[0].CapturedUtc).TotalDays
   $quotaChanged=@($samples | Select-Object -ExpandProperty StorageQuotaMB -Unique).Count -gt 1
   $invalid=@($samples | Where-Object {$null -eq $_.StorageUsageMB -or $null -eq $_.StorageQuotaMB -or $_.StorageQuotaMB -eq 0}).Count -gt 0
   $gap=$false;$rates=[System.Collections.Generic.List[decimal]]::new()
   for($j=1;$j -lt $samples.Count;$j++){
    $interval=$samples[$j].CapturedUtc-$samples[$j-1].CapturedUtc
    if($interval.TotalHours -gt $MaxGapHours){$gap=$true}
    if(-not $invalid){$rates.Add(([decimal]$samples[$j].StorageUsageMB-[decimal]$samples[$j-1].StorageUsageMB)/[decimal]$interval.TotalDays)}
   }
   if(($AsOfUtc-$latest.CapturedUtc).TotalHours -gt $MaxAgeHours){$reason='STORAGE_OBSERVATION_STALE'}
   elseif($invalid){$reason='HISTORY_VALUE_UNKNOWN'}
   elseif($quotaChanged){$reason='QUOTA_CHANGED'}
   elseif($gap -or $days -lt 2){$reason='HISTORY_INTERVAL_UNSUITABLE'}
   else{
    $rate=([decimal]$latest.StorageUsageMB-[decimal]$samples[0].StorageUsageMB)/[decimal]$days
    $peak=($rates | Measure-Object -Maximum).Maximum
    if($peak -ge $SpikeMBPerDay){$status='WARN';$reason='GROWTH_SPIKE_OBSERVED'}
    else{$status='PASS';$reason='GROWTH_BELOW_SPIKE_THRESHOLD'}
   }
  }
  [pscustomobject][ordered]@{
   SchemaVersion=1;RunId=$RunId.ToString('D');Source='Synthetic';Url=$entry.Url;AsOfUtc=$AsOfUtc.ToString('o')
   SampleCount=$samples.Count;SpanDays=$days;AverageGrowthMBPerDay=$rate;PeakGrowthMBPerDay=$peak;QuotaChanged=$quotaChanged
   LatestUsageMB=$(if($null -ne $latest){$latest.StorageUsageMB}else{$null})
   LatestQuotaMB=$(if($null -ne $latest){$latest.StorageQuotaMB}else{$null})
   LatestUtc=$(if($null -ne $latest){$latest.CapturedUtc.ToString('o')}else{$null})
   Check=(New-SMCheckResult -RunId $RunId -CheckId ('Storage.Site'+$index+'.Growth') -Status $status -ReasonCode $reason)
  }
 }
}
