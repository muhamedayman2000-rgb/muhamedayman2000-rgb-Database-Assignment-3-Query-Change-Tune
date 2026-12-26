-- 1.1 + 1.2: Build the session-only working list (#temp = visible to this session only)
-- Rule used: "2 months" = 60 days, "1 month" = 30 days (state this in NOTES.md)

DROP TABLE IF EXISTS #OverdueInvoices;

SELECT
    InvoiceNumber,
    StudentId,
    CurrencyCode,
    TotalAmount                              AS InvoiceAmount,
    PaidAmount,
    TotalAmount - PaidAmount                 AS RemainingAmount,
    DATEDIFF(DAY, DueAtUtc, SYSUTCDATETIME()) AS DaysLate,
    CASE
        WHEN DATEDIFF(DAY, DueAtUtc, SYSUTCDATETIME()) > 60
          OR TotalAmount - PaidAmount > 10000 THEN 'Urgent'
        WHEN DATEDIFF(DAY, DueAtUtc, SYSUTCDATETIME()) > 30 THEN 'Medium'
        ELSE 'Low'
    END                                      AS Priority
INTO #OverdueInvoices
FROM finance.Invoices
WHERE DueAtUtc < SYSUTCDATETIME()      -- past due (NULL due dates are excluded automatically)
  AND PaidAmount < TotalAmount;        -- not fully paid
GO

-- 1.3: Urgent first, then Medium, then Low; biggest remaining amount first inside each group
SELECT *
FROM #OverdueInvoices
ORDER BY
    CASE Priority
        WHEN 'Urgent' THEN 1
        WHEN 'Medium' THEN 2
        ELSE 3
    END,
    RemainingAmount DESC;

--================================================= Task 2 — A New Department ==========================================

   -- 2.1
   Insert  
   into academic.Departments (Code , Name , CreatedAtUtc )
   values('DSAI','Data Science & Artificial Intelligence' , SYSUTCDATETIME()) ;

   --2.2
DECLARE @DeptId INT = SCOPE_IDENTITY();
   Insert  
   into academic.Courses(DepartmentId ,Title, Code , CreditHours , PassingScore , CreatedAtUtc )
   values (@DeptId ,' Introduction to Data Analysis' , ' DSAI-101' , 3 , 60 , SYSDATETIME() ) ;
    
  --2.3
  insert 
  into delivery.AcademicTerms (AcademicYear , Name ,TermCode , StartDate , EndDate , RegistrationStartDate , RegistrationEndDate)
  values(2027 , 'SUMMER' ,'Summer 2027' , '2027-6-15' , '2027-8-31' , '2027-5-1' , '2027-6-10')

  --2.4
  insert
  into communication.Announcements (Title , Body ,PublishedAtUtc ,ExpiresAtUtc , CreatedByUserId ,CreatedAtUtc )
  values('Summer 2027 registration opens on 1 May' ,
         'Summer 2027 registration opens on 1 May please review it ' ,
           SYSDATETIME(), 
           '2027-5-1' ,
           1,
           SYSDATETIME());

  --2.5
  insert
  into [identity].Roles(Code , Name , Description)
  values ('TEACHING_ASSISTANTS' , 'Teaching Assistants' , 'Manage tasks and help instructor');


  --================================================= Task 3 — Invoice Numbers ==========================================

   --3.1
     CREATE SEQUENCE InvoiceNumberSequence
     start with 1
     INCREMENT by 1 ;


     --3.2
     insert into finance.Invoices (InvoiceNumber , StudentId , TermId ,TotalAmount ,  PaidAmount , CurrencyCode , IssuedAtUtc , DueAtUtc , CreatedAtUtc)
     values
     ( 
        concat( 'LAB-INV-' , YEAR(GETDATE()) , '-' , FORMAT(next value for InvoiceNumberSequence , '000000'))  ,
        1001,
        5,
        4500,
        0,
        'EGP',
        '2026-12-1',
        '2027-1-1',
        SYSUTCDATETIME()

     )
     select *
     from finance.Invoices
     where StudentId = 1001


     --3.3

     BEGIN TRANSACTION;

DECLARE @InvoiceNumber NVARCHAR(50);

SET @InvoiceNumber = CONCAT(
    'LAB-INV-',
    YEAR(GETDATE()),
    '-',
    FORMAT(NEXT VALUE FOR dbo.InvoiceNumberSequence, '000000')
);

SELECT @InvoiceNumber AS GeneratedInvoiceNumber;

ROLLBACK TRANSACTION;

SELECT NEXT VALUE FOR dbo.InvoiceNumberSequence;

  --================================================= Task 4 — Next Summer's Timetable ==========================

  declare @SummerId int ;

 DECLARE @SummerTermId INT;

  select @SummerTermId = Id
  from delivery.AcademicTerms
  where Name = 'SUMMER' 

  insert into delivery.Sections (CourseId , TermId , SectionCode , Location , CreatedAtUtc)
  select CourseId ,
         @SummerTermId ,
         SectionCode ,
         Location,
         SYSUTCDATETIME()
  from [delivery].Sections

     --================================================= Task 5 — Management Reports ==========================

  --5.1
  select Code , Title , CreditHours
  from academic.Courses
  order by CreditHours desc , Title

  --5.2
  select top(5) Id , StudentNumber
  from [identity].StudentProfiles
  order by NEWID()

  --5.3
  select Email
  from [identity].Users
  where Email LIKE N'[ ' + NCHAR(9) + NCHAR(10) + NCHAR(13) + NCHAR(160) + N']%'
   OR Email LIKE N'%[ ' + NCHAR(9) + NCHAR(10) + NCHAR(13) + NCHAR(160) + N']';

  --5.4
   select Email
  from [identity].Users
  where Email COLLATE Latin1_General_BIN2 
      <>LOWER(Email) COLLATE Latin1_General_BIN2
  

  --5.5
    select Email
  from [identity].Users
  where Email NOT LIKE '%_@%.%';
  
  --5.6
     select distinct  SUBSTRING(Email,CHARINDEX('@',Email) + 1,LEN(Email)) as Provider
  from [identity].Users
  where Email LIKE '%_@%.%'
  order by Provider

  --5.7
  select Id , FirstName , LastLoginAtUtc 
   from [identity].Users
   order by LastLoginAtUtc desc

   --5.8
  DECLARE @From datetime2 =
    CAST('2026-10-01' AS datetime2) AT TIME ZONE 'Egypt Standard Time' AT TIME ZONE 'UTC';
DECLARE @To datetime2 =
    CAST('2026-11-01' AS datetime2) AT TIME ZONE 'Egypt Standard Time' AT TIME ZONE 'UTC';

SELECT Id, InvoiceId, Amount, PaidAtUtc
FROM finance.Payments
WHERE PaidAtUtc >= @From AND PaidAtUtc < @To



   --5.9

SELECT
    Id,
    InvoiceId,
    Amount,
    PaidAtUtc AT TIME ZONE 'UTC'
               AT TIME ZONE 'Egypt Standard Time' AS PaidAtCairo
FROM finance.Payments
WHERE
    CAST(
        PaidAtUtc AT TIME ZONE 'UTC'
                   AT TIME ZONE 'Egypt Standard Time'
        AS TIME
    ) >= '00:00:00'
    AND
    CAST(
        PaidAtUtc AT TIME ZONE 'UTC'
                   AT TIME ZONE 'Egypt Standard Time'
        AS TIME
    ) < '05:00:00';



    --5.10
    select Id , Topic
    from attendance.AttendanceSessions
    where DATENAME(WEEKDAY , SessionDate) = 'Friday'

    --5.11
    select PhoneNumber
    from [identity].Users
    where PhoneNumber Like '01[0,1,2,5]%'

    --5.12
       select Id , FirstName, CONCAT(
                              LEFT(PhoneNumber,3),
                              REPLICATE('*',LEN(PhoneNumber)-5),
                              RIGHT(PhoneNumber,2))

       from [identity].Users

    --5.13-------
    select CAST(RIGHT(InvoiceNumber,CHARINDEX('-', REVERSE(InvoiceNumber)) - 1) as int) as last
    from finance.Invoices
    order by last 

   --5.14
   select Id , Title ,
   Case
   when EstimatedMinutes Is NULL THEN 'Not set'
   ELSE CONCAT(EstimatedMinutes / 60 , ' h' ,
               EstimatedMinutes % 60 , ' min') 
   END as DurationTime
   from content.Lessons ;

   --5.15
   select Body
   from communication.Announcements
   where Body Like '%[%]%';

   --5.16
   select top(5) WITH TIES Id , InvoiceNumber , TotalAmount
   from finance.Invoices
   order by TotalAmount desc

   --5.17
   select top 10 PERCENT  Id , InvoiceId, PaymentMethodId , Amount
   from finance.Payments
   order by Amount desc

   --5.18
   select Id , Location
   from delivery.Sections
   where Location <> 'Hall A' 
   OR Location IS NULL

   --5.19
  SELECT
    Id,
    InvoiceNumber,
    TotalAmount,
    PaidAmount,
    (TotalAmount - PaidAmount) AS Reminder,

    CASE
        WHEN PaidAmount = 0 THEN 'Not Paid'
        ELSE 'Partially Paid'
    END AS IsPartialPaid,

    CASE
        WHEN DueAtUtc < SYSUTCDATETIME() THEN 'Overdue'
        ELSE 'Not Overdue'
    END AS IsOverdue,

    ROUND(
        (CAST(PaidAmount AS DECIMAL(10,2)) / NULLIF(TotalAmount, 0)) * 100,
        1
    ) AS PercentagePaid
FROM finance.Invoices
WHERE PaidAmount < TotalAmount
ORDER BY Reminder DESC;

  --5.20
  select Id , Concat(FirstName,LastName) as FullName , CreatedAtUtc
  from [identity].Users
  order by CreatedAtUtc desc
  OFFSET 40 ROWS
  FETCH Next 20 ROWS ONLY ;

  --5.21
  declare @LastId int = 1205849;
  select top(50) Id , ActorUserId , EntitySchema , EntityKey , EntityName
  from operations.AuditLogs
  where Id > @LastId
  order by Id 

  --5.22
  select Top(10) Id , InvoiceId , PaymentMethodId , Amount , CreatedAtUtc
  from finance.Payments
  order by CreatedAtUtc desc , Id desc


  ;WITH CleanLessons AS
(
    SELECT UPPER(TRIM(Title)) AS CleanTitle, MAX(EstimatedMinutes) AS EstimatedMinutes
    FROM content.Lessons
    WHERE IsPublished = 1
    GROUP BY UPPER(TRIM(Title))
)
SELECT TOP (10) CleanTitle,
       LEN(CleanTitle) AS TitleLength,
       CASE WHEN EstimatedMinutes IS NULL THEN 'Not set'
            WHEN EstimatedMinutes <= 15 THEN 'Quick'
            WHEN EstimatedMinutes <= 45 THEN 'Standard'
            ELSE 'Long' END AS LessonLength
FROM CleanLessons
WHERE LEN(CleanTitle) > 40
ORDER BY LEN(CleanTitle) DESC, CleanTitle ASC;

-- 5.24
SELECT TOP (12)
       CONVERT(CHAR(7), DueAtUtc, 120) AS DueMonth,
       CurrencyCode,
       CASE WHEN PaidAmount = 0 THEN 'Not paid' ELSE 'Partially paid' END AS PaymentState,
       COUNT(*) AS InvoiceCount,
       SUM(TotalAmount - PaidAmount) AS TotalRemaining
FROM finance.Invoices
WHERE DueAtUtc < SYSUTCDATETIME()
  AND PaidAmount < TotalAmount
GROUP BY CONVERT(CHAR(7), DueAtUtc, 120), CurrencyCode,
         CASE WHEN PaidAmount = 0 THEN 'Not paid' ELSE 'Partially paid' END
ORDER BY DueMonth DESC, CurrencyCode, PaymentState;
GO

     --================================================= Task 6 — Reading the Plan ==========================

  SELECT TOP (15)
       i.InvoiceNumber,
       sp.StudentNumber,
       i.TotalAmount - i.PaidAmount AS Remaining,
CASE WHEN i.DueAtUtc < DATEADD(DAY, -60, SYSUTCDATETIME()) THEN 'Urgent' ELSE 'Normal' END 
AS Urgency
FROM finance.Invoices AS i
INNER JOIN [identity].StudentProfiles AS sp ON sp.Id = i.StudentId
WHERE i.PaidAmount < i.TotalAmount
AND i.DueAtUtc < SYSUTCDATETIME()
ORDER BY Remaining DESC;
  

   --================================================= Task 7 — Make It Faster ==========================

   --7.1 
   set statistics io on ;
   SELECT Id, Email
FROM [identity].Users
WHERE YEAR(CreatedAtUtc) = 2026
AND MONTH(CreatedAtUtc) = 3;

--To

   SELECT Id, Email
FROM [identity].Users
WHERE CreatedAtUtc >= '2026-3-1' and CreatedAtUtc < '2026-4-1'
   set statistics io off ;

   --7.2
   SELECT Id, InvoiceId, Amount
FROM finance.Payments
WHERE DATEDIFF(DAY, PaidAtUtc,
               SYSUTCDATETIME()) <= 30;

--To

 SELECT Id, InvoiceId, Amount
FROM finance.Payments
WHERE  PaidAtUtc >= DATEADD(DAY , -30 , SYSUTCDATETIME())

   --7.3
   SELECT Id, FirstName, LastName
FROM [identity].Users
WHERE LEFT(LastName, 3) = N'Abd';

-- To
   SELECT Id, FirstName, LastName
FROM [identity].Users
WHERE LastName LIKE N'Abd%'  

   --7.4
    SELECT *
FROM operations.AuditLogs
WHERE Id + 1 = 50001;

--To
    SELECT *
FROM operations.AuditLogs
WHERE Id = 50000;

    --7.5
     SELECT Id, TotalAmount, PaidAmount
FROM finance.Invoices
WHERE InvoiceNumber
      = N'LAB-INV-2026-000001';

--To

 SELECT Id, TotalAmount, PaidAmount
FROM finance.Invoices
WHERE InvoiceNumber
      = 'LAB-INV-2026-000001';

      --7.6
      SELECT
    name,
    collation_name
FROM sys.columns
WHERE object_id = OBJECT_ID('[identity].Users')
AND name = 'Email';

      DECLARE @Email NVARCHAR(320) = N'...';
SELECT Id, FirstName, LastName
FROM [identity].Users
WHERE UPPER(Email) = UPPER(@Email);

--To
 DECLARE @Email NVARCHAR(320) = N'...';
SELECT Id, FirstName, LastName
FROM [identity].Users
WHERE Email = @Email;

  --7.7
  DECLARE @LastName NVARCHAR(100) = N'Hassan';
SELECT Id, FirstName, Email
FROM [identity].Users
WHERE (@LastName IS NULL OR LastName = @LastName)
OPTION (RECOMPILE);


--7.8
SELECT Id, Email FROM [identity].Users WHERE CONVERT(DATE, CreatedAtUtc) = '2026-03-15';
SELECT Id, Email FROM [identity].Users
WHERE CreatedAtUtc >= '2026-03-15' AND CreatedAtUtc < '2026-03-16';
GO


     --================================================= Task 8 — When the Estimate Is Wrong ==========================

  declare @from DateTime = '2026-1-1';
    declare @to DateTime = '2026-12-1';

  SELECT InvoiceNumber, StudentId, TotalAmount, PaidAmount, DueAtUtc
FROM finance.Invoices
WHERE DueAtUtc >= @from AND DueAtUtc < @to
ORDER BY TotalAmount - PaidAmount DESC
OPTION(RECOMPILE);

    --================================================= Task 9 — One of Each ==========================================

    SELECT distinct TotalAmount
FROM finance.Invoices


    SELECT distinct Id
FROM finance.Invoices

 --================================================= Task 10 ==========================================
  -- Written answer is in NOTES.md.


    --================================================= Task 11 — End of Semester Changes ==========================================
    --11.1
 
    update academic.Courses
    set PassingScore = 65
   where Code = ' DSAI-101'

   --11.2
   SELECT
    Id,
    FinalScore,
    CASE
        WHEN FinalScore >= 90 THEN 'A'
        WHEN FinalScore >= 80 THEN 'B'
        WHEN FinalScore >= 70 THEN 'C'
        WHEN FinalScore >= 60 THEN 'D'
        ELSE 'F'
    END AS LetterGrade
FROM delivery.Enrollments
WHERE EnrollmentStatusId = 4
  AND FinalScore IS NOT NULL;

  --11.3

  select * 
  from [Identity].Roles ;

  DELETE
  from [Identity].Roles
  where Id = 6 ;

  --11.4

  CREATE TABLE finance.PaymentStaging
(
    Id INT IDENTITY(1,1) PRIMARY KEY,
    InvoiceId INT NOT NULL,
    PaymentMethodId INT NOT NULL,
    Amount DECIMAL(18,2) NOT NULL,
    CreatedAtUtc DATETIME2(3) NOT NULL
);
INSERT INTO finance.PaymentStaging
    (InvoiceId, PaymentMethodId, Amount, CreatedAtUtc)
VALUES
    (101, 1, 1500.00, SYSUTCDATETIME()),
    (102, 2, 2500.00, SYSUTCDATETIME()),
    (103, 1, 750.00, SYSUTCDATETIME());

    TRUNCATE TABLE finance.PaymentStaging

  --11.5
  DROP Table IF EXISTS
  finance.PaymentStaging,
  dbo.CoursesArchive2;


      --================================================= Task 12 — The Auditors Are Coming ==========================================

       CREATE TABLE academic.CoursePassMarkHistory
    (
        Id BIGINT IDENTITY(1,1) PRIMARY KEY,
        CourseId INT NOT NULL,
        OldPassingScore DECIMAL(9,2) NULL,
        NewPassingScore DECIMAL(9,2) NULL,
        ChangedAtUtc DATETIME2(3) NOT NULL,
        ChangedBy SYSNAME NOT NULL
    );

-- Change one department's courses and capture the change atomically.
UPDATE academic.Courses
SET PassingScore = 70
OUTPUT INSERTED.Id, DELETED.PassingScore, INSERTED.PassingScore,
       SYSUTCDATETIME(), SUSER_SNAME()
INTO academic.CoursePassMarkHistory
    (CourseId, OldPassingScore, NewPassingScore, ChangedAtUtc, ChangedBy)
WHERE DepartmentId = (SELECT Id FROM academic.Departments WHERE Code = 'DSAI')
  AND PassingScore <> 70;

-- 12.2 - Create archive with SELECT INTO once, then use DELETE...OUTPUT.
-- This assumes the source table columns shown here; adjust to its real definition if different.
BEGIN
    SELECT TOP (0) *, CAST(NULL AS DATETIME2(3)) AS ArchivedAtUtc
    INTO communication.AnnouncementsArchive
    FROM communication.Announcements;
END;
