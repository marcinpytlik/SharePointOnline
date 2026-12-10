function Get-SMMetadataSummary {
 [CmdletBinding()]
 param([Parameter(Mandatory)][System.Collections.IDictionary]$Configuration,[Parameter(Mandatory)][guid]$RunId,[Parameter(Mandatory)][System.Collections.IDictionary]$Snapshot)
 Assert-SMMetadataSnapshot -Configuration $Configuration -Snapshot $Snapshot
 if($RunId -eq [guid]::Empty){throw 'RunId must not be empty.'}
 $deps=@(Get-SMMetadataDependencies -Configuration $Configuration -Snapshot $Snapshot)
 $drift=@(Get-SMMetadataDrift -Configuration $Configuration -Snapshot $Snapshot)
 $missing=@($Configuration.ApprovedSites | Where-Object {$_ -cnotin @($Snapshot.Sites | ForEach-Object {$_.Url})})
 $partial=($missing.Count -gt 0 -or -not $Snapshot.TaxonomyComplete -or -not $Snapshot.BaselineComplete -or @($Snapshot.Sites | Where-Object {-not $_.Complete}).Count -gt 0 -or @($deps+$drift | Where-Object Status -eq UNKNOWN).Count -gt 0)
 $checks=[System.Collections.Generic.List[object]]::new()
 $n=0
 foreach($row in @($deps+$drift)){
  $n++;$checks.Add((New-SMCheckResult -RunId $RunId -CheckId ('Metadata.Observation'+$n) -Status $row.Status -ReasonCode ('METADATA_'+$row.Status)))
 }
 $coverage=New-SMCheckResult -RunId $RunId -CheckId Metadata.Coverage -Status $(if($partial){'UNKNOWN'}else{'PASS'}) -ReasonCode $(if($partial){'METADATA_COVERAGE_INCOMPLETE'}else{'SYNTHETIC_SCOPE_COMPLETE'})
 $checks.Add($coverage)
 $counts=[ordered]@{}
 foreach($status in @('PASS','WARN','FAIL','UNKNOWN','BLOCKED','NOT RUN')){$counts[$status]=@($checks.ToArray() | Where-Object Status -ceq $status).Count}
 [pscustomobject]@{SchemaVersion=1;RunId=$RunId.ToString('D');Source='Synthetic';Scope='ApprovedSites';TenantWide=$false;ExpectedCount=$Configuration.ApprovedSites.Count;ObservedCount=$Snapshot.Sites.Count;Completeness=$(if($partial){'Partial'}else{'Complete'});MissingSites=$missing;Dependencies=$deps;Drift=$drift;StatusCounts=$counts;Checks=@($checks.ToArray());CoverageCheck=$coverage}
}
