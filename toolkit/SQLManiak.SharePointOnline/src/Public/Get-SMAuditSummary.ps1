function Get-SMAuditSummary {
 [CmdletBinding()]
 param([Parameter(Mandatory)][System.Collections.IDictionary]$Configuration,[Parameter(Mandatory)][guid]$RunId,
 [Parameter(Mandatory)][AllowEmptyCollection()][System.Collections.IDictionary[]]$Observations,
 [Parameter(Mandatory)][datetimeoffset]$StartUtc,[Parameter(Mandatory)][datetimeoffset]$EndUtc,
 [ValidateRange(1,10000)][int]$DeleteWarningCount=1)
 $rows=@(Get-SMAuditAnalysis @PSBoundParameters)
 $checks=@($rows | ForEach-Object {$_.Checks})
 $counts=[ordered]@{}
 foreach($status in @('PASS','WARN','FAIL','UNKNOWN','BLOCKED','NOT RUN')){$counts[$status]=@($checks | Where-Object Status -ceq $status).Count}
 $raw=0;$unique=0;$duplicates=0
 foreach($row in $rows){$raw+=$row.RawCount;$unique+=$row.UniqueCount;$duplicates+=$row.DuplicateCount}
 [pscustomobject]@{SchemaVersion=1;RunId=$RunId.ToString('D');Source='Synthetic';Scope='ApprovedSites';TenantWide=$false;StartUtc=$StartUtc.ToString('o');EndUtc=$EndUtc.ToString('o');ExpectedCount=$rows.Count;ObservedCount=@($rows | Where-Object Observed).Count;Completeness=$(if(@($rows | Where-Object {-not $_.Complete}).Count){'Partial'}else{'Complete'});RawCount=$raw;UniqueCount=$unique;DuplicateCount=$duplicates;Sites=$rows;StatusCounts=$counts;Checks=$checks}
}
