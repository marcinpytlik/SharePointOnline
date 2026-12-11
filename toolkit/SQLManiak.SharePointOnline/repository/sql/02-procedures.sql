IF DB_NAME() <> N'SQLManiakSPOHistoryLab' THROW 51000, 'Dedicated lab database required.', 1;
GO
CREATE OR ALTER PROCEDURE ops.TransitionLease
 @TenantId uniqueidentifier,@ExpectedRevision bigint,@Action varchar(12),@RunId uniqueidentifier=NULL,
 @Fence bigint=NULL,@ScheduledUtc datetime2(0)=NULL,@ReasonCode varchar(40)=NULL OUTPUT
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 IF @@TRANCOUNT<>0 THROW 51003,'Standalone transaction required.',1;
 IF @Action IS NULL OR @Action COLLATE Latin1_General_100_BIN2 NOT IN ('Acquire','Renew','Release','Reconcile') OR @ExpectedRevision IS NULL THROW 51004,'Invalid action.',1;
 DECLARE @revision bigint,@currentFence bigint,@state varchar(20),@owner uniqueidentifier,@expiry datetime2(7),@deadline datetime2(7),@last datetime2(7),@claimed datetime2(0),
 @now datetime2(7),@anchor datetime2(0),@interval int,@grace int,@lease int,@timeout int,@policy int,@result varchar(40)='DENIED',@candidate datetime2(7);
 BEGIN TRY
 BEGIN TRAN;
 SELECT @revision=Revision,@currentFence=Fence,@state=State,@owner=RunId,@expiry=ExpiresUtc,@deadline=DeadlineUtc,@last=LastActionUtc,@claimed=LastClaimedSlotUtc
 FROM ops.Lease WITH(UPDLOCK,HOLDLOCK) WHERE TenantId=@TenantId;
 IF @revision IS NULL THROW 51005,'Unknown tenant lease.',1;
 SELECT @anchor=AnchorUtc,@interval=IntervalMinutes,@grace=GraceMinutes,@lease=LeaseSeconds,@timeout=TimeoutSeconds,@policy=PolicyRevision
 FROM ops.Schedule WITH(HOLDLOCK) WHERE TenantId=@TenantId;
 SET @now=SYSUTCDATETIME();
 IF @revision<>@ExpectedRevision SET @result='REVISION_CONFLICT';
 ELSE IF @now<@last SET @result='CLOCK_REGRESSION';
 ELSE IF @state='Active' AND (@now>=@expiry OR @now>=@deadline)
 BEGIN
  UPDATE ops.Lease SET State='RecoveryRequired',Revision=Revision+1,LastActionUtc=@now WHERE TenantId=@TenantId;
  UPDATE ops.Run SET State='RecoveryRequired' WHERE TenantId=@TenantId AND RunId=@owner;
  SET @result=CASE WHEN @now>=@deadline THEN 'RUN_TIMEOUT' ELSE 'LEASE_EXPIRED' END;
 END
 ELSE IF @Action='Acquire'
 BEGIN
  IF @state<>'Idle' SET @result='LEASE_BUSY_OR_RECOVERY';
  ELSE IF @RunId IS NULL OR @RunId='00000000-0000-0000-0000-000000000000' OR @ScheduledUtc IS NULL OR @Fence IS NOT NULL SET @result='INVALID_REQUEST';
  ELSE IF @ScheduledUtc<@anchor OR DATEDIFF_BIG(second,@anchor,@ScheduledUtc)%(@interval*60)<>0 SET @result='INVALID_SLOT';
  ELSE IF @ScheduledUtc<=@claimed SET @result='SLOT_ALREADY_CLAIMED';
  ELSE IF @now<@ScheduledUtc SET @result='SLOT_NOTDUE';
  ELSE IF @now>DATEADD(minute,@grace,@ScheduledUtc) SET @result='SLOT_MISSED';
  ELSE IF EXISTS(SELECT 1 FROM ops.Run WHERE TenantId=@TenantId AND RunId=@RunId) SET @result='RUN_ALREADY_EXISTS';
  ELSE
  BEGIN
   INSERT ops.Run(TenantId,RunId,PolicyRevision,ScheduledUtc,StartedUtc,Fence,State) VALUES(@TenantId,@RunId,@policy,@ScheduledUtc,@now,@currentFence+1,'Active');
   UPDATE ops.Lease SET Revision=Revision+1,Fence=Fence+1,State='Active',RunId=@RunId,ExpiresUtc=DATEADD(second,@lease,@now),DeadlineUtc=DATEADD(second,@timeout,@now),LastActionUtc=@now,LastClaimedSlotUtc=@ScheduledUtc WHERE TenantId=@TenantId;
   SET @result='LEASE_ACQUIRED';
  END
 END
 ELSE IF @state='Idle' SET @result='NO_ACTIVE_LEASE';
 ELSE IF @state='RecoveryRequired' SET @result='EXTERNAL_RECOVERY_REQUIRED';
 ELSE IF @Action='Reconcile' SET @result='LEASE_STILL_ACTIVE';
 ELSE IF @RunId IS NULL OR @Fence IS NULL OR @RunId<>@owner OR @Fence<>@currentFence OR @ScheduledUtc IS NOT NULL SET @result='OWNER_OR_FENCE_MISMATCH';
 ELSE IF @Action='Renew'
 BEGIN
  SET @candidate=DATEADD(second,@lease,@now);
  IF @candidate>@deadline SET @candidate=@deadline;
  IF @candidate<=@expiry SET @result='NO_LEASE_EXTENSION';
  ELSE BEGIN
   UPDATE ops.Lease SET ExpiresUtc=@candidate,Revision=Revision+1,LastActionUtc=@now WHERE TenantId=@TenantId;
   SET @result='LEASE_RENEWED';
  END
 END
 ELSE IF @Action='Release'
 BEGIN
  UPDATE ops.Run SET State='Released',EndedUtc=@now WHERE TenantId=@TenantId AND RunId=@owner;
  UPDATE ops.Lease SET State='Idle',Revision=Revision+1,RunId=NULL,ExpiresUtc=NULL,DeadlineUtc=NULL,LastActionUtc=@now WHERE TenantId=@TenantId;
  SET @result='LEASE_RELEASED';
 END;
 -- Materialize result before releasing lock.
 DECLARE @response table(ReasonCode varchar(40),Revision bigint,Fence bigint,State varchar(20),RunId uniqueidentifier);
 INSERT @response SELECT @result,Revision,Fence,State,RunId FROM ops.Lease WHERE TenantId=@TenantId;
 SET @ReasonCode=@result;
 COMMIT;
 SELECT ReasonCode,Revision,Fence,State,RunId,CAST(0 AS bit) AS ExecutionAuthorized FROM @response;
 END TRY
 BEGIN CATCH IF XACT_STATE()<>0 ROLLBACK; THROW; END CATCH
