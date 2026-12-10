function Get-SMStorageSummary {
 [CmdletBinding()]
 param(
 [Parameter(Mandatory)][System.Collections.IDictionary]$Configuration,[Parameter(Mandatory)][guid]$RunId,
 [Parameter(Mandatory)][AllowEmptyCollection()][System.Collections.IDictionary[]]$Observations,
 [Parameter(Mandatory)][datetimeoffset]$AsOfUtc,
 [ValidateRange(1,99)][decimal]$WarningPercent=80,[ValidateRange(1,100)][decimal]$CriticalPercent=90,
 [ValidateRange(1,720)][int]$MaxAgeHours=48)
 $rows=@(Get-SMStorageAnalysis -Configuration $Configuration -RunId $RunId -Observations $Observations -AsOfUtc $AsOfUtc -WarningPercent $WarningPercent -CriticalPercent $CriticalPercent -MaxAgeHours $MaxAgeHours)
 $known=@($rows | Where-Object {$_.Check.Status -ne 'UNKNOWN'})
 $usage=[long]0;$quota=[long]0
 foreach($row in $known){$usage+=[long]$row.StorageUsageMB;$quota+=[long]$row.StorageQuotaMB}
 $counts=[ordered]@{}
 foreach($status in @('PASS','WARN','FAIL','UNKNOWN','BLOCKED','NOT RUN')){$counts[$status]=@($rows | Where-Object {$_.Check.Status -ceq $status}).Count}
 [pscustomobject][ordered]@{
 SchemaVersion=1;RunId=$RunId.ToString('D');Source='Synthetic';Scope='ApprovedSites';TenantWide=$false;AsOfUtc=$AsOfUtc.ToString('o')
 ExpectedCount=$Configuration.ApprovedSites.Count;KnownCapacityCount=$known.Count;KnownUsageMB=$usage;KnownQuotaMB=$quota
 Completeness=$(if($known.Count -eq $Configuration.ApprovedSites.Count){'Complete'}else{'Partial'})
 StatusCounts=$counts;Checks=@($rows | ForEach-Object {$_.Check})
 }
}
