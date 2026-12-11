SET NOCOUNT ON;
SET XACT_ABORT ON;
IF DB_NAME() <> N'SQLManiakSPOHistoryLab' THROW 51200,'Dedicated lab required.',1;
DECLARE @tenant uniqueidentifier='$(TenantId)',@run uniqueidentifier='$(RunId)',@slot datetime2(0)=DATEADD(second,-1,CONVERT(datetime2(0),SYSUTCDATETIME())),@reason varchar(40),@valid bit;
IF @tenant='11111111-1111-4111-8111-111111111111' THROW 51210,'Separate fixture required.',1;
DECLARE @json varchar(max)=CONVERT(varchar(max),CONVERT(varbinary(max),'$(FixtureHex)',2));
DECLARE @events table(Sequence int PRIMARY KEY,EventId uniqueidentifier,RunId uniqueidentifier,CapturedUtc datetime2(0),EventType varchar(20),Outcome varchar(20),ReasonCode varchar(80),PreviousHash binary(32),EventHash binary(32));
INSERT @events SELECT Sequence,EventId,RunId,CONVERT(datetime2(0),LEFT(CapturedUtc,19),126),EventType,Outcome,ReasonCode,CONVERT(binary(32),PreviousHash,2),CONVERT(binary(32),EventHash,2)
FROM OPENJSON(@json) WITH(Sequence int,EventId uniqueidentifier,RunId uniqueidentifier,CapturedUtc varchar(20),EventType varchar(20),Outcome varchar(20),ReasonCode varchar(80),PreviousHash varchar(64),EventHash varchar(64));
IF (SELECT COUNT(*) FROM @events)<>10 OR EXISTS(SELECT 1 FROM @events WHERE RunId<>@run OR EventHash<>ops.AuditHash(EventId,RunId,Sequence,CapturedUtc,EventType,Outcome,ReasonCode,PreviousHash)) THROW 51211,'PowerShell/SQL hash mismatch.',1;
PRINT 'PASS Phase05F.4 PowerShell/SQL SHA256 parity: 10/10';
BEGIN TRAN;
INSERT gov.Tenant VALUES(@tenant,'Lab');
INSERT gov.PolicyRevision VALUES(@tenant,1);
INSERT ops.Schedule VALUES(@tenant,1,@slot,60,5,600,900);
INSERT ops.Lease(TenantId) VALUES(@tenant);
COMMIT;
EXEC ops.TransitionLease @tenant,0,'Acquire',@run,NULL,@slot,@reason OUTPUT;
IF ISNULL(@reason,'')<>'LEASE_ACQUIRED' THROW 51212,'Fixture acquire failed.',1;
DECLARE @i int=1,@id uniqueidentifier,@utc datetime2(0),@type varchar(20),@outcome varchar(20),@eventReason varchar(80),@prev binary(32),@hash binary(32),@bad binary(32),@rejected bit;
SELECT @id=EventId,@utc=CapturedUtc,@type=EventType,@outcome=Outcome,@eventReason=ReasonCode,@prev=PreviousHash,@hash=EventHash FROM @events WHERE Sequence=1;
SET @rejected=0; SET @bad=CONVERT(binary(32),0);
BEGIN TRY EXEC ops.AppendAuditEvent @tenant,@run,1,1,@id,@utc,@type,@outcome,@eventReason,@prev,@bad; END TRY BEGIN CATCH IF ERROR_NUMBER()<>51202 THROW; SET @rejected=1; END CATCH;
IF @rejected=0 THROW 51213,'Wrong hash accepted.',1;
SET @rejected=0;
BEGIN TRY EXEC ops.AppendAuditEvent @tenant,@run,0,1,@id,@utc,@type,@outcome,@eventReason,@prev,@hash; END TRY BEGIN CATCH IF ERROR_NUMBER()<>51203 THROW; SET @rejected=1; END CATCH;
IF @rejected=0 THROW 51213,'Wrong fence accepted.',1;
SET @rejected=0; SET @bad=ops.AuditHash(@id,@run,1,@utc,'Completed','Recorded','RUN_COMPLETED',@prev);
BEGIN TRY EXEC ops.AppendAuditEvent @tenant,@run,1,1,@id,@utc,'Completed','Recorded','RUN_COMPLETED',@prev,@bad; END TRY BEGIN CATCH IF ERROR_NUMBER()<>51206 THROW; SET @rejected=1; END CATCH;
IF @rejected=0 OR EXISTS(SELECT 1 FROM ops.AuditEvent WHERE TenantId=@tenant) THROW 51213,'Invalid genesis accepted.',1;
PRINT 'PASS Phase05F.4 wrong hash, fence and genesis rejected';
WHILE @i<=10
BEGIN
 SELECT @id=EventId,@utc=CapturedUtc,@type=EventType,@outcome=Outcome,@eventReason=ReasonCode,@prev=PreviousHash,@hash=EventHash FROM @events WHERE Sequence=@i;
 EXEC ops.AppendAuditEvent @tenant,@run,1,@i,@id,@utc,@type,@outcome,@eventReason,@prev,@hash,@reason OUTPUT;
 IF ISNULL(@reason,'')<>'STORED' THROW 51214,'Append failed.',1;
 IF @i=1
 BEGIN
  EXEC ops.AppendAuditEvent @tenant,@run,1,@i,@id,@utc,@type,@outcome,@eventReason,@prev,@hash,@reason OUTPUT;
  IF ISNULL(@reason,'')<>'ALREADY_STORED' THROW 51214,'Replay failed.',1;
  -- Correct hash for an out-of-order sequence; must fail independently of hashing.
  SET @bad=ops.AuditHash(@id,@run,3,@utc,'Identity','Accepted','IDENTITY_MATCH',@hash);
  SET @rejected=0;
  BEGIN TRY EXEC ops.AppendAuditEvent @tenant,@run,1,3,@id,@utc,'Identity','Accepted','IDENTITY_MATCH',@hash,@bad; END TRY BEGIN CATCH IF ERROR_NUMBER()<>51205 THROW; SET @rejected=1; END CATCH;
  IF @rejected=0 THROW 51214,'Out-of-order append accepted.',1;
 END;
 IF @i IN (5,10)
 BEGIN
  EXEC ops.CreateAuditCheckpoint @tenant,@run,@i,@hash,@reason OUTPUT;
  IF ISNULL(@reason,'')<>'STORED' THROW 51215,'Checkpoint failed.',1;
 END;
 SET @i+=1;
