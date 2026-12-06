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