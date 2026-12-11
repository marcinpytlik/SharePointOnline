IF DB_NAME() <> N'SQLManiakSPOHistoryLab' THROW 51200,'Dedicated lab required.',1;
GO
-- All v1 fields are ASCII; varchar bytes equal UTF-8 bytes for this alphabet.
CREATE OR ALTER FUNCTION ops.AuditHash(
 @EventId uniqueidentifier,@RunId uniqueidentifier,@Sequence int,@CapturedUtc datetime2(0),
 @EventType varchar(20),@Outcome varchar(20),@ReasonCode varchar(80),@PreviousHash binary(32)
) RETURNS binary(32)
AS
BEGIN
 DECLARE @lf char(1)=CHAR(10);
 RETURN HASHBYTES('SHA2_256',CONCAT('1',@lf,'Synthetic',@lf,LOWER(CONVERT(char(36),@EventId)),@lf,
 LOWER(CONVERT(char(36),@RunId)),@lf,CONVERT(varchar(10),@Sequence),@lf,
 CONVERT(char(19),@CapturedUtc,126),'Z',@lf,@EventType,@lf,@Outcome,@lf,@ReasonCode,@lf,CONVERT(char(64),@PreviousHash,2)));
END;
GO
CREATE OR ALTER FUNCTION ops.AuditEventAllowed(
 @EventType varchar(20),@Outcome varchar(20),@ReasonCode varchar(80)
) RETURNS bit
AS
BEGIN
 IF @EventType IS NULL OR @Outcome IS NULL OR @ReasonCode IS NULL OR DATALENGTH(@EventType)<>LEN(@EventType) OR DATALENGTH(@Outcome)<>LEN(@Outcome) OR DATALENGTH(@ReasonCode)<>LEN(@ReasonCode) RETURN 0;
 IF EXISTS(SELECT 1 FROM (VALUES
 ('Requested','Recorded','REQUEST_RECEIVED'),('Identity','Accepted','IDENTITY_MATCH'),('Identity','Denied','IDENTITY_DENIED'),
 ('Secret','Ready','SECRET_READY'),('Secret','Warn','SECRET_EXPIRING'),('Secret','Unknown','SECRET_UNKNOWN'),
 ('Secret','Denied','SECRET_DENIED'),('Secret','NotRequired','SECRET_NOT_REQUIRED'),('Admitted','Recorded','SYNTHETIC_ADMISSION'),
 ('Collecting','Recorded','COLLECTION_STARTED'),('Analyzing','Recorded','ANALYSIS_STARTED'),('Reporting','Recorded','REPORT_STARTED'),
 ('Persisting','Recorded','PERSISTENCE_STARTED'),('Evaluating','Recorded','EVALUATION_STARTED'),('Completed','Recorded','RUN_COMPLETED'),
 ('Blocked','Recorded','ADMISSION_BLOCKED'),('Failed','Recorded','OPERATION_FAILED'),('Cancelled','Recorded','RUN_CANCELLED'),
 ('Partial','Recorded','EVIDENCE_PARTIAL')) v(EventType,Outcome,ReasonCode)
 WHERE v.EventType COLLATE Latin1_General_100_BIN2=@EventType AND v.Outcome COLLATE Latin1_General_100_BIN2=@Outcome AND v.ReasonCode COLLATE Latin1_General_100_BIN2=@ReasonCode) RETURN 1;
 RETURN 0;
END;
GO
CREATE OR ALTER FUNCTION ops.AuditTransitionAllowed(@PreviousType varchar(20),@PreviousOutcome varchar(20),@EventType varchar(20))
RETURNS bit
AS
BEGIN
 IF @EventType IS NULL RETURN 0;
 IF @PreviousType IS NULL RETURN CASE WHEN @EventType COLLATE Latin1_General_100_BIN2='Requested' THEN 1 ELSE 0 END;
 IF @PreviousType COLLATE Latin1_General_100_BIN2 IN ('Completed','Blocked','Failed','Cancelled','Partial') RETURN 0;
 IF @EventType COLLATE Latin1_General_100_BIN2='Cancelled' RETURN 1;
 IF (@PreviousType COLLATE Latin1_General_100_BIN2='Identity' AND @PreviousOutcome COLLATE Latin1_General_100_BIN2='Denied') OR
 (@PreviousType COLLATE Latin1_General_100_BIN2='Secret' AND @PreviousOutcome COLLATE Latin1_General_100_BIN2 IN ('Denied','Unknown'))
 RETURN CASE WHEN @EventType COLLATE Latin1_General_100_BIN2='Blocked' THEN 1 ELSE 0 END;
 IF @EventType COLLATE Latin1_General_100_BIN2='Failed' RETURN 1;
 IF @EventType COLLATE Latin1_General_100_BIN2='Partial' RETURN CASE WHEN @PreviousType COLLATE Latin1_General_100_BIN2 IN ('Collecting','Analyzing','Reporting','Persisting','Evaluating') THEN 1 ELSE 0 END;
 RETURN CASE WHEN @EventType COLLATE Latin1_General_100_BIN2=CASE @PreviousType COLLATE Latin1_General_100_BIN2
 WHEN 'Requested' THEN 'Identity' WHEN 'Identity' THEN 'Secret' WHEN 'Secret' THEN 'Admitted' WHEN 'Admitted' THEN 'Collecting'
 WHEN 'Collecting' THEN 'Analyzing' WHEN 'Analyzing' THEN 'Reporting' WHEN 'Reporting' THEN 'Persisting' WHEN 'Persisting' THEN 'Evaluating' WHEN 'Evaluating' THEN 'Completed' END THEN 1 ELSE 0 END;