END;
EXEC ops.CreateAuditCheckpoint @tenant,@run,10,@hash,@reason OUTPUT;
IF ISNULL(@reason,'')<>'ALREADY_STORED' THROW 51215,'Checkpoint replay failed.',1;
EXEC ops.VerifyAuditChain @tenant,@run,10,@hash,@valid OUTPUT,@reason OUTPUT;
IF ISNULL(@valid,0)<>1 OR ISNULL(@reason,'')<>'CHAIN_VALID' THROW 51216,'Chain invalid.',1;
EXEC ops.VerifyAuditChain @tenant,@run,9,@hash,@valid OUTPUT,@reason OUTPUT;
IF ISNULL(@valid,1)<>0 OR ISNULL(@reason,'')<>'CHECKPOINT_MISMATCH' THROW 51216,'External count mismatch not detected.',1;
SET @id=NEWID(); SET @bad=ops.AuditHash(@id,@run,11,@utc,'Cancelled','Recorded','RUN_CANCELLED',@hash);
SET @rejected=0;
BEGIN TRY EXEC ops.AppendAuditEvent @tenant,@run,1,11,@id,@utc,'Cancelled','Recorded','RUN_CANCELLED',@hash,@bad; END TRY BEGIN CATCH IF ERROR_NUMBER()<>51205 THROW; SET @rejected=1; END CATCH;
IF @rejected=0 THROW 51216,'Append after terminal accepted.',1;
PRINT 'PASS Phase05F.4 append, replay, checkpoints, order and terminal gate';
-- Privileged fault injection, only into this generated synthetic fixture, always rolled back.
BEGIN TRY
 BEGIN TRAN;
 UPDATE ops.AuditEvent SET ReasonCode='TAMPERED' WHERE TenantId=@tenant AND RunId=@run AND Sequence=4;
 IF NOT EXISTS(SELECT 1 FROM ops.AuditChainState(@tenant,@run) WHERE Valid=0) THROW 51217,'Tamper not detected.',1;
 ROLLBACK;
 BEGIN TRAN;
 UPDATE ops.AuditCheckpoint SET HeadHash=CONVERT(binary(32),0) WHERE TenantId=@tenant AND RunId=@run AND Sequence=5;
 IF NOT EXISTS(SELECT 1 FROM ops.AuditChainState(@tenant,@run) WHERE Valid=0 AND ReasonCode='CHECKPOINT_MISMATCH') THROW 51217,'Checkpoint tamper not detected.',1;
 ROLLBACK;
 BEGIN TRAN;
 DELETE ops.AuditCheckpoint WHERE TenantId=@tenant AND RunId=@run AND Sequence=10;
 DELETE ops.AuditEvent WHERE TenantId=@tenant AND RunId=@run AND Sequence=10;
 -- Prefix is internally valid; external anchor is necessary to detect truncation.
 IF NOT EXISTS(SELECT 1 FROM ops.AuditChainState(@tenant,@run) WHERE Valid=1 AND EventCount=9 AND HeadHash<>@hash) THROW 51217,'Prefix semantics mismatch.',1;
 ROLLBACK;
END TRY BEGIN CATCH IF XACT_STATE()<>0 ROLLBACK; THROW; END CATCH;
PRINT 'PASS Phase05F.4 tamper, checkpoint mismatch and truncation semantics';
EXEC ops.TransitionLease @tenant,1,'Release',@run,1,NULL,@reason OUTPUT;
IF ISNULL(@reason,'')<>'LEASE_RELEASED' THROW 51218,'Release failed.',1;
EXEC ops.VerifyAuditChain @tenant,@run,10,@hash,@valid OUTPUT,@reason OUTPUT;
IF ISNULL(@valid,0)<>1 OR (SELECT COUNT(*) FROM ops.AuditCheckpoint WHERE TenantId=@tenant AND RunId=@run)<>2 THROW 51218,'Final verification failed.',1;
EXEC ops.GetAuditChain @tenant,@run;
SELECT CONCAT('AUDIT_HASH|',Sequence,'|',CONVERT(char(64),EventHash,2)) FROM ops.AuditEvent WHERE TenantId=@tenant AND RunId=@run ORDER BY Sequence;
PRINT 'PASS Phase05F.4 SQL audit persistence';
