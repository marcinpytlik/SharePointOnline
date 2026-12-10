function Get-SMSearchSummary {
 [CmdletBinding()]
 param([Parameter(Mandatory)][System.Collections.IDictionary]$Configuration,[Parameter(Mandatory)][guid]$RunId,[Parameter(Mandatory)][AllowEmptyCollection()][System.Collections.IDictionary[]]$Observations)
 Assert-SMSearchObservations -Configuration $Configuration -Observations $Observations
 if($RunId -eq [guid]::Empty){throw 'RunId must not be empty.'}
 $schema=@(Get-SMSearchSchemaAnalysis -Configuration $Configuration -Observations $Observations)
 $probes=@(Get-SMSearchDiagnostics -Configuration $Configuration -Observations $Observations)
 $missing=@($Configuration.ApprovedSites | Where-Object {$_ -cnotin @($Observations | ForEach-Object {$_.Url})})
 $partial=($missing.Count -gt 0 -or @($schema+$probes | Where-Object Status -eq UNKNOWN).Count -gt 0)
 foreach($site in $Observations){if(-not $site.Complete -or $site.Schema.Count -eq 0 -or $site.Probes.Count -ne 4 -or @($site.Probes | Where-Object {-not $_.Complete}).Count -gt 0){$partial=$true}}
 $checks=[System.Collections.Generic.List[object]]::new();$n=0
 foreach($row in @($schema+$probes)){$n++;$checks.Add((New-SMCheckResult -RunId $RunId -CheckId ('Search.Observation'+$n) -Status $row.Status -ReasonCode $row.ReasonCode))}
 $coverage=New-SMCheckResult -RunId $RunId -CheckId Search.Coverage -Status $(if($partial){'UNKNOWN'}else{'PASS'}) -ReasonCode $(if($partial){'SEARCH_EVIDENCE_INCOMPLETE'}else{'SYNTHETIC_SCOPE_COMPLETE'})
 $checks.Add($coverage)
 $counts=[ordered]@{}
 foreach($status in @('PASS','WARN','FAIL','UNKNOWN','BLOCKED','NOT RUN')){$counts[$status]=@($checks.ToArray() | Where-Object Status -ceq $status).Count}
 [pscustomobject]@{SchemaVersion=1;RunId=$RunId.ToString('D');Source='Synthetic';Scope='ApprovedSites';TenantWide=$false;ExpectedCount=$Configuration.ApprovedSites.Count;ObservedCount=$Observations.Count;Completeness=$(if($partial){'Partial'}else{'Complete'});MissingSites=$missing;Schema=$schema;Probes=$probes;Checks=@($checks.ToArray());StatusCounts=$counts;CoverageCheck=$coverage}
}
