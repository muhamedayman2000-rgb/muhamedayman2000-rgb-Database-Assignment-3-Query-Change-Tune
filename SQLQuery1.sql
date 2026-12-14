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