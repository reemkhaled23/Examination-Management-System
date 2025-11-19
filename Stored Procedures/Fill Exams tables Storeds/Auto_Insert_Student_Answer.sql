/* CREATE OR ALTER PROCEDURE AutoInsert_ExamAnswers
    @Exam_ID INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Crs_ID VARCHAR(50);

    -- 1️⃣ تحديد الكورس التابع للامتحان
    SELECT @Crs_ID = Crs_ID 
    FROM Exam 
    WHERE Exam_ID = @Exam_ID;

    IF @Crs_ID IS NULL
    BEGIN
        PRINT '❌ Invalid Exam_ID';
        RETURN;
    END

    -- 2️⃣ إدراج إجابات الطلاب تلقائيًا
    INSERT INTO Student_Exam (St_ID, Exam_ID, Q_ID, Choice_ID, Exam_Day)
    SELECT 
        SC.St_ID,
        EQ.Exam_ID,
        EQ.Q_ID,
        -- اختيار عشوائي لإجابة من جدول Questions_Choices
        (SELECT TOP 1 QC.Choice_ID 
         FROM Questions_Choices QC 
         WHERE QC.Q_ID = EQ.Q_ID 
         ORDER BY NEWID()) AS St_Ans,
        GETDATE()
    FROM Student_Course SC
    INNER JOIN Exam E ON E.Crs_ID = SC.Crs_ID
    INNER JOIN Exam_Questions EQ ON EQ.Exam_ID = E.Exam_ID
    WHERE E.Exam_ID = @Exam_ID;

    PRINT '✅ Auto answers inserted successfully for all students in the course.';
END;
GO

EXEC AutoInsert_ExamAnswers @Exam_ID = 1001;

SELECT * FROM dbo.Student_Exam

SELECT*FROM dbo.Choices
WHERE Choice_ID = 2414  

*/



------------------------------------------------------------------------
/*CREATE OR ALTER PROCEDURE AutoInsert_ExamAnswers
    @Exam_ID INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Crs_ID VARCHAR(50);

    -- 1️  get course 

    SELECT @Crs_ID = Crs_ID 
    FROM Exam 
    WHERE Exam_ID = @Exam_ID;

    IF @Crs_ID IS NULL
    BEGIN
        PRINT '❌ Invalid Exam_ID';
        RETURN;
    END;

    -- 2️ delete old data
    DELETE FROM Student_Exam WHERE Exam_ID = @Exam_ID;

    -- 3️ get random choice for each Stusent using  CROSS APPLY

    INSERT INTO Student_Exam (St_ID, Exam_ID, Q_ID, Choice_ID, Exam_Day)
    SELECT 
        SC.St_ID,
        EQ.Exam_ID,
        EQ.Q_ID,
        QC.Choice_ID,      -- student choice 
        GETDATE()
    FROM Student_Course SC
    INNER JOIN Exam E ON E.Crs_ID = SC.Crs_ID
    INNER JOIN Exam_Questions EQ ON EQ.Exam_ID = E.Exam_ID

    CROSS APPLY (                        -- applay for each student
        SELECT TOP 1 Choice_ID
        FROM Questions_Choices QC
        WHERE QC.Q_ID = EQ.Q_ID
        ORDER BY NEWID()         -- Randam row 
    ) AS QC 
    WHERE E.Exam_ID = @Exam_ID;

    PRINT '✅ Random answers generated uniquely per student and question.';
END;
GO

EXEC AutoInsert_ExamAnswers @Exam_ID = 1002;




SELECT * FROM dbo.Student_Exam
WHERE Exam_ID = 1002

*/

---######################################################################################################################################
  
  


/*

ALTER PROCEDURE GenerateRandomAnswers
    @Exam_ID INT
AS
BEGIN
    SET NOCOUNT ON;

    -- ✅ 1. تأكيد عدم تكرار توليد الإجابات
    IF EXISTS (SELECT 1 FROM Student_Exam WHERE Exam_ID = @Exam_ID)
    BEGIN
        PRINT '⚠ Random answers already generated for this exam.';
        RETURN;
    END;

    DELETE FROM Student_Exam WHERE Exam_ID = @Exam_ID;

    -- ✅ 2. توليد إجابات عشوائية مختلفة لكل طالب
    INSERT INTO Student_Exam (St_ID, Exam_ID, Q_ID, Choice_ID, Exam_Day)
    SELECT 
        SC.St_ID,
        E.Exam_ID,
        EQ.Q_ID,
        QC.Choice_ID,
        GETDATE()
    FROM Student_Course SC
    INNER JOIN Exam E 
        ON SC.Crs_ID = E.Crs_ID
    INNER JOIN Exam_Questions EQ 
        ON EQ.Exam_ID = E.Exam_ID
    CROSS APPLY (
        SELECT TOP 1 Choice_ID
        FROM Questions_Choices QCC
        WHERE QCC.Q_ID = EQ.Q_ID
        ORDER BY CHECKSUM(NEWID(), SC.St_ID, EQ.Q_ID)  -- ✅ تم التصحيح هنا
    ) AS QC
    WHERE E.Exam_ID = @Exam_ID;

    PRINT '✅ Random answers generated uniquely per student and per question for Exam ID: ' + CAST(@Exam_ID AS VARCHAR);
END;


GenerateRandomAnswers @Exam_ID = 1002



SELECT St_ID,SUM(Question_Grade) AS total FROM dbo.Student_Exam
WHERE Exam_ID = 1002
GROUP BY St_ID;

*/


