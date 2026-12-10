function Read-SMSnapshotFixture($path){
 $doc=[System.Text.Json.JsonDocument]::Parse((Get-Content -LiteralPath $path -Raw))
 try{
  function Convert-Element($e){
   switch($e.ValueKind.ToString()){
    Object {$h=[ordered]@{};foreach($p in $e.EnumerateObject()){$h[$p.Name]=Convert-Element $p.Value};return $h}
    Array {return ,@(foreach($v in $e.EnumerateArray()){Convert-Element $v})}
    String {return $e.GetString()}
    Number {return $e.GetInt64()}
    True {return $true}
    False {return $false}
    Null {return $null}
    default {throw 'Unsupported fixture type.'}
   }
  }
  Convert-Element $doc.RootElement
 }finally{$doc.Dispose()}
}

function Get-SM04ITestCases {
 @(
 @{Name='MissingSite';Status='UNKNOWN';Mutate={param($b,$c) $c.Sites=@($c.Sites[0])}},
 @{Name='NullValue';Status='UNKNOWN';Mutate={param($b,$c) $c.Settings.DefaultLinkPermission=$null}},
 @{Name='MissingPartial';Status='UNKNOWN';Mutate={param($b,$c) $c.Complete=$false;$c.Settings.Remove('DefaultLinkPermission')}},
 @{Name='MissingComplete';Status='FAIL';Mutate={param($b,$c) $c.Settings.Remove('DefaultLinkPermission')}},
 @{Name='RelaxSharing';Status='FAIL';Mutate={param($b,$c) $c.Sites[0].Settings.SharingCapability='ExternalUserSharingOnly'}},
 @{Name='ForeignTenant';Status='REJECT';Mutate={param($b,$c) $c.TenantId='33333333-3333-4333-8333-333333333333'}},
 @{Name='Version';Status='REJECT';Mutate={param($b,$c) $c.BaselineVersion=2}},
 @{Name='Chronology';Status='REJECT';Mutate={param($b,$c) $c.CapturedUtc='2026-12-08T08:00:00Z'}},
 @{Name='IncompleteBaseline';Status='REJECT';Mutate={param($b,$c) $b.Complete=$false}},
 @{Name='UnknownSetting';Status='REJECT';Mutate={param($b,$c) $c.Settings['Unexpected']='test'}},
 @{Name='DuplicateSite';Status='REJECT';Mutate={param($b,$c) $c.Sites=@($c.Sites[0],$c.Sites[0])}},
 @{Name='ForeignSite';Status='REJECT';Mutate={param($b,$c) $c.Sites[0].Url='https://other.sharepoint.com/sites/LAB55238-IT'}},
 @{Name='InvalidQuota';Status='REJECT';Mutate={param($b,$c) $c.Sites[0].Settings.StorageQuotaMB='20480'}}
 )
}
