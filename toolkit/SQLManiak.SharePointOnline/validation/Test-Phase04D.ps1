#Requires -Version 7.4
[CmdletBinding()]
param()
$ErrorActionPreference='Stop'
& (Join-Path $PSScriptRoot 'Test-Phase04C.ps1')
$root=Split-Path $PSScriptRoot -Parent
Import-Module (Join-Path $root 'src/SQLManiak.SharePointOnline.psd1') -Force
try {
 $c=Import-SMConfiguration -Path (Join-Path $root 'config/lab.example.json')
 $json=Get-Content -LiteralPath (Join-Path $root 'fixtures/Permissions.synthetic.json') -Raw
 . (Join-Path $root 'tests/Permissions.Cases.ps1')
 $d=@(ConvertFrom-Json -InputObject $json -AsHashtable)
 $names=@(Get-Command -Module SQLManiak.SharePointOnline | Select-Object -ExpandProperty Name | Sort-Object)
 if(@('ConvertTo-SMPermissionRecord','ConvertTo-SMSiteRecord','Get-SMPermissionsAnalysis','Get-SMProviderPreflight','Get-SMSecuritySummary','Get-SMSiteInventory','Get-SMSiteInventorySummary','Get-SMTenantInventory','Get-SMToolkitInfo','Import-SMConfiguration','New-SMCheckResult','New-SMConnectionPlan','Test-SMSiteScope' | Where-Object { $_ -notin $names }).Count -ne 0){throw 'Unexpected exports.'}
 Write-Host 'PASS Phase04D required public exports: 13/13'
 $run=[guid]::NewGuid()
 $a=Get-SMPermissionsAnalysis -Configuration $c -RunId $run -Observations $d
 $s=Get-SMSecuritySummary -Configuration $c -RunId $run -Observations $d
 if($a.Checks.Count -ne 11 -or $a.Completeness -cne 'Complete' -or $s.StatusCounts.PASS -ne 3 -or $s.StatusCounts.WARN -ne 7 -or $s.StatusCounts.FAIL -ne 1 -or $s.StatusCounts.UNKNOWN -ne 0 -or $s.TenantWide){throw 'Security summary mismatch.'}
 if($a.Sites[0].UniqueResourceCount -ne 1 -or $a.Sites[1].ExternalWriteAssignmentCount -ne 1 -or $a.Sites[1].ActiveAnyoneLinkCount -ne 1){throw 'Security counts mismatch.'}
 Write-Host 'PASS Phase04D synthetic checks: 11 (3 PASS, 7 WARN, 1 FAIL)'
 $partial=0;$negative=0
 foreach($case in Get-SM04DTestCases){
  $d=@(ConvertFrom-Json -InputObject $json -AsHashtable)
  $data=& $case.Mutate $d
  $params=@{Configuration=$c;RunId=$run;Observations=$data}
  if($case.Expected -eq 'REJECT'){
   $rejected=$false
   try{$null=Get-SMPermissionsAnalysis @params}catch{$rejected=$true}
   if(-not $rejected){throw "Invalid observation accepted: $($case.Name)"}
   $negative++
  }else{
   $a=Get-SMPermissionsAnalysis @params
   if($a.Completeness -cne 'Partial' -or $a.CoverageCheck.Status -cne 'UNKNOWN'){throw "False coverage: $($case.Name)"}
   $partial++
  }
 }
 if($partial -ne 8 -or $negative -ne 6){throw 'Invalid test case count.'}
 Write-Host 'PASS Phase04D partial coverage: 8/8'
 Write-Host 'PASS Phase04D negative observations: 6/6'
 $d=@(ConvertFrom-Json -InputObject $json -AsHashtable)
 $d[1].LinksComplete=$false
 $a=Get-SMPermissionsAnalysis -Configuration $c -RunId $run -Observations $d
 if(($a.Sites[1].Checks | Where-Object CheckId -like '*.AnyoneLinks').Status -cne 'WARN'){throw 'Positive observation lost.'}
 $d[0].Permissions=@();$d[0].PermissionsComplete=$false
 $a=Get-SMPermissionsAnalysis -Configuration $c -RunId $run -Observations $d
 if(($a.Sites[0].Checks | Where-Object CheckId -like '*.ExternalWrite').Status -cne 'UNKNOWN'){throw 'False negative PASS.'}
 Write-Host 'PASS Phase04D incomplete evidence rules: 2/2'
}finally{Remove-Module SQLManiak.SharePointOnline -ErrorAction SilentlyContinue}
Write-Host 'PASS Phase04D permissions analysis (offline only); tenant runtime NOT RUN.'