END;
GO
-- Internal verification helper; callers serialize using the run row.
CREATE OR ALTER FUNCTION ops.AuditChainState(@TenantId uniqueidentifier,@RunId uniqueidentifier)
RETURNS @result TABLE(Valid bit NOT NULL,ReasonCode varchar(40) NOT NULL,EventCount int NOT NULL,HeadHash binary(32) NOT NULL,Terminal bit NOT NULL)
AS
BEGIN
 DECLARE @count int,@head binary(32)=CONVERT(binary(32),0),@last varchar(20),@reason varchar(40)='CHAIN_VALID';
 SELECT @count=COUNT(*) FROM ops.AuditEvent WHERE TenantId=@TenantId AND RunId=@RunId;
 SELECT TOP(1) @head=EventHash,@last=EventType FROM ops.AuditEvent WHERE TenantId=@TenantId AND RunId=@RunId ORDER BY Sequence DESC;
 IF NOT EXISTS(SELECT 1 FROM ops.Run WHERE TenantId=@TenantId AND RunId=@RunId) SET @reason='UNKNOWN_RUN';
 ELSE IF EXISTS(
 SELECT 1 FROM (
 SELECT *,ROW_NUMBER() OVER(ORDER BY Sequence) AS rn,LAG(EventHash) OVER(ORDER BY Sequence) AS priorHash,
 LAG(EventType) OVER(ORDER BY Sequence) AS priorType,LAG(Outcome) OVER(ORDER BY Sequence) AS priorOutcome,
 LAG(CapturedUtc) OVER(ORDER BY Sequence) AS priorUtc
 FROM ops.AuditEvent WHERE TenantId=@TenantId AND RunId=@RunId) e
 WHERE e.Sequence<>e.rn OR e.EventId='00000000-0000-0000-0000-000000000000'
 OR e.CapturedUtc<e.priorUtc OR e.PreviousHash<>COALESCE(e.priorHash,CONVERT(binary(32),0))
 OR e.EventHash<>ops.AuditHash(e.EventId,e.RunId,e.Sequence,e.CapturedUtc,e.EventType,e.Outcome,e.ReasonCode,e.PreviousHash)
 OR ops.AuditEventAllowed(e.EventType,e.Outcome,e.ReasonCode)=0 OR ops.AuditTransitionAllowed(e.priorType,e.priorOutcome,e.EventType)=0
 ) SET @reason='CHAIN_INVALID';
 ELSE IF EXISTS(SELECT 1 FROM ops.AuditCheckpoint c LEFT JOIN ops.AuditEvent e ON e.TenantId=c.TenantId AND e.RunId=c.RunId AND e.Sequence=c.Sequence
 WHERE c.TenantId=@TenantId AND c.RunId=@RunId AND (e.Sequence IS NULL OR e.EventHash<>c.HeadHash)) SET @reason='CHECKPOINT_MISMATCH';
 INSERT @result VALUES(CASE WHEN @reason='CHAIN_VALID' THEN 1 ELSE 0 END,@reason,@count,@head,CASE WHEN @last IN ('Completed','Blocked','Failed','Cancelled','Partial') AND @reason='CHAIN_VALID' THEN 1 ELSE 0 END);
 RETURN;