---#############################################################################################

/*
ALTER PROCEDURE GenerateRandomAnswers
    @Exam_ID INT
AS
BEGIN
    SET NOCOUNT ON;

    -- ✅ 1. تأكيد عدم تكرار توليد الإجابات
    IF EXISTS (SELECT 1 FROM Student_Exam WHERE Exam_ID = @Exam_ID)
    BEGIN
        PRINT '⚠ Random answers already generated for this exam.';
        RETURN;
    END;

    DELETE FROM Student_Exam WHERE Exam_ID = @Exam_ID;

    -- ✅ 2. توليد إجابات عشوائية مختلفة لكل طالب ولكل سؤال
    INSERT INTO Student_Exam (St_ID, Exam_ID, Q_ID, Choice_ID, Exam_Day)
    SELECT 
        SC.St_ID,
        E.Exam_ID,
        EQ.Q_ID,
        (
            SELECT TOP 1 QCC.Choice_ID
            FROM Questions_Choices AS QCC
            WHERE QCC.Q_ID = EQ.Q_ID
            ORDER BY CHECKSUM(NEWID(), SC.St_ID, EQ.Q_ID)
        ) AS Choice_ID,
        GETDATE()
    FROM Student_Course AS SC
    INNER JOIN Exam AS E
        ON SC.Crs_ID = E.Crs_ID
    INNER JOIN Exam_Questions AS EQ
        ON EQ.Exam_ID = E.Exam_ID
    WHERE E.Exam_ID = @Exam_ID;

    PRINT '✅ Random answers generated uniquely per student and per question for Exam ID: ' + CAST(@Exam_ID AS VARCHAR);
END;


GenerateRandomAnswers @Exam_ID = 1002



SELECT St_ID,SUM(Question_Grade) AS total FROM dbo.Student_Exam
WHERE Exam_ID = 1002
GROUP BY St_ID;



SELECT COUNT(St_ID ) AS total FROM dbo.Student_Exam
WHERE Exam_ID= 1002

*/
---#############################################################################################




--##############################################################################################################
--DELETE FROM dbo.Student_Exam
--WHERE Exam_ID = 1002

ALTER PROCEDURE GenerateRandomAnswers
    @Exam_ID INT,
    @CorrectRate FLOAT  -- Percentage of students who will answer correctly (e.g., 0.4 for 40%)
AS
BEGIN
    SET NOCOUNT ON;

    -- Step 1: Prevent duplicate generation for the same exam
    IF EXISTS (SELECT 1 FROM Student_Exam WHERE Exam_ID = @Exam_ID)
    BEGIN
        PRINT 'Random answers already generated for this exam.';
        RETURN;
    END;

    -- Step 2: Generate random answers per student and question
    ;WITH StudentQuestions AS (
        SELECT 
            SC.St_ID,
            E.Exam_ID,
            EQ.Q_ID,
            Q.Model_Answer_ID AS Correct_Choice_ID,  -- Correct answer for this question
            ROW_NUMBER() OVER (PARTITION BY EQ.Q_ID ORDER BY NEWID()) AS rn,  -- Random student order per question
            COUNT(*) OVER (PARTITION BY EQ.Q_ID) AS total_students  -- Number of students for this question
        FROM Student_Course SC
        INNER JOIN Exam E 
            ON SC.Crs_ID = E.Crs_ID
        INNER JOIN Exam_Questions EQ 
            ON EQ.Exam_ID = E.Exam_ID
        INNER JOIN Questions Q 
            ON Q.Q_ID = EQ.Q_ID
        WHERE E.Exam_ID = @Exam_ID
    )

    INSERT INTO Student_Exam (St_ID, Exam_ID, Q_ID, Choice_ID, Exam_Day)
    SELECT 
        SQ.St_ID,
        SQ.Exam_ID,
        SQ.Q_ID,
        CASE 
            WHEN SQ.rn <= SQ.total_students * @CorrectRate THEN SQ.Correct_Choice_ID  -- Correct answers
            ELSE (
                SELECT TOP 1 QCC.Choice_ID
                FROM Questions_Choices QCC
                WHERE QCC.Q_ID = SQ.Q_ID 
                      AND QCC.Choice_ID <> SQ.Correct_Choice_ID  -- Only wrong choices
                ORDER BY CHECKSUM(NEWID(), SQ.St_ID, SQ.Q_ID)
            )
        END AS Choice_ID,
        GETDATE()
    FROM StudentQuestions SQ;

    PRINT 'Random answers generated with the specified correct rate.';
END;


--GenerateRandomAnswers @Exam_ID = 1002

SELECT SUM(Question_Grade)AS total FROM dbo.Student_Exam
WHERE Exam_ID = 1002
GROUP BY St_ID


SELECT * FROM dbo.Student_Exam 
WHERE St_ID = 3855

