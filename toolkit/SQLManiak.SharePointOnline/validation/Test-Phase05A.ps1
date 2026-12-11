#Requires -Version 7.4
[CmdletBinding()]
param()
$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
& (Join-Path $PSScriptRoot 'Test-Phase04L.ps1')
function Assert-Design([System.Collections.IDictionary]$d){
 if($d.schemaVersion -ne 1 -or $d.phase -cne '05A' -or $d.kind -cne 'ArchitectureDesignOnly'){throw 'Invalid governance design header'}
 if($d.baseline.moduleVersion -cne '0.12.0' -or $d.baseline.publicFunctions -ne 33 -or $d.baseline.resultSchemaVersion -ne 1 -or $d.baseline.pesterTests -ne 123){throw 'Baseline mismatch'}
 if($d.scope.environment -cne 'Lab' -or $d.scope.productionAllowed -isnot [bool] -or $d.scope.productionAllowed -ne $false -or $d.scope.exactApprovedSiteRequired -ne $true -or $d.scope.independentTenantBindingRequired -ne $true){throw 'Unsafe scope'}
 foreach($name in @('runtimeEnabled','automaticRemediation','automaticConsent','inlineSecrets','automaticDeletion')){
  if($d.capabilities[$name] -isnot [bool] -or $d.capabilities[$name] -ne $false){throw "Unsafe capability: $name"}
 }
 if($d.data.allowedSource -cne 'Synthetic'){throw 'Source mismatch'}
 foreach($name in @('historyEnabled','notificationDeliveryEnabled','retainRawProviderPayload','unknownIsPass')){
  if($d.data[$name] -isnot [bool] -or $d.data[$name] -ne $false){throw "Unsafe data policy: $name"}
 }
 if(($d.lifecycle.states -join ',') -cne 'Requested,Admitted,Collecting,Analyzing,Reporting,Persisting,Evaluating,Completed,Blocked,Failed,Cancelled,Partial'){throw 'Lifecycle mismatch'}
 if(($d.lifecycle.terminal -join ',') -cne 'Completed,Blocked,Failed,Cancelled,Partial'){throw 'Terminal states mismatch'}
 if(($d.nextPhases -join ',') -cne '05B,05C,05D,05E,05F,05G,05H,05I,06,07'){throw 'Roadmap mismatch'}
}
$raw=Get-Content -LiteralPath (Join-Path $root 'governance/architecture-contract.json') -Raw
$design=ConvertFrom-Json -InputObject $raw -AsHashtable
Assert-Design $design
Write-Host 'PASS Phase05A design baseline and safety boundaries'
$mutations=@(
 @{Group='scope';Key='productionAllowed';Value=$true},
 @{Group='capabilities';Key='runtimeEnabled';Value=$true},
 @{Group='capabilities';Key='automaticRemediation';Value=$true},
 @{Group='capabilities';Key='inlineSecrets';Value=$true},
 @{Group='data';Key='unknownIsPass';Value=$true},
 @{Group='data';Key='allowedSource';Value='Live'},
 @{Group='scope';Key='independentTenantBindingRequired';Value=$false},
 @{Group='capabilities';Key='automaticConsent';Value=$null}
)
foreach($m in $mutations){
 $copy=ConvertFrom-Json -InputObject $raw -AsHashtable
 $copy[$m.Group][$m.Key]=$m.Value
 $rejected=$false
 try{Assert-Design $copy}catch{$rejected=$true}
 if(-not $rejected){throw "Mutation accepted: $($m.Key)"}
}
Write-Host "PASS Phase05A negative design mutations: $($mutations.Count)/$($mutations.Count)"
$controls=@(Import-Csv -LiteralPath (Join-Path $root 'docs/governance/Control_Matrix.csv'))
$expected=@(1..11 | ForEach-Object {'G{0:D2}' -f $_})
if($controls.Count -ne 11 -or ($controls.ControlId -join ',') -cne ($expected -join ',')){throw 'Control matrix IDs mismatch'}
foreach($c in $controls){
 foreach($key in @('Domain','Owner','RequiredEvidence','ImplementationPhase','State')){if([string]::IsNullOrWhiteSpace($c.$key)){throw "Empty control field: $($c.ControlId)/$key"}}
 if($c.ImplementationPhase -cnotin $design.nextPhases -or $c.State -cnotin @('PLANNED','NOT_RUN')){throw "Invalid planned control: $($c.ControlId)"}
}
Write-Host 'PASS Phase05A controls: 11/11'
$adr=Get-Content -LiteralPath (Join-Path $root 'docs/governance/Decisions.md') -Raw
$ids=@([regex]::Matches($adr,'(?m)^\| (ADR-05\d{2}) \|') | ForEach-Object {$_.Groups[1].Value})
if(($ids -join ',') -cne ((1..10|ForEach-Object{'ADR-05{0:D2}' -f $_}) -join ',')){throw 'ADR mismatch'}
Write-Host 'PASS Phase05A architecture decisions: 10/10'
foreach($n in @('Architecture.md','Operating_Model.md','Decisions.md','Control_Matrix.csv')){
 if(-not(Test-Path -LiteralPath (Join-Path $root "docs/governance/$n") -PathType Leaf)){throw "Missing governance artifact: $n"}
}
Write-Host 'PASS Phase05A architecture acceptance (offline design only); runtime NOT RUN.'
