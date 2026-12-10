BeforeAll {
 $root=Split-Path $PSScriptRoot -Parent
 Import-Module (Join-Path $root 'src/SQLManiak.SharePointOnline.psd1') -Force
 $c=Import-SMConfiguration -Path (Join-Path $root 'config/lab.example.json')
 $json=Get-Content -LiteralPath (Join-Path $root 'fixtures/Permissions.synthetic.json') -Raw
 . (Join-Path $PSScriptRoot 'Permissions.Cases.ps1')
}
Describe 'Phase04D security' {
 It 'counts complete fixture without claiming compliance' {
  $d=@(ConvertFrom-Json -InputObject $json -AsHashtable)
  $s=Get-SMSecuritySummary -Configuration $c -RunId ([guid]::NewGuid()) -Observations $d
  $s.StatusCounts.PASS | Should -Be 3
  $s.StatusCounts.WARN | Should -Be 7
  $s.StatusCounts.FAIL | Should -Be 1
  $s.Completeness | Should -BeExactly Complete
  $s.TenantWide | Should -BeFalse
 }
 It 'evaluates all partial and rejection cases' {
  foreach($case in Get-SM04DTestCases){
   $d=@(ConvertFrom-Json -InputObject $json -AsHashtable)
   $data=& $case.Mutate $d
   $params=@{Configuration=$c;RunId=[guid]::NewGuid();Observations=$data}
   if($case.Expected -eq 'REJECT'){
    {Get-SMPermissionsAnalysis @params} | Should -Throw
   }else{
    $a=Get-SMPermissionsAnalysis @params
    $a.CoverageCheck.Status | Should -BeExactly UNKNOWN
    $a.Completeness | Should -BeExactly Partial
   }
  }
 }
 It 'preserves positive warnings under incomplete coverage' {
  $d=@(ConvertFrom-Json -InputObject $json -AsHashtable)
  $d[1].LinksComplete=$false
  $a=Get-SMPermissionsAnalysis -Configuration $c -RunId ([guid]::NewGuid()) -Observations $d
  $a.Sites[1].ActiveAnyoneLinkCount | Should -Be 1
  ($a.Sites[1].Checks | Where-Object CheckId -like '*.AnyoneLinks').Status | Should -BeExactly WARN
 }
 It 'does not infer absence from incomplete empty observations' {
  $d=@(ConvertFrom-Json -InputObject $json -AsHashtable)
  $d[0].Permissions=@();$d[0].PermissionsComplete=$false
  $a=Get-SMPermissionsAnalysis -Configuration $c -RunId ([guid]::NewGuid()) -Observations $d
  ($a.Sites[0].Checks | Where-Object CheckId -like '*.ExternalWrite').Status | Should -BeExactly UNKNOWN
 }
}
AfterAll {Remove-Module SQLManiak.SharePointOnline -ErrorAction SilentlyContinue}