END;
GO
CREATE OR ALTER PROCEDURE ops.AppendAuditEvent
 @TenantId uniqueidentifier,@RunId uniqueidentifier,@Fence bigint,@Sequence int,@EventId uniqueidentifier,
 @CapturedUtc datetime2(0),@EventType varchar(max),@Outcome varchar(max),@EventReason varchar(max),
 @PreviousHash varbinary(max),@EventHash varbinary(max),@ReasonCode varchar(40)=NULL OUTPUT
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 IF @@TRANCOUNT<>0 THROW 51003,'Standalone transaction required.',1;
 IF @TenantId IS NULL OR @RunId IS NULL OR @Fence IS NULL OR @Sequence IS NULL OR @Sequence NOT BETWEEN 1 AND 10000 OR @EventId IS NULL OR @EventId='00000000-0000-0000-0000-000000000000' OR @CapturedUtc IS NULL
 OR @EventType IS NULL OR DATALENGTH(@EventType)>20 OR @Outcome IS NULL OR DATALENGTH(@Outcome)>20 OR @EventReason IS NULL OR DATALENGTH(@EventReason)>80
 OR @PreviousHash IS NULL OR DATALENGTH(@PreviousHash)<>32 OR @EventHash IS NULL OR DATALENGTH(@EventHash)<>32
 OR ops.AuditEventAllowed(@EventType,@Outcome,@EventReason)=0 THROW 51201,'Invalid audit event.',1;
 IF @EventHash<>ops.AuditHash(@EventId,@RunId,@Sequence,@CapturedUtc,@EventType,@Outcome,@EventReason,@PreviousHash) THROW 51202,'Event hash mismatch.',1;
 BEGIN TRY
 BEGIN TRAN;
 DECLARE @owner uniqueidentifier,@leaseFence bigint,@state varchar(20),@expires datetime2(7),@deadline datetime2(7),@runFence bigint,@now datetime2(7);
 SELECT @owner=RunId,@leaseFence=Fence,@state=State,@expires=ExpiresUtc,@deadline=DeadlineUtc FROM ops.Lease WITH(UPDLOCK,HOLDLOCK) WHERE TenantId=@TenantId;
 SELECT @runFence=Fence FROM ops.Run WITH(UPDLOCK,HOLDLOCK) WHERE TenantId=@TenantId AND RunId=@RunId;
 SET @now=SYSUTCDATETIME();
 IF @owner IS NULL OR @owner<>@RunId OR @leaseFence<>@Fence OR @runFence IS NULL OR @runFence<>@Fence OR @state<>'Active' OR @now>=@expires OR @now>=@deadline THROW 51203,'Active fence required.',1;
 DECLARE @valid bit,@count int,@head binary(32),@terminal bit,@priorType varchar(20),@priorOutcome varchar(20),@priorUtc datetime2(0);
 SELECT @valid=Valid,@count=EventCount,@head=HeadHash,@terminal=Terminal FROM ops.AuditChainState(@TenantId,@RunId);
 IF @valid<>1 THROW 51204,'Existing audit chain invalid.',1;
 IF EXISTS(SELECT 1 FROM ops.AuditEvent WHERE TenantId=@TenantId AND RunId=@RunId AND Sequence=@Sequence AND EventId=@EventId AND EventHash=@EventHash)
 BEGIN SET @ReasonCode='ALREADY_STORED'; COMMIT; SELECT @ReasonCode AS ReasonCode; RETURN; END;
 IF @terminal=1 OR @Sequence<>@count+1 OR @PreviousHash<>@head OR EXISTS(SELECT 1 FROM ops.AuditEvent WHERE TenantId=@TenantId AND EventId=@EventId) THROW 51205,'Audit append conflict.',1;
 SELECT TOP(1) @priorType=EventType,@priorOutcome=Outcome,@priorUtc=CapturedUtc FROM ops.AuditEvent WHERE TenantId=@TenantId AND RunId=@RunId ORDER BY Sequence DESC;
 IF @CapturedUtc<@priorUtc OR ops.AuditTransitionAllowed(@priorType,@priorOutcome,@EventType)=0 THROW 51206,'Invalid audit transition or time.',1;
 INSERT ops.AuditEvent(TenantId,RunId,Sequence,EventId,CapturedUtc,EventType,Outcome,ReasonCode,PreviousHash,EventHash)
 VALUES(@TenantId,@RunId,@Sequence,@EventId,@CapturedUtc,@EventType,@Outcome,@EventReason,@PreviousHash,@EventHash);
 SET @ReasonCode='STORED'; COMMIT; SELECT @ReasonCode AS ReasonCode;
 END TRY BEGIN CATCH IF XACT_STATE()<>0 ROLLBACK; THROW; END CATCH
