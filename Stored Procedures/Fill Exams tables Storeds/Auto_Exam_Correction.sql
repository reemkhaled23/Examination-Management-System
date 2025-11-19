CREATE OR ALTER PROCEDURE Correct_Exam
    @Exam_ID INT
AS
BEGIN
    SET NOCOUNT ON;

    -- 1️⃣ التحقق من أن الامتحان موجود
    IF NOT EXISTS (SELECT 1 FROM Exam WHERE Exam_ID = @Exam_ID)
    BEGIN
        PRINT '❌ Invalid Exam_ID';
        RETURN;
    END

    -- 2️⃣ تحديث الدرجات بناءً على مقارنة الإجابات
    UPDATE SE
    SET SE.Question_Grade = 
        CASE 
            WHEN SE.Choice_ID = Q.Model_Answer_ID THEN 1
            ELSE 0
        END
    FROM Student_Exam SE
    INNER JOIN Questions Q ON SE.Q_ID = Q.Q_ID
    WHERE SE.Exam_ID = @Exam_ID;

    PRINT '✅ Exam corrected successfully. Grades updated for all students.';
END;
GO

---------------------------

EXEC Correct_Exam @Exam_ID = 1002;

SELECT * FROM dbo.Student_Exam
WHERE Exam_ID = 1002


----------------------------------------------

DECLARE @Exam_ID INT = 1002;


SELECT 
    S.St_ID,
    S.F_Name + ' ' + S.L_Name AS Student_Name,
    SE.Exam_ID,
    SUM(SE.Question_Grade) AS Total_Grade
FROM Student_Exam SE
INNER JOIN Student S ON S.St_ID = SE.St_ID
WHERE SE.Exam_ID = @Exam_ID
GROUP BY S.St_ID, S.F_Name, S.L_Name, SE.Exam_ID
ORDER BY Total_Grade DESC;
