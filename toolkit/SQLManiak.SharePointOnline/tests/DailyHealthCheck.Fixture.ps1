function Read-SMDhcEvidence($root){
 . (Join-Path $root 'tests/Drift.Cases.ps1')
 $dir=Join-Path $root 'fixtures'
 @{
 Inventory=(Read-SMSnapshotFixture (Join-Path $dir 'Inventory.complete.json'))
 Security=(Read-SMSnapshotFixture (Join-Path $dir 'Permissions.synthetic.json'))
 Storage=(Read-SMSnapshotFixture (Join-Path $dir 'Storage.history.json'))
 Metadata=(Read-SMSnapshotFixture (Join-Path $dir 'Metadata.synthetic.json'))
 Search=(Read-SMSnapshotFixture (Join-Path $dir 'Search.synthetic.json'))
 Audit=(Read-SMSnapshotFixture (Join-Path $dir 'Audit.synthetic.json'))
 Drift=@{Baseline=(Read-SMSnapshotFixture (Join-Path $dir 'Configuration.baseline.json'));Current=(Read-SMSnapshotFixture (Join-Path $dir 'Configuration.current.json'))}
 }
}