END;
GO
CREATE OR ALTER PROCEDURE ops.VerifyAuditChain
 @TenantId uniqueidentifier,@RunId uniqueidentifier,@ExpectedCount int=NULL,@ExpectedHeadHash varbinary(max)=NULL,
 @Valid bit=NULL OUTPUT,@ReasonCode varchar(40)=NULL OUTPUT
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 IF @@TRANCOUNT<>0 THROW 51003,'Standalone transaction required.',1;
 IF (@ExpectedCount IS NULL AND @ExpectedHeadHash IS NOT NULL) OR (@ExpectedCount IS NOT NULL AND @ExpectedHeadHash IS NULL)
 OR @ExpectedCount NOT BETWEEN 0 AND 10000 OR DATALENGTH(@ExpectedHeadHash)<>32 THROW 51207,'Invalid external checkpoint.',1;
 BEGIN TRY
 BEGIN TRAN;
 DECLARE @lock bigint,@count int,@head binary(32),@terminal bit;
 SELECT @lock=Fence FROM ops.Run WITH(UPDLOCK,HOLDLOCK) WHERE TenantId=@TenantId AND RunId=@RunId;
 SELECT @Valid=Valid,@ReasonCode=ReasonCode,@count=EventCount,@head=HeadHash,@terminal=Terminal FROM ops.AuditChainState(@TenantId,@RunId);
 IF @Valid=1 AND @ExpectedCount IS NOT NULL AND (@count<>@ExpectedCount OR @head<>@ExpectedHeadHash)
 BEGIN SET @Valid=0; SET @ReasonCode='CHECKPOINT_MISMATCH'; END;
 COMMIT;
 SELECT @Valid AS Valid,@ReasonCode AS ReasonCode,@count AS EventCount,CONVERT(char(64),@head,2) AS HeadHash,
 CASE WHEN @Valid=1 THEN @terminal ELSE CONVERT(bit,0) END AS Terminal,CONVERT(bit,0) AS ExecutionAuthorized;
 END TRY BEGIN CATCH IF XACT_STATE()<>0 ROLLBACK; THROW; END CATCH
END;
GO
CREATE OR ALTER PROCEDURE ops.CreateAuditCheckpoint
 @TenantId uniqueidentifier,@RunId uniqueidentifier,@ExpectedCount int,@ExpectedHeadHash varbinary(max),@ReasonCode varchar(40)=NULL OUTPUT
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 IF @@TRANCOUNT<>0 THROW 51003,'Standalone transaction required.',1;
 IF @ExpectedCount IS NULL OR @ExpectedCount NOT BETWEEN 1 AND 10000 OR @ExpectedHeadHash IS NULL OR DATALENGTH(@ExpectedHeadHash)<>32 THROW 51207,'Invalid checkpoint.',1;
 BEGIN TRY
 BEGIN TRAN;
 DECLARE @lock bigint,@valid bit,@count int,@head binary(32);
 SELECT @lock=Fence FROM ops.Run WITH(UPDLOCK,HOLDLOCK) WHERE TenantId=@TenantId AND RunId=@RunId;
 SELECT @valid=Valid,@count=EventCount,@head=HeadHash FROM ops.AuditChainState(@TenantId,@RunId);
 IF @valid<>1 OR @count<>@ExpectedCount OR @head<>@ExpectedHeadHash THROW 51208,'Checkpoint does not match valid head.',1;
 IF EXISTS(SELECT 1 FROM ops.AuditCheckpoint WHERE TenantId=@TenantId AND RunId=@RunId AND Sequence=@count)
 SET @ReasonCode='ALREADY_STORED';
 ELSE BEGIN INSERT ops.AuditCheckpoint(TenantId,RunId,Sequence,HeadHash) VALUES(@TenantId,@RunId,@count,@head); SET @ReasonCode='STORED'; END;
 COMMIT; SELECT @ReasonCode AS ReasonCode;
 END TRY BEGIN CATCH IF XACT_STATE()<>0 ROLLBACK; THROW; END CATCH
END;
GO
CREATE OR ALTER PROCEDURE ops.GetAuditChain @TenantId uniqueidentifier,@RunId uniqueidentifier
AS
BEGIN
 SET NOCOUNT ON;
 SELECT 1 AS SchemaVersion,'Synthetic' AS Source,LOWER(CONVERT(char(36),EventId)) AS EventId,LOWER(CONVERT(char(36),RunId)) AS RunId,
 Sequence,CONVERT(char(19),CapturedUtc,126)+'Z' AS CapturedUtc,EventType,Outcome,ReasonCode,
 CONVERT(char(64),PreviousHash,2) AS PreviousHash,CONVERT(char(64),EventHash,2) AS EventHash
 FROM ops.AuditEvent WHERE TenantId=@TenantId AND RunId=@RunId ORDER BY Sequence;
END;
GO
GRANT EXECUTE ON OBJECT::ops.AppendAuditEvent TO SMHistoryWriter;
GRANT EXECUTE ON OBJECT::ops.GetAuditChain TO SMHistoryReader;
GRANT EXECUTE ON OBJECT::ops.VerifyAuditChain TO SMHistoryReader;
-- Checkpoint creation deliberately not granted to writer or reader. Lab custodian (dbo) only.
GO
