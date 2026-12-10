function Get-SMStorageForecast {
 [CmdletBinding()]
 param(
 [Parameter(Mandatory)][System.Collections.IDictionary]$Configuration,[Parameter(Mandatory)][guid]$RunId,
 [Parameter(Mandatory)][AllowEmptyCollection()][System.Collections.IDictionary[]]$Observations,
 [Parameter(Mandatory)][datetimeoffset]$AsOfUtc,[ValidateRange(1,720)][int]$MaxAgeHours=48,
 [ValidateRange(1,720)][int]$MaxGapHours=48,[ValidateRange(1,1000000000)][decimal]$SpikeMBPerDay=2048,
 [ValidateRange(1,3650)][int]$ForecastHorizonDays=365,[ValidateRange(1,3650)][int]$AlertDays=30)
 if($AlertDays -gt $ForecastHorizonDays){throw 'Alert window exceeds forecast horizon.'}
 $growth=@(Get-SMStorageGrowth -Configuration $Configuration -RunId $RunId -Observations $Observations -AsOfUtc $AsOfUtc -MaxAgeHours $MaxAgeHours -MaxGapHours $MaxGapHours -SpikeMBPerDay $SpikeMBPerDay)
 $index=0
 foreach($g in $growth){
  $index++;$remaining=$null;$days=$null;$date=$null;$status='UNKNOWN';$reason=$g.Check.ReasonCode
  $fresh=($null -ne $g.LatestUtc -and ($AsOfUtc-[datetimeoffset]::Parse($g.LatestUtc,[cultureinfo]::InvariantCulture)).TotalHours -le $MaxAgeHours)
  if($fresh -and $null -ne $g.LatestUsageMB -and $null -ne $g.LatestQuotaMB -and $g.LatestQuotaMB -gt 0){
   $remaining=[long]$g.LatestQuotaMB-[long]$g.LatestUsageMB
   if($remaining -le 0){$days=0;$date=$g.LatestUtc;$status='FAIL';$reason='QUOTA_REACHED_AT_SAMPLE'}
   elseif($g.Check.Status -eq 'WARN'){$reason='FORECAST_WITHHELD_SPIKE'}
   elseif($null -ne $g.AverageGrowthMBPerDay){
    if($g.AverageGrowthMBPerDay -le 0){$reason='NONPOSITIVE_GROWTH_NO_ESTIMATE'}
    else{
     $estimate=[decimal]$remaining/$g.AverageGrowthMBPerDay
     if($estimate -gt $ForecastHorizonDays){$reason='FORECAST_BEYOND_HORIZON'}
     else{
      $days=$estimate
      $date=([datetimeoffset]::Parse($g.LatestUtc,[cultureinfo]::InvariantCulture)).AddDays([double]$days).ToString('o')
      if([datetimeoffset]::Parse($date) -le $AsOfUtc.AddDays($AlertDays)){$status='WARN';$reason='QUOTA_ESTIMATE_WITHIN_ALERT_WINDOW'}
      else{$status='PASS';$reason='QUOTA_ESTIMATE_OUTSIDE_ALERT_WINDOW'}
     }
    }
   }
  }
  [pscustomobject][ordered]@{
   SchemaVersion=1;RunId=$RunId.ToString('D');Source='Synthetic';Url=$g.Url;AsOfUtc=$AsOfUtc.ToString('o')
   LatestUtc=$g.LatestUtc;RemainingMB=$remaining;AverageGrowthMBPerDay=$g.AverageGrowthMBPerDay
   DaysFromLatestSample=$days;EstimatedQuotaUtc=$date
   Check=(New-SMCheckResult -RunId $RunId -CheckId ('Storage.Site'+$index+'.Forecast') -Status $status -ReasonCode $reason)
  }
 }
}