END;
GO
CREATE OR ALTER PROCEDURE dhc.StoreReport
 @TenantId uniqueidentifier,@RunId uniqueidentifier,@Fence bigint,@Report nvarchar(max),@ReasonCode varchar(40)=NULL OUTPUT
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 IF @@TRANCOUNT<>0 THROW 51003,'Standalone transaction required.',1;
 IF @TenantId IS NULL OR @RunId IS NULL OR @Fence IS NULL OR @Report IS NULL OR DATALENGTH(@Report)>2097152 OR ISJSON(@Report,OBJECT)<>1 THROW 51010,'Invalid report.',1;
 -- Reject unknown or duplicate keys at every supported object level.
 IF (SELECT COUNT(*) FROM OPENJSON(@Report))<>13 OR EXISTS(SELECT 1 FROM OPENJSON(@Report) WHERE [key] COLLATE Latin1_General_100_BIN2 NOT IN ('SchemaVersion','RunId','Source','Scope','TenantWide','RuntimeEnabled','AsOfUtc','Execution','Completeness','OverallStatus','StatusCounts','Sections','Checks')) OR EXISTS(SELECT 1 FROM OPENJSON(@Report) GROUP BY [key] COLLATE Latin1_General_100_BIN2 HAVING COUNT(*)>1) THROW 51010,'Invalid report envelope.',1;
 IF JSON_VALUE(@Report,'$.SchemaVersion')<>'1' OR JSON_VALUE(@Report,'$.Source') COLLATE Latin1_General_100_BIN2<>'Synthetic' OR JSON_VALUE(@Report,'$.Scope') COLLATE Latin1_General_100_BIN2<>'ApprovedSites' OR JSON_VALUE(@Report,'$.TenantWide')<>'false' OR JSON_VALUE(@Report,'$.RuntimeEnabled')<>'false' OR LEN(JSON_VALUE(@Report,'$.RunId'))<>36 OR TRY_CONVERT(uniqueidentifier,JSON_VALUE(@Report,'$.RunId')) IS NULL OR TRY_CONVERT(uniqueidentifier,JSON_VALUE(@Report,'$.RunId'))<>@RunId THROW 51010,'Invalid report envelope.',1;
 IF EXISTS(SELECT 1 FROM OPENJSON(@Report) WHERE [key] IN ('SchemaVersion','RunId','Source','Scope','TenantWide','RuntimeEnabled','AsOfUtc','Execution','Completeness','OverallStatus','StatusCounts','Sections','Checks') AND [type]<>CASE WHEN [key]='SchemaVersion' THEN 2 WHEN [key] IN ('TenantWide','RuntimeEnabled') THEN 3 WHEN [key]='StatusCounts' THEN 5 WHEN [key] IN ('Sections','Checks') THEN 4 ELSE 1 END) THROW 51010,'Invalid report types.',1;
 IF JSON_VALUE(@Report,'$.Execution') COLLATE Latin1_General_100_BIN2 NOT IN ('Complete','Partial') OR JSON_VALUE(@Report,'$.Completeness') COLLATE Latin1_General_100_BIN2 NOT IN ('Complete','Partial') OR JSON_VALUE(@Report,'$.OverallStatus') COLLATE Latin1_General_100_BIN2 NOT IN ('PASS','WARN','FAIL','UNKNOWN') THROW 51010,'Invalid report metadata.',1;
 DECLARE @asof datetimeoffset(7)=TRY_CONVERT(datetimeoffset(7),JSON_VALUE(@Report,'$.AsOfUtc')),@execution varchar(10)=JSON_VALUE(@Report,'$.Execution'),@coverage varchar(10)=JSON_VALUE(@Report,'$.Completeness'),@overall varchar(10)=JSON_VALUE(@Report,'$.OverallStatus');
 IF @asof IS NULL OR DATEPART(tzoffset,@asof)<>0 OR @execution NOT IN ('Complete','Partial') OR @coverage NOT IN ('Complete','Partial') OR @overall NOT IN ('PASS','WARN','FAIL','UNKNOWN') THROW 51010,'Invalid report metadata.',1;
 DECLARE @sections table(Section nvarchar(4000) COLLATE Latin1_General_100_BIN2,Execution nvarchar(4000) COLLATE Latin1_General_100_BIN2,Completeness nvarchar(4000) COLLATE Latin1_General_100_BIN2,CheckCount int,Counts nvarchar(max));
 DECLARE @checks table(Section nvarchar(4000) COLLATE Latin1_General_100_BIN2,CheckId nvarchar(4000) COLLATE Latin1_General_100_CI_AS,Status nvarchar(4000) COLLATE Latin1_General_100_BIN2,ReasonCode nvarchar(4000) COLLATE Latin1_General_100_BIN2,RunId nvarchar(4000));
 IF EXISTS(SELECT 1 FROM OPENJSON(@Report,'$.Sections') a WHERE a.type<>5 OR (SELECT COUNT(*) FROM OPENJSON(a.value))<>5 OR EXISTS(SELECT 1 FROM OPENJSON(a.value) WHERE [key] COLLATE Latin1_General_100_BIN2 NOT IN ('Name','Execution','Completeness','CheckCount','StatusCounts') OR type<>CASE WHEN [key]='CheckCount' THEN 2 WHEN [key]='StatusCounts' THEN 5 ELSE 1 END) OR EXISTS(SELECT 1 FROM OPENJSON(a.value) GROUP BY [key] COLLATE Latin1_General_100_BIN2 HAVING COUNT(*)>1)) THROW 51011,'Invalid sections.',1;
 IF EXISTS(SELECT 1 FROM OPENJSON(@Report,'$.Checks') a WHERE a.type<>5 OR (SELECT COUNT(*) FROM OPENJSON(a.value))<>5 OR EXISTS(SELECT 1 FROM OPENJSON(a.value) WHERE [key] COLLATE Latin1_General_100_BIN2 NOT IN ('RunId','Section','CheckId','Status','ReasonCode') OR type<>1) OR EXISTS(SELECT 1 FROM OPENJSON(a.value) GROUP BY [key] COLLATE Latin1_General_100_BIN2 HAVING COUNT(*)>1)) THROW 51012,'Invalid checks.',1;
 INSERT @sections SELECT Name,Execution,Completeness,CheckCount,StatusCounts FROM OPENJSON(@Report,'$.Sections') WITH(Name nvarchar(4000),Execution nvarchar(4000),Completeness nvarchar(4000),CheckCount int,StatusCounts nvarchar(max) AS JSON);
 INSERT @checks SELECT Section,CheckId,Status,ReasonCode,RunId FROM OPENJSON(@Report,'$.Checks') WITH(Section nvarchar(4000),CheckId nvarchar(4000),Status nvarchar(4000),ReasonCode nvarchar(4000),RunId nvarchar(4000));
 IF (SELECT COUNT(*) FROM @sections)<>7 OR (SELECT COUNT(DISTINCT Section) FROM @sections)<>7 OR EXISTS(SELECT 1 FROM @sections WHERE Section IS NULL OR Section NOT IN ('Inventory','Security','Storage','Metadata','Search','Audit','Drift') OR Execution IS NULL OR Execution NOT IN ('Completed','Error','NotRun') OR Completeness IS NULL OR Completeness NOT IN ('Complete','Partial') OR CheckCount IS NULL OR CheckCount<1) THROW 51011,'Invalid sections.',1;
 IF (SELECT COUNT(*) FROM @checks)>10000 OR EXISTS(SELECT 1 FROM @checks c WHERE c.Section IS NULL OR NOT EXISTS(SELECT 1 FROM @sections s WHERE s.Section=c.Section) OR c.RunId IS NULL OR LEN(c.RunId)<>36 OR TRY_CONVERT(uniqueidentifier,c.RunId) IS NULL OR TRY_CONVERT(uniqueidentifier,c.RunId)<>@RunId OR c.CheckId IS NULL OR LEN(c.CheckId) NOT BETWEEN 1 AND 80 OR DATALENGTH(c.CheckId)<>2*LEN(c.CheckId) OR c.CheckId COLLATE Latin1_General_100_BIN2 NOT LIKE '[A-Za-z]%' OR c.CheckId COLLATE Latin1_General_100_BIN2 LIKE '%[^A-Za-z0-9._-]%' OR c.ReasonCode IS NULL OR LEN(c.ReasonCode) NOT BETWEEN 1 AND 80 OR DATALENGTH(c.ReasonCode)<>2*LEN(c.ReasonCode) OR c.ReasonCode NOT LIKE '[A-Z]%' OR c.ReasonCode LIKE '%[^A-Z0-9_]%' OR c.Status IS NULL OR c.Status NOT IN ('PASS','WARN','FAIL','UNKNOWN','BLOCKED','NOT RUN')) OR EXISTS(SELECT 1 FROM @checks GROUP BY CheckId HAVING COUNT(*)>1) THROW 51012,'Invalid checks.',1;
 IF EXISTS(SELECT 1 FROM @sections s CROSS APPLY(SELECT COUNT(*) n,COALESCE(SUM(CASE WHEN Status='NOT RUN' THEN 1 ELSE 0 END),0) nr,COALESCE(SUM(CASE WHEN Status='UNKNOWN' THEN 1 ELSE 0 END),0) un,COALESCE(SUM(CASE WHEN Status='BLOCKED' THEN 1 ELSE 0 END),0) bl FROM @checks c WHERE c.Section=s.Section) a WHERE a.n<>s.CheckCount OR (s.Execution='NotRun' AND (a.n<>1 OR a.nr<>1)) OR (s.Execution='Error' AND (a.n<>1 OR a.un<>1)) OR (s.Execution='Completed' AND a.nr>0) OR (s.Completeness='Complete' AND (s.Execution<>'Completed' OR a.nr+a.un+a.bl>0))) THROW 51013,'Contradictory section.',1;
 DECLARE @states table(Status varchar(10) COLLATE Latin1_General_100_BIN2 PRIMARY KEY);
 INSERT @states VALUES('PASS'),('WARN'),('FAIL'),('UNKNOWN'),('BLOCKED'),('NOT RUN');
 IF (SELECT COUNT(*) FROM OPENJSON(@Report,'$.StatusCounts'))<>6 OR EXISTS(SELECT 1 FROM @states t WHERE NOT EXISTS(SELECT 1 FROM OPENJSON(@Report,'$.StatusCounts') j WHERE j.[key] COLLATE Latin1_General_100_BIN2=t.Status AND j.type=2 AND TRY_CONVERT(int,j.value)=(SELECT COUNT(*) FROM @checks c WHERE c.Status=t.Status))) THROW 51013,'Invalid summary counts.',1;
 IF EXISTS(SELECT 1 FROM @sections s WHERE (SELECT COUNT(*) FROM OPENJSON(s.Counts))<>6 OR EXISTS(SELECT 1 FROM @states t WHERE NOT EXISTS(SELECT 1 FROM OPENJSON(s.Counts) j WHERE j.[key] COLLATE Latin1_General_100_BIN2=t.Status AND j.type=2 AND TRY_CONVERT(int,j.value)=(SELECT COUNT(*) FROM @checks c WHERE c.Section=s.Section AND c.Status=t.Status)))) THROW 51013,'Invalid section counts.',1;
 IF @execution<>CASE WHEN EXISTS(SELECT 1 FROM @sections WHERE Execution<>'Completed') THEN 'Partial' ELSE 'Complete' END OR @coverage<>CASE WHEN EXISTS(SELECT 1 FROM @sections WHERE Completeness<>'Complete') THEN 'Partial' ELSE 'Complete' END OR @overall<>CASE WHEN EXISTS(SELECT 1 FROM @checks WHERE Status='FAIL') THEN 'FAIL' WHEN EXISTS(SELECT 1 FROM @checks WHERE Status='WARN') THEN 'WARN' WHEN @coverage='Partial' THEN 'UNKNOWN' ELSE 'PASS' END THROW 51013,'Contradictory summary.',1;
 DECLARE @hash binary(32)=HASHBYTES('SHA2_256',@Report),@old binary(32),@owner uniqueidentifier,@currentFence bigint,@state varchar(20),@expiry datetime2(7),@deadline datetime2(7),@now datetime2(7);
 BEGIN TRY
 BEGIN TRAN;
 SELECT @owner=RunId,@currentFence=Fence,@state=State,@expiry=ExpiresUtc,@deadline=DeadlineUtc FROM ops.Lease WITH(UPDLOCK,HOLDLOCK) WHERE TenantId=@TenantId;
 IF NOT EXISTS(SELECT 1 FROM ops.Run WHERE TenantId=@TenantId AND RunId=@RunId AND Fence=@Fence) THROW 51014,'Run binding denied.',1;
 SELECT @old=PayloadHash FROM dhc.RunSummary WHERE TenantId=@TenantId AND RunId=@RunId;
 IF @old IS NOT NULL
 BEGIN
  IF @old<>@hash THROW 51015,'Conflicting replay.',1;
  SET @ReasonCode='ALREADY_STORED'; COMMIT; SELECT 'ALREADY_STORED' AS ReasonCode; RETURN;
 END;
 SET @now=SYSUTCDATETIME();
 IF @owner IS NULL OR @owner<>@RunId OR @Fence IS NULL OR @currentFence<>@Fence OR @state<>'Active' OR @now>=@expiry OR @now>=@deadline THROW 51014,'Active fence required.',1;
 INSERT dhc.RunSummary(TenantId,RunId,AsOfUtc,Source,Execution,Completeness,OverallStatus,PayloadHash) VALUES(@TenantId,@RunId,CONVERT(datetime2(7),@asof),'Synthetic',@execution,@coverage,@overall,@hash);
 INSERT dhc.SectionResult SELECT @TenantId,@RunId,Section,Execution,Completeness FROM @sections;
 INSERT dhc.CheckResult SELECT @TenantId,@RunId,Section,CheckId,Status,ReasonCode FROM @checks;
 SET @ReasonCode='STORED'; COMMIT; SELECT 'STORED' AS ReasonCode;
 END TRY
 BEGIN CATCH IF XACT_STATE()<>0 ROLLBACK; THROW; END CATCH
END;
GO
