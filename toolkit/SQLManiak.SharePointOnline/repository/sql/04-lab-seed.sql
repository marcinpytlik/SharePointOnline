SET XACT_ABORT ON;
IF DB_NAME() <> N'SQLManiakSPOHistoryLab' THROW 51000,'Dedicated lab database required.',1;
DECLARE @tenant uniqueidentifier='11111111-1111-4111-8111-111111111111';
DECLARE @anchor datetime2(0)=DATEADD(minute,DATEDIFF(minute,CONVERT(datetime2,'20000101'),SYSUTCDATETIME()),CONVERT(datetime2,'20000101'));
BEGIN TRAN;
IF EXISTS(SELECT 1 FROM gov.Tenant WHERE TenantId=@tenant) THROW 51020,'Already seeded; use a fresh lab database.',1;
INSERT gov.Tenant VALUES(@tenant,'Lab');
INSERT gov.PolicyRevision VALUES(@tenant,1);
INSERT ops.Schedule VALUES(@tenant,1,@anchor,1,0,60,180);
-- Zero grace is too narrow for actual test timing; use 60-minute interval and 5-minute grace.
UPDATE ops.Schedule SET IntervalMinutes=60,GraceMinutes=5 WHERE TenantId=@tenant;
INSERT ops.Lease(TenantId) VALUES(@tenant);
COMMIT;
SELECT @tenant TenantId,@anchor AnchorUtc;
