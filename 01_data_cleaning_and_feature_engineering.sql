CREATE DATABASE Healthcare_Readmission;
USE Healthcare_Readmission;
GO
--===========================--
--DATA QUALITY ASSESSMENT--
--===========================--

--CHECK IMPORTED TABLE--
--===========================--
SELECT
    COUNT(*) AS Total_Records,
    COUNT(number_emergency) AS Non_Null_Records,
    SUM(CASE
        WHEN number_emergency IS NULL THEN 1
        ELSE 0
    END) AS Missing_Values
FROM dbo.diabetic_data_raw_v2;

--CHECK TABLE SCHEMA--
--===========================--
SELECT
    TABLE_SCHEMA,
    TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE';

--CHECK COLS NAMES AND DATA TYPES --
--===========================--
SELECT
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'diabetic_data_raw_v2'
AND TABLE_SCHEMA = 'dbo'
ORDER BY ORDINAL_POSITION;

--CHECK TOTAL COLS--
--===========================--
SELECT
    COUNT(*) AS Total_Columns
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'diabetic_data_raw_v2'
AND TABLE_SCHEMA = 'dbo';

--Check duplicate encounter records--
SELECT
    encounter_id,
    COUNT(*) AS Encounter_Count
FROM dbo.diabetic_data_raw_v2
GROUP BY encounter_id
HAVING COUNT(*) > 1;

--CHECK UNIQUE PATIENTS--
SELECT
    COUNT(*) AS Total_Records,
    COUNT(DISTINCT patient_nbr) AS Unique_Patients,
    COUNT(DISTINCT encounter_id) AS Unique_Encounters
FROM dbo.diabetic_data_raw_v2;

--MISSING VALUE ANALYSIS--
--==============================--
--Identify question mark values--
SELECT
    SUM(CASE WHEN race = '?' THEN 1 ELSE 0 END) AS Missing_Race,
    SUM(CASE WHEN weight = '?' THEN 1 ELSE 0 END) AS Missing_Weight,
    SUM(CASE WHEN payer_code = '?' THEN 1 ELSE 0 END) AS Missing_Payer_Code,
    SUM(CASE WHEN medical_specialty = '?' THEN 1 ELSE 0 END) AS Missing_Medical_Specialty,
    SUM(CASE WHEN diag_1 = '?' THEN 1 ELSE 0 END) AS Missing_Diag_1,
    SUM(CASE WHEN diag_2 = '?' THEN 1 ELSE 0 END) AS Missing_Diag_2,
    SUM(CASE WHEN diag_3 = '?' THEN 1 ELSE 0 END) AS Missing_Diag_3
FROM dbo.diabetic_data_raw_V2;

--Identify actual NULL values--
SELECT
    SUM(CASE
        WHEN max_glu_serum = 'None' THEN 1
        ELSE 0
    END) AS Missing_Max_Glu_Serum,
    SUM(CASE
        WHEN A1Cresult = 'None' THEN 1
        ELSE 0
    END) AS Missing_A1Cresult,
    SUM(CASE
        WHEN max_glu_serum IS NULL THEN 1
        ELSE 0
    END) AS Actual_Null_Max_Glu,
    SUM(CASE
        WHEN A1Cresult IS NULL THEN 1
        ELSE 0
    END) AS Actual_Null_A1C
FROM dbo.diabetic_data_raw_V2;

--Check actual NULL values across all 50 columns--
DECLARE @SQL NVARCHAR(MAX) = N'';
SELECT @SQL = @SQL +
    CASE
        WHEN @SQL = N'' THEN N''
        ELSE N' UNION ALL '
    END +
    N'
    SELECT
        N''' + REPLACE(COLUMN_NAME, '''', '''''') + N''' AS Column_Name,
        COUNT(*) AS Missing_Count
    FROM dbo.diabetic_data_raw_v2
    WHERE ' + QUOTENAME(COLUMN_NAME) + N' IS NULL
    HAVING COUNT(*) > 0'
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'diabetic_data_raw_v2'
AND TABLE_SCHEMA = 'dbo';
EXEC sp_executesql @SQL;

--STANDARDIZE MISSING VALUES--

--Update the cleaned table--
--==========================--
IF OBJECT_ID('dbo.diabetic_data_cleaned_v2', 'U') IS NULL
BEGIN
    SELECT *
    INTO dbo.diabetic_data_cleaned_v2
    FROM dbo.diabetic_data_raw_v2;
END;

SELECT
COUNT(*) AS Total_Records
FROM dbo.diabetic_data_cleaned_v2;

SELECT
    COUNT(*) AS Total_Columns
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'diabetic_data_cleaned_v2'
AND TABLE_SCHEMA = 'dbo';

--STANDARDIZE MISSING VALUES--

--Replace question marks with Unknown--
UPDATE dbo.diabetic_data_cleaned_v2
SET
    race = CASE
        WHEN race = '?' THEN 'Unknown'
        ELSE race
    END,

    weight = CASE
        WHEN weight = '?' THEN 'Unknown'
        ELSE weight
    END,

    payer_code = CASE
        WHEN payer_code = '?' THEN 'Unknown'
        ELSE payer_code
    END,

    medical_specialty = CASE
        WHEN medical_specialty = '?' THEN 'Unknown'
        ELSE medical_specialty
    END,

    diag_1 = CASE
        WHEN diag_1 = '?' THEN 'Unknown'
        ELSE diag_1
    END,

    diag_2 = CASE
        WHEN diag_2 = '?' THEN 'Unknown'
        ELSE diag_2
    END,

    diag_3 = CASE
        WHEN diag_3 = '?' THEN 'Unknown'
        ELSE diag_3
    END;

--Replace None with Not Measured--
UPDATE dbo.diabetic_data_cleaned_v2
SET
    max_glu_serum = CASE
        WHEN max_glu_serum = 'None' THEN 'Not Measured'
        ELSE max_glu_serum
    END,

    A1Cresult = CASE
        WHEN A1Cresult = 'None' THEN 'Not Measured'
        ELSE A1Cresult
    END;

--VERIFY MISSING VALUE STANDARDIZATION--

--Verify question mark replacement--
SELECT
    SUM(CASE WHEN race = '?' THEN 1 ELSE 0 END) AS Remaining_Race,
    SUM(CASE WHEN weight = '?' THEN 1 ELSE 0 END) AS Remaining_Weight,
    SUM(CASE WHEN payer_code = '?' THEN 1 ELSE 0 END) AS Remaining_Payer,
    SUM(CASE WHEN medical_specialty = '?' THEN 1 ELSE 0 END) AS Remaining_Specialty,
    SUM(CASE WHEN diag_1 = '?' THEN 1 ELSE 0 END) AS Remaining_Diag_1,
    SUM(CASE WHEN diag_2 = '?' THEN 1 ELSE 0 END) AS Remaining_Diag_2,
    SUM(CASE WHEN diag_3 = '?' THEN 1 ELSE 0 END) AS Remaining_Diag_3
FROM dbo.diabetic_data_cleaned_v2;

--Verify clinical missing-value replacement--
SELECT
    SUM(CASE
        WHEN max_glu_serum = 'None' THEN 1
        ELSE 0
    END) AS Remaining_Glucose_None,
    SUM(CASE
        WHEN A1Cresult = 'None' THEN 1
        ELSE 0
    END) AS Remaining_A1C_None
FROM dbo.diabetic_data_cleaned_v2;

--Verify clinical categories--
--max_glu_serum--
SELECT
    max_glu_serum,
    COUNT(*) AS Patient_Encounters
FROM dbo.diabetic_data_cleaned_v2
GROUP BY max_glu_serum;

--A1Cresult--
SELECT
    A1Cresult,
    COUNT(*) AS Patient_Encounters
FROM dbo.diabetic_data_cleaned_v2
GROUP BY A1Cresult;

--CATEGORICAL VARIABLE VALIDATION--
SELECT DISTINCT gender
FROM dbo.diabetic_data_cleaned_v2;

SELECT DISTINCT race
FROM dbo.diabetic_data_cleaned_v2;

SELECT DISTINCT age
FROM dbo.diabetic_data_cleaned_v2;

SELECT DISTINCT insulin
FROM dbo.diabetic_data_cleaned_v2;

SELECT DISTINCT diabetesMed
FROM dbo.diabetic_data_cleaned_v2;

SELECT DISTINCT change
FROM dbo.diabetic_data_cleaned_v2;

--TARGET VARIABLE VALIDATION (readmitted) --
SELECT
readmitted,
COUNT(*) AS Total_Encounters,
CAST(COUNT(*) * 100.0 /
        (SELECT COUNT(*)FROM dbo.diabetic_data_cleaned_v2) AS DECIMAL(10,2)) AS Percentage
FROM dbo.diabetic_data_cleaned_v2
GROUP BY readmitted
ORDER BY Total_Encounters DESC;

--NUMERICAL VARIABLE VALIDATION--
SELECT
    MIN(time_in_hospital) AS Min_Hospital_Stay,
    MAX(time_in_hospital) AS Max_Hospital_Stay,

    MIN(num_lab_procedures) AS Min_Lab_Procedures,
    MAX(num_lab_procedures) AS Max_Lab_Procedures,

    MIN(num_medications) AS Min_Medications,
    MAX(num_medications) AS Max_Medications,

    MIN(number_inpatient) AS Min_Inpatient,
    MAX(number_inpatient) AS Max_Inpatient,

    MIN(number_emergency) AS Min_Emergency,
    MAX(number_emergency) AS Max_Emergency,

    MIN(number_outpatient) AS Min_Outpatient,
    MAX(number_outpatient) AS Max_Outpatient,

    MIN(number_diagnoses) AS Min_Diagnoses,
    MAX(number_diagnoses) AS Max_Diagnoses
FROM dbo.diabetic_data_cleaned_v2;


SELECT
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'diabetic_data_raw_v2'
AND TABLE_SCHEMA = 'dbo'
AND COLUMN_NAME IN (
    'number_emergency',
    'number_inpatient',
    'number_outpatient',
    'number_diagnoses',
    'diabetesMed'
);

--FINAL VALIDATION--
SELECT
    COUNT(*) AS Total_Records,

    COUNT(DISTINCT encounter_id) AS Unique_Encounters,

    COUNT(DISTINCT patient_nbr) AS Unique_Patients,

    COUNT(number_emergency) AS Valid_Emergency_Records,

    SUM(CASE
        WHEN readmitted = '<30' THEN 1
        ELSE 0
    END) AS Readmitted_Within_30_Days,

    SUM(CASE
        WHEN readmitted = '>30' THEN 1
        ELSE 0
    END) AS Readmitted_After_30_Days,

    SUM(CASE
        WHEN readmitted = 'NO' THEN 1
        ELSE 0
    END) AS Not_Readmitted
FROM dbo.diabetic_data_cleaned_v2;

--==FEATURE ENGINEERING==--

--1.Add Age_Group column--
ALTER TABLE dbo.diabetic_data_cleaned_v2
ADD Age_Group VARCHAR(20);

UPDATE dbo.diabetic_data_cleaned_v2
SET Age_Group =
    CASE
        WHEN age IN ('[0-10)', '[10-20)', '[20-30)')
            THEN 'Below 30'
        WHEN age IN ('[30-40)', '[40-50)')
            THEN '30-50'
        WHEN age IN ('[50-60)', '[60-70)')
            THEN '50-70'
        WHEN age IN ('[70-80)', '[80-90)', '[90-100)')
            THEN '70+'
        ELSE 'Unknown'
    END;
--Verify Age_Group--
SELECT
Age_Group,
COUNT(*) AS Total_Encounters
FROM dbo.diabetic_data_cleaned_v2
GROUP BY Age_Group
ORDER BY
    CASE Age_Group
        WHEN 'Below 30' THEN 1
        WHEN '30-50' THEN 2
        WHEN '50-70' THEN 3
        WHEN '70+' THEN 4
        ELSE 5
    END;

--2.CREATE READMISSION_30_DAYS--
ALTER TABLE dbo.diabetic_data_cleaned_v2
ADD Readmission_30_Days INT;

UPDATE dbo.diabetic_data_cleaned_v2
SET Readmission_30_Days =
    CASE
        WHEN readmitted = '<30' THEN 1
        WHEN readmitted IN ('>30', 'NO') THEN 0
        ELSE NULL
    END;

--Validate target distribution--
SELECT
Readmission_30_Days,
COUNT(*) AS Total_Encounters,
CAST(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*)
         FROM dbo.diabetic_data_cleaned_v2)
        AS DECIMAL(10,2)
    ) AS Percentage
FROM dbo.diabetic_data_cleaned_v2
GROUP BY Readmission_30_Days
ORDER BY Readmission_30_Days DESC;

--VALIDATE BOTH NEW FEATURES--
SELECT TOP 20
    encounter_id,
    patient_nbr,
    age,
    Age_Group,
    readmitted,
    Readmission_30_Days

FROM dbo.diabetic_data_cleaned_v2
ORDER BY encounter_id;


SELECT
Age_Group,
COUNT(*) AS Total_Encounters,
SUM(Readmission_30_Days) AS Readmitted_Within_30_Days,
CAST(
        SUM(Readmission_30_Days) * 100.0 / COUNT(*)
        AS DECIMAL(10,2)
    ) AS Readmission_Rate
FROM dbo.diabetic_data_cleaned_v2
GROUP BY Age_Group
ORDER BY
    CASE Age_Group
        WHEN 'Below 30' THEN 1
        WHEN '30-50' THEN 2
        WHEN '50-70' THEN 3
        WHEN '70+' THEN 4
        ELSE 5
    END;

--3.Total Diabetes Medication Count--
ALTER TABLE dbo.diabetic_data_cleaned_v2
ADD Total_Diabetes_Medications INT;
GO

UPDATE dbo.diabetic_data_cleaned_v2
SET Total_Diabetes_Medications =
    CASE WHEN metformin IN ('Steady', 'Up', 'Down') THEN 1 ELSE 0 END +
    CASE WHEN repaglinide IN ('Steady', 'Up', 'Down') THEN 1 ELSE 0 END +
    CASE WHEN nateglinide IN ('Steady', 'Up', 'Down') THEN 1 ELSE 0 END +
    CASE WHEN chlorpropamide IN ('Steady', 'Up', 'Down') THEN 1 ELSE 0 END +
    CASE WHEN glimepiride IN ('Steady', 'Up', 'Down') THEN 1 ELSE 0 END +
    CASE WHEN acetohexamide IN ('Steady', 'Up', 'Down') THEN 1 ELSE 0 END +
    CASE WHEN glipizide IN ('Steady', 'Up', 'Down') THEN 1 ELSE 0 END +
    CASE WHEN glyburide IN ('Steady', 'Up', 'Down') THEN 1 ELSE 0 END +
    CASE WHEN tolbutamide IN ('Steady', 'Up', 'Down') THEN 1 ELSE 0 END +
    CASE WHEN pioglitazone IN ('Steady', 'Up', 'Down') THEN 1 ELSE 0 END +
    CASE WHEN rosiglitazone IN ('Steady', 'Up', 'Down') THEN 1 ELSE 0 END +
    CASE WHEN acarbose IN ('Steady', 'Up', 'Down') THEN 1 ELSE 0 END +
    CASE WHEN miglitol IN ('Steady', 'Up', 'Down') THEN 1 ELSE 0 END +
    CASE WHEN troglitazone IN ('Steady', 'Up', 'Down') THEN 1 ELSE 0 END +
    CASE WHEN tolazamide IN ('Steady', 'Up', 'Down') THEN 1 ELSE 0 END +
    CASE WHEN examide IN ('Steady', 'Up', 'Down') THEN 1 ELSE 0 END +
    CASE WHEN citoglipton IN ('Steady', 'Up', 'Down') THEN 1 ELSE 0 END +
    CASE WHEN insulin IN ('Steady', 'Up', 'Down') THEN 1 ELSE 0 END +
    CASE WHEN glyburide_metformin IN ('Steady', 'Up', 'Down') THEN 1 ELSE 0 END +
    CASE WHEN glipizide_metformin IN ('Steady', 'Up', 'Down') THEN 1 ELSE 0 END +
    CASE WHEN glimepiride_pioglitazone IN ('Steady', 'Up', 'Down') THEN 1 ELSE 0 END +
    CASE WHEN metformin_rosiglitazone IN ('Steady', 'Up', 'Down') THEN 1 ELSE 0 END +
    CASE WHEN metformin_pioglitazone IN ('Steady', 'Up', 'Down') THEN 1 ELSE 0 END;
GO

--Check the medication count distribution--
SELECT
    Total_Diabetes_Medications,
    COUNT(*) AS Total_Encounters
FROM dbo.diabetic_data_cleaned_v2
GROUP BY Total_Diabetes_Medications
ORDER BY Total_Diabetes_Medications;

--Validate sample records--
SELECT TOP 20
    encounter_id,
    metformin,
    glipizide,
    insulin,
    glyburide_metformin,
    Total_Diabetes_Medications,
    Readmission_30_Days
FROM dbo.diabetic_data_cleaned_v2
ORDER BY encounter_id;

--VALIDATION--
SELECT
    Total_Diabetes_Medications,
    COUNT(*) AS Total_Encounters,
	CAST(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ()AS DECIMAL(10,2)) AS Percentage
FROM dbo.diabetic_data_cleaned_v2
GROUP BY Total_Diabetes_Medications
ORDER BY Total_Diabetes_Medications;

--4.Medication Burden Analysis--
ALTER TABLE dbo.diabetic_data_cleaned_v2
ADD Medication_Burden VARCHAR(30);

UPDATE dbo.diabetic_data_cleaned_v2
SET Medication_Burden =
    CASE
        WHEN Total_Diabetes_Medications = 0
            THEN 'No Recorded Medication'
        WHEN Total_Diabetes_Medications BETWEEN 1 AND 2
            THEN 'Low'
        WHEN Total_Diabetes_Medications BETWEEN 3 AND 4
            THEN 'Moderate'
        WHEN Total_Diabetes_Medications >= 5
            THEN 'High'
        ELSE 'Unknown'
    END;

--Calculate the distribution with percentages--
SELECT
    Medication_Burden,
    COUNT(*) AS Total_Encounters,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ()
        AS DECIMAL(10,2)
    ) AS Percentage
FROM dbo.diabetic_data_cleaned_v2
GROUP BY Medication_Burden
ORDER BY
    CASE Medication_Burden
        WHEN 'No Recorded Medication' THEN 1
        WHEN 'Low' THEN 2
        WHEN 'Moderate' THEN 3
        WHEN 'High' THEN 4
        ELSE 5
    END;

--Analyse medication burden against 30-day readmission--
SELECT
    Medication_Burden,
    COUNT(*) AS Total_Encounters,
    SUM(Readmission_30_Days) AS Readmitted_Encounters,
    CAST(
        SUM(Readmission_30_Days) * 100.0 / COUNT(*)
        AS DECIMAL(10,2)
    ) AS Readmission_Rate
FROM dbo.diabetic_data_cleaned_v2
GROUP BY Medication_Burden
ORDER BY
    CASE Medication_Burden
        WHEN 'No Recorded Medication' THEN 1
        WHEN 'Low' THEN 2
        WHEN 'Moderate' THEN 3
        WHEN 'High' THEN 4
        ELSE 5
    END;

--5.Create Length of Stay Categories--
ALTER TABLE dbo.diabetic_data_cleaned_v2
ADD Length_of_Stay_Category VARCHAR(30);

UPDATE dbo.diabetic_data_cleaned_v2
SET Length_of_Stay_Category =
    CASE
        WHEN time_in_hospital BETWEEN 1 AND 2
            THEN 'Short Stay'
        WHEN time_in_hospital BETWEEN 3 AND 5
            THEN 'Moderate Stay'
        WHEN time_in_hospital BETWEEN 6 AND 9
            THEN 'Long Stay'
        WHEN time_in_hospital BETWEEN 10 AND 14
            THEN 'Very Long Stay'
        ELSE 'Unknown'
    END;

--Analyse the distribution--
SELECT
    Length_of_Stay_Category,
    COUNT(*) AS Total_Encounters,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ()
        AS DECIMAL(10,2)
    ) AS Percentage
FROM dbo.diabetic_data_cleaned_v2
GROUP BY Length_of_Stay_Category
ORDER BY
    CASE Length_of_Stay_Category
        WHEN 'Short Stay' THEN 1
        WHEN 'Moderate Stay' THEN 2
        WHEN 'Long Stay' THEN 3
        WHEN 'Very Long Stay' THEN 4
        ELSE 5
    END;

--Analyse readmission rates--
SELECT
    Length_of_Stay_Category,
    COUNT(*) AS Total_Encounters,
    SUM(Readmission_30_Days) AS Readmitted_Encounters,
    CAST(
        SUM(Readmission_30_Days) * 100.0 / COUNT(*)
        AS DECIMAL(10,2)
    ) AS Readmission_Rate
FROM dbo.diabetic_data_cleaned_v2
GROUP BY Length_of_Stay_Category
ORDER BY
    CASE Length_of_Stay_Category
        WHEN 'Short Stay' THEN 1
        WHEN 'Moderate Stay' THEN 2
        WHEN 'Long Stay' THEN 3
        WHEN 'Very Long Stay' THEN 4
        ELSE 5
    END;

--6.Create Inpatient Visit Frequency Categories--
ALTER TABLE dbo.diabetic_data_cleaned_v2
ADD Inpatient_Visit_Category VARCHAR(40);

UPDATE dbo.diabetic_data_cleaned_v2
SET Inpatient_Visit_Category =
    CASE
        WHEN number_inpatient = 0
            THEN 'No Previous Visit'
        WHEN number_inpatient = 1
            THEN 'One Previous Visit'
        WHEN number_inpatient BETWEEN 2 AND 3
            THEN 'Moderate Previous Visits'
        WHEN number_inpatient >= 4
            THEN 'Frequent Previous Visits'
        ELSE 'Unknown'
    END;

--Analyse distribution--
SELECT
    Inpatient_Visit_Category,
    COUNT(*) AS Total_Encounters,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ()
        AS DECIMAL(10,2)
    ) AS Percentage
FROM dbo.diabetic_data_cleaned_v2
GROUP BY Inpatient_Visit_Category
ORDER BY
    CASE Inpatient_Visit_Category
        WHEN 'No Previous Visit' THEN 1
        WHEN 'One Previous Visit' THEN 2
        WHEN 'Moderate Previous Visits' THEN 3
        WHEN 'Frequent Previous Visits' THEN 4
        ELSE 5
    END;

--Analyse readmission rates--
SELECT
    Inpatient_Visit_Category,
    COUNT(*) AS Total_Encounters,
    SUM(Readmission_30_Days) AS Readmitted_Encounters,
    CAST(
        SUM(Readmission_30_Days) * 100.0 / COUNT(*)
        AS DECIMAL(10,2)
    ) AS Readmission_Rate
FROM dbo.diabetic_data_cleaned_v2
GROUP BY Inpatient_Visit_Category
ORDER BY
    CASE Inpatient_Visit_Category
        WHEN 'No Previous Visit' THEN 1
        WHEN 'One Previous Visit' THEN 2
        WHEN 'Moderate Previous Visits' THEN 3
        WHEN 'Frequent Previous Visits' THEN 4
        ELSE 5
    END;

--7.Emergency Visit Frequency Categories--
ALTER TABLE dbo.diabetic_data_cleaned_v2
ADD Emergency_Visit_Category VARCHAR(40);

UPDATE dbo.diabetic_data_cleaned_v2
SET Emergency_Visit_Category =
    CASE
        WHEN number_emergency = 0
            THEN 'No Previous Visit'
        WHEN number_emergency = 1
            THEN 'One Previous Visit'
        WHEN number_emergency BETWEEN 2 AND 3
            THEN 'Moderate Previous Visits'
        WHEN number_emergency >= 4
            THEN 'Frequent Previous Visits'
        ELSE 'Unknown'
    END;

SELECT
    Emergency_Visit_Category,
    COUNT(*) AS Total_Encounters,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ()
        AS DECIMAL(10,2)
    ) AS Percentage
FROM dbo.diabetic_data_cleaned_v2
GROUP BY Emergency_Visit_Category
ORDER BY
    CASE Emergency_Visit_Category
        WHEN 'No Previous Visit' THEN 1
        WHEN 'One Previous Visit' THEN 2
        WHEN 'Moderate Previous Visits' THEN 3
        WHEN 'Frequent Previous Visits' THEN 4
        ELSE 5
    END;

SELECT
    Emergency_Visit_Category,
    COUNT(*) AS Total_Encounters,
    SUM(Readmission_30_Days) AS Readmitted_Encounters,
    CAST(
        SUM(Readmission_30_Days) * 100.0 / COUNT(*)
        AS DECIMAL(10,2)
    ) AS Readmission_Rate
FROM dbo.diabetic_data_cleaned_v2
GROUP BY Emergency_Visit_Category
ORDER BY
    CASE Emergency_Visit_Category
        WHEN 'No Previous Visit' THEN 1
        WHEN 'One Previous Visit' THEN 2
        WHEN 'Moderate Previous Visits' THEN 3
        WHEN 'Frequent Previous Visits' THEN 4
        ELSE 5
    END;

--8.Create Outpatient Visit Frequency Categories--
ALTER TABLE dbo.diabetic_data_cleaned_v2
ADD Outpatient_Visit_Category VARCHAR(40);

UPDATE dbo.diabetic_data_cleaned_v2
SET Outpatient_Visit_Category =
    CASE
        WHEN number_outpatient = 0
            THEN 'No Previous Visit'
        WHEN number_outpatient = 1
            THEN 'One Previous Visit'
        WHEN number_outpatient BETWEEN 2 AND 3
            THEN 'Moderate Previous Visits'
        WHEN number_outpatient >= 4
            THEN 'Frequent Previous Visits'
        ELSE 'Unknown'
    END;

SELECT
    Outpatient_Visit_Category,
    COUNT(*) AS Total_Encounters,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ()
        AS DECIMAL(10,2)
    ) AS Percentage
FROM dbo.diabetic_data_cleaned_v2
GROUP BY Outpatient_Visit_Category
ORDER BY
    CASE Outpatient_Visit_Category
        WHEN 'No Previous Visit' THEN 1
        WHEN 'One Previous Visit' THEN 2
        WHEN 'Moderate Previous Visits' THEN 3
        WHEN 'Frequent Previous Visits' THEN 4
        ELSE 5
    END;

SELECT
    Outpatient_Visit_Category,
    COUNT(*) AS Total_Encounters,
    SUM(Readmission_30_Days) AS Readmitted_Encounters,
    CAST(
        SUM(Readmission_30_Days) * 100.0 / COUNT(*)
        AS DECIMAL(10,2)
    ) AS Readmission_Rate
FROM dbo.diabetic_data_cleaned_v2
GROUP BY Outpatient_Visit_Category
ORDER BY
    CASE Outpatient_Visit_Category
        WHEN 'No Previous Visit' THEN 1
        WHEN 'One Previous Visit' THEN 2
        WHEN 'Moderate Previous Visits' THEN 3
        WHEN 'Frequent Previous Visits' THEN 4
        ELSE 5
    END;

--9. Create Diagnosis Count Categories--
ALTER TABLE dbo.diabetic_data_cleaned_v2
ADD Diagnosis_Count_Category VARCHAR(40);

UPDATE dbo.diabetic_data_cleaned_v2
SET Diagnosis_Count_Category =
    CASE
        WHEN number_diagnoses BETWEEN 1 AND 3
            THEN 'Low Diagnosis Count'
        WHEN number_diagnoses BETWEEN 4 AND 6
            THEN 'Moderate Diagnosis Count'
        WHEN number_diagnoses BETWEEN 7 AND 9
            THEN 'High Diagnosis Count'
        WHEN number_diagnoses >= 10
            THEN 'Very High Diagnosis Count'
        ELSE 'Unknown'
    END;

SELECT
    Diagnosis_Count_Category,
    COUNT(*) AS Total_Encounters,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ()
        AS DECIMAL(10,2)
    ) AS Percentage
FROM dbo.diabetic_data_cleaned_v2
GROUP BY Diagnosis_Count_Category
ORDER BY
    CASE Diagnosis_Count_Category
        WHEN 'Low Diagnosis Count' THEN 1
        WHEN 'Moderate Diagnosis Count' THEN 2
        WHEN 'High Diagnosis Count' THEN 3
        WHEN 'Very High Diagnosis Count' THEN 4
        ELSE 5
    END;

SELECT
    Diagnosis_Count_Category,
    COUNT(*) AS Total_Encounters,
    SUM(Readmission_30_Days) AS Readmitted_Encounters,
    CAST(
        SUM(Readmission_30_Days) * 100.0 / COUNT(*)
        AS DECIMAL(10,2)
    ) AS Readmission_Rate
FROM dbo.diabetic_data_cleaned_v2
GROUP BY Diagnosis_Count_Category
ORDER BY
    CASE Diagnosis_Count_Category
        WHEN 'Low Diagnosis Count' THEN 1
        WHEN 'Moderate Diagnosis Count' THEN 2
        WHEN 'High Diagnosis Count' THEN 3
        WHEN 'Very High Diagnosis Count' THEN 4
        ELSE 5
    END;

--10.Create Laboratory Procedure Count Categories--
ALTER TABLE dbo.diabetic_data_cleaned_v2
ADD Lab_Procedure_Category VARCHAR(40);

UPDATE dbo.diabetic_data_cleaned_v2
SET Lab_Procedure_Category =
    CASE
        WHEN num_lab_procedures BETWEEN 1 AND 30
            THEN 'Low Lab Utilization'
        WHEN num_lab_procedures BETWEEN 31 AND 60
            THEN 'Moderate Lab Utilization'
        WHEN num_lab_procedures BETWEEN 61 AND 90
            THEN 'High Lab Utilization'
        WHEN num_lab_procedures > 90
            THEN 'Very High Lab Utilization'
        ELSE 'Unknown'
    END;

SELECT
    Lab_Procedure_Category,
    COUNT(*) AS Total_Encounters,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ()
        AS DECIMAL(10,2)
    ) AS Percentage
FROM dbo.diabetic_data_cleaned_v2
GROUP BY Lab_Procedure_Category
ORDER BY
    CASE Lab_Procedure_Category
        WHEN 'Low Lab Utilization' THEN 1
        WHEN 'Moderate Lab Utilization' THEN 2
        WHEN 'High Lab Utilization' THEN 3
        WHEN 'Very High Lab Utilization' THEN 4
        ELSE 5
    END;

SELECT
    Lab_Procedure_Category,
    COUNT(*) AS Total_Encounters,
    SUM(Readmission_30_Days) AS Readmitted_Encounters,
    CAST(
        SUM(Readmission_30_Days) * 100.0 / COUNT(*)
        AS DECIMAL(10,2)
    ) AS Readmission_Rate
FROM dbo.diabetic_data_cleaned_v2
GROUP BY Lab_Procedure_Category
ORDER BY
    CASE Lab_Procedure_Category
        WHEN 'Low Lab Utilization' THEN 1
        WHEN 'Moderate Lab Utilization' THEN 2
        WHEN 'High Lab Utilization' THEN 3
        WHEN 'Very High Lab Utilization' THEN 4
        ELSE 5
    END;

--11.Create Medication Count Categories--
ALTER TABLE dbo.diabetic_data_cleaned_v2
ADD Medication_Count_Category VARCHAR(40);

UPDATE dbo.diabetic_data_cleaned_v2
SET Medication_Count_Category =
    CASE
        WHEN num_medications BETWEEN 1 AND 5
            THEN 'Low Medication Count'
        WHEN num_medications BETWEEN 6 AND 10
            THEN 'Moderate Medication Count'
        WHEN num_medications BETWEEN 11 AND 15
            THEN 'High Medication Count'
        WHEN num_medications > 15
            THEN 'Very High Medication Count'
        ELSE 'Unknown'
    END;

SELECT
    Medication_Count_Category,
    COUNT(*) AS Total_Encounters,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ()
        AS DECIMAL(10,2)
    ) AS Percentage
FROM dbo.diabetic_data_cleaned_v2
GROUP BY Medication_Count_Category
ORDER BY
    CASE Medication_Count_Category
        WHEN 'Low Medication Count' THEN 1
        WHEN 'Moderate Medication Count' THEN 2
        WHEN 'High Medication Count' THEN 3
        WHEN 'Very High Medication Count' THEN 4
        ELSE 5
    END;

SELECT
    Medication_Count_Category,
    COUNT(*) AS Total_Encounters,
    SUM(Readmission_30_Days) AS Readmitted_Encounters,
    CAST(
        SUM(Readmission_30_Days) * 100.0 / COUNT(*)
        AS DECIMAL(10,2)
    ) AS Readmission_Rate
FROM dbo.diabetic_data_cleaned_v2
GROUP BY Medication_Count_Category
ORDER BY
    CASE Medication_Count_Category
        WHEN 'Low Medication Count' THEN 1
        WHEN 'Moderate Medication Count' THEN 2
        WHEN 'High Medication Count' THEN 3
        WHEN 'Very High Medication Count' THEN 4
        ELSE 5
    END;

--12.Create Age Group Readmission Analysis Summary--

 --Age group vs readmission--
SELECT
    Age_Group,
    COUNT(*) AS Total_Encounters,
    SUM(Readmission_30_Days) AS Readmitted_Encounters,
    CAST(
        SUM(Readmission_30_Days) * 100.0 / COUNT(*)
        AS DECIMAL(10,2)
    ) AS Readmission_Rate
FROM dbo.diabetic_data_cleaned_v2
GROUP BY Age_Group
ORDER BY
    CASE Age_Group
        WHEN 'Below 30' THEN 1
        WHEN '30-50' THEN 2
        WHEN '50-70' THEN 3
        WHEN '70+' THEN 4
        ELSE 5
    END;

--Compare readmission across age and medication burden--
SELECT
    Age_Group,
    Medication_Burden,
    COUNT(*) AS Total_Encounters,
    SUM(Readmission_30_Days) AS Readmitted_Encounters,
    CAST(
        SUM(Readmission_30_Days) * 100.0 / COUNT(*)
        AS DECIMAL(10,2)
    ) AS Readmission_Rate
FROM dbo.diabetic_data_cleaned_v2
GROUP BY
    Age_Group,
    Medication_Burden
ORDER BY
    Age_Group,
    Medication_Burden;


--VALIDATION--
SELECT
    Age_Group,
    Medication_Burden,
    COUNT(*) AS Total_Encounters
FROM dbo.diabetic_data_cleaned_v2
GROUP BY
    Age_Group,
    Medication_Burden
ORDER BY
    CASE Age_Group
        WHEN 'Below 30' THEN 1
        WHEN '30-50' THEN 2
        WHEN '50-70' THEN 3
        WHEN '70+' THEN 4
        ELSE 5
    END,
    CASE Medication_Burden
        WHEN 'No Recorded Medication' THEN 1
        WHEN 'Low' THEN 2
        WHEN 'Moderate' THEN 3
        WHEN 'High' THEN 4
        ELSE 5
    END;

--13.Total Previous Healthcare Visits--
ALTER TABLE dbo.diabetic_data_cleaned_v2
ADD Total_Previous_Visits INT;

UPDATE dbo.diabetic_data_cleaned_v2
SET Total_Previous_Visits =
    ISNULL(number_inpatient, 0) +
    ISNULL(number_emergency, 0) +
    ISNULL(number_outpatient, 0);

--Validate the feature--
SELECT
    MIN(Total_Previous_Visits) AS Minimum_Visits,
    MAX(Total_Previous_Visits) AS Maximum_Visits,
    AVG(CAST(Total_Previous_Visits AS DECIMAL(10,2))) AS Average_Visits,
    SUM(
        CASE WHEN Total_Previous_Visits = 0 THEN 1 ELSE 0 END
    ) AS Zero_Visit_Encounters,
    COUNT(*) AS Total_Encounters
FROM dbo.diabetic_data_cleaned_v2;

--Calculate distribution--
SELECT
    Total_Previous_Visits,
    COUNT(*) AS Total_Encounters,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ()
        AS DECIMAL(10,2)
    ) AS Percentage
FROM dbo.diabetic_data_cleaned_v2
GROUP BY Total_Previous_Visits
ORDER BY Total_Previous_Visits;

--Compare previous visits with readmission--
SELECT
    CASE
        WHEN Total_Previous_Visits = 0 THEN '0 Visits'
        WHEN Total_Previous_Visits BETWEEN 1 AND 2 THEN '1-2 Visits'
        WHEN Total_Previous_Visits BETWEEN 3 AND 5 THEN '3-5 Visits'
        WHEN Total_Previous_Visits BETWEEN 6 AND 10 THEN '6-10 Visits'
        ELSE 'More than 10 Visits'
    END AS Previous_Visit_Category,

    COUNT(*) AS Total_Encounters,

    SUM(Readmission_30_Days) AS Readmitted_Encounters,

    CAST(
        SUM(Readmission_30_Days) * 100.0 / COUNT(*)
        AS DECIMAL(10,2)
    ) AS Readmission_Rate

FROM dbo.diabetic_data_cleaned_v2

GROUP BY
    CASE
        WHEN Total_Previous_Visits = 0 THEN '0 Visits'
        WHEN Total_Previous_Visits BETWEEN 1 AND 2 THEN '1-2 Visits'
        WHEN Total_Previous_Visits BETWEEN 3 AND 5 THEN '3-5 Visits'
        WHEN Total_Previous_Visits BETWEEN 6 AND 10 THEN '6-10 Visits'
        ELSE 'More than 10 Visits'
    END

ORDER BY
    CASE
        WHEN MIN(Total_Previous_Visits) = 0 THEN 1
        WHEN MIN(Total_Previous_Visits) BETWEEN 1 AND 2 THEN 2
        WHEN MIN(Total_Previous_Visits) BETWEEN 3 AND 5 THEN 3
        WHEN MIN(Total_Previous_Visits) BETWEEN 6 AND 10 THEN 4
        ELSE 5
    END;

--14.Previous Visit Utilization Category--
IF COL_LENGTH(
    'dbo.diabetic_data_cleaned_v2',
    'Previous_Visit_Utilization'
) IS NULL
BEGIN
    ALTER TABLE dbo.diabetic_data_cleaned_v2
    ADD Previous_Visit_Utilization VARCHAR(30);
END;
GO

UPDATE dbo.diabetic_data_cleaned_v2
SET Previous_Visit_Utilization =
    CASE
        WHEN Total_Previous_Visits = 0
            THEN 'No Utilization'

        WHEN Total_Previous_Visits BETWEEN 1 AND 2
            THEN 'Low Utilization'

        WHEN Total_Previous_Visits BETWEEN 3 AND 5
            THEN 'Moderate Utilization'

        WHEN Total_Previous_Visits BETWEEN 6 AND 10
            THEN 'High Utilization'

        ELSE 'Very High Utilization'
    END;
GO

--VALIDATE--
SELECT
    Previous_Visit_Utilization,
    COUNT(*) AS Total_Encounters,
    SUM(Readmission_30_Days) AS Readmitted_Encounters,
    CAST(
        SUM(Readmission_30_Days) * 100.0 / COUNT(*)
        AS DECIMAL(10,2)
    ) AS Readmission_Rate
FROM dbo.diabetic_data_cleaned_v2
GROUP BY Previous_Visit_Utilization
ORDER BY
    CASE Previous_Visit_Utilization
        WHEN 'No Utilization' THEN 1
        WHEN 'Low Utilization' THEN 2
        WHEN 'Moderate Utilization' THEN 3
        WHEN 'High Utilization' THEN 4
        ELSE 5
    END;

--15.Admission Type Analysis--

--Check admission type distribution--
SELECT
    admission_type_id,
    COUNT(*) AS Total_Encounters,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER()
        AS DECIMAL(10,2)
    ) AS Percentage
FROM dbo.diabetic_data_cleaned_v2
GROUP BY admission_type_id
ORDER BY admission_type_id;

--nalyse readmission rates--
SELECT
    admission_type_id,
    COUNT(*) AS Total_Encounters,
    SUM(Readmission_30_Days) AS Readmitted_Encounters,
    CAST(
        SUM(Readmission_30_Days) * 100.0 / COUNT(*)
        AS DECIMAL(10,2)
    ) AS Readmission_Rate
FROM dbo.diabetic_data_cleaned_v2
GROUP BY admission_type_id
ORDER BY admission_type_id;

--Create Admission_Type_Category--
IF COL_LENGTH(
    'dbo.diabetic_data_cleaned_v2',
    'Admission_Type_Category'
) IS NULL
BEGIN
    ALTER TABLE dbo.diabetic_data_cleaned_v2
    ADD Admission_Type_Category VARCHAR(30);
END;
GO

UPDATE dbo.diabetic_data_cleaned_v2
SET Admission_Type_Category =
    CASE
        WHEN admission_type_id = 1 THEN 'Emergency'
        WHEN admission_type_id = 2 THEN 'Urgent'
        WHEN admission_type_id = 3 THEN 'Elective'
        WHEN admission_type_id = 4 THEN 'Newborn'
        WHEN admission_type_id = 5 THEN 'Not Available'
        WHEN admission_type_id = 6 THEN 'Null Admission Type'
        WHEN admission_type_id = 7 THEN 'Trauma Center'
        WHEN admission_type_id = 8 THEN 'Not Mapped'
        ELSE 'Unknown'
    END;
GO

--Validate the new feature--
SELECT
    Admission_Type_Category,
    COUNT(*) AS Total_Encounters,
    SUM(Readmission_30_Days) AS Readmitted_Encounters,
    CAST(
        SUM(Readmission_30_Days) * 100.0 / COUNT(*)
        AS DECIMAL(10,2)
    ) AS Readmission_Rate
FROM dbo.diabetic_data_cleaned_v2
GROUP BY Admission_Type_Category
ORDER BY
    CASE Admission_Type_Category
        WHEN 'Emergency' THEN 1
        WHEN 'Urgent' THEN 2
        WHEN 'Elective' THEN 3
        WHEN 'Newborn' THEN 4
        WHEN 'Not Available' THEN 5
        WHEN 'Null Admission Type' THEN 6
        WHEN 'Trauma Center' THEN 7
        WHEN 'Not Mapped' THEN 8
        ELSE 9
    END;


--16.Discharge Disposition Analysis--

--Check discharge disposition distribution--
SELECT
    discharge_disposition_id,
    COUNT(*) AS Total_Encounters,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER()
        AS DECIMAL(10,2)
    ) AS Percentage
FROM dbo.diabetic_data_cleaned_v2
GROUP BY discharge_disposition_id
ORDER BY discharge_disposition_id;

--Analyse readmission rates--
SELECT
    discharge_disposition_id,
    COUNT(*) AS Total_Encounters,
    SUM(Readmission_30_Days) AS Readmitted_Encounters,
    CAST(
        SUM(Readmission_30_Days) * 100.0 / COUNT(*)
        AS DECIMAL(10,2)
    ) AS Readmission_Rate
FROM dbo.diabetic_data_cleaned_v2
GROUP BY discharge_disposition_id
ORDER BY discharge_disposition_id;

--Create Discharge_Disposition_Category--
IF COL_LENGTH(
    'dbo.diabetic_data_cleaned_v2',
    'Discharge_Disposition_Category'
) IS NULL
BEGIN
    ALTER TABLE dbo.diabetic_data_cleaned_v2
    ADD Discharge_Disposition_Category VARCHAR(60);
END;
GO

UPDATE dbo.diabetic_data_cleaned_v2
SET Discharge_Disposition_Category =
    CASE
        WHEN discharge_disposition_id = 1
            THEN 'Discharged to Home'

        WHEN discharge_disposition_id = 2
            THEN 'Short-Term Hospital'

        WHEN discharge_disposition_id = 3
            THEN 'Skilled Nursing Facility'

        WHEN discharge_disposition_id = 4
            THEN 'Intermediate Care Facility'

        WHEN discharge_disposition_id = 5
            THEN 'Other Institution'

        WHEN discharge_disposition_id = 6
            THEN 'Home Health Service'

        WHEN discharge_disposition_id = 7
            THEN 'Left Against Medical Advice'

        WHEN discharge_disposition_id = 8
            THEN 'Home IV Provider'

        WHEN discharge_disposition_id = 9
            THEN 'Admitted to Same Hospital'

        WHEN discharge_disposition_id = 10
            THEN 'Neonatal Discharge'

        WHEN discharge_disposition_id = 11
            THEN 'Expired'

        WHEN discharge_disposition_id = 12
            THEN 'Still Patient / Outpatient Return'

        WHEN discharge_disposition_id IN (13, 14)
            THEN 'Hospice'

        WHEN discharge_disposition_id IN (15, 16, 17, 18)
            THEN 'Other Transfer'

        WHEN discharge_disposition_id IN (19, 20)
            THEN 'Expired'

        WHEN discharge_disposition_id = 22
            THEN 'Rehabilitation Facility'

        WHEN discharge_disposition_id = 23
            THEN 'Long-Term Care Hospital'

        WHEN discharge_disposition_id = 24
            THEN 'Medicaid Nursing Facility'

        WHEN discharge_disposition_id = 25
            THEN 'Not Mapped'

        WHEN discharge_disposition_id = 27
            THEN 'Federal Healthcare Facility'

        WHEN discharge_disposition_id = 28
            THEN 'Rehabilitation Facility'

        ELSE 'Unknown'
    END;
GO

--VA;IDATE--
SELECT
    Discharge_Disposition_Category,
    COUNT(*) AS Total_Encounters,
    SUM(Readmission_30_Days) AS Readmitted_Encounters,
    CAST(
        SUM(Readmission_30_Days) * 100.0 / COUNT(*)
        AS DECIMAL(10,2)
    ) AS Readmission_Rate
FROM dbo.diabetic_data_cleaned_v2
GROUP BY Discharge_Disposition_Category
ORDER BY Total_Encounters DESC;

--17.Admission Source Analysis--
SELECT
    admission_source_id,
    COUNT(*) AS Total_Encounters,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER()
        AS DECIMAL(10,2)
    ) AS Percentage
FROM dbo.diabetic_data_cleaned_v2
GROUP BY admission_source_id
ORDER BY admission_source_id;

SELECT
    admission_source_id,
    COUNT(*) AS Total_Encounters,
    SUM(Readmission_30_Days) AS Readmitted_Encounters,
    CAST(
        SUM(Readmission_30_Days) * 100.0 / COUNT(*)
        AS DECIMAL(10,2)
    ) AS Readmission_Rate
FROM dbo.diabetic_data_cleaned_v2
GROUP BY admission_source_id
ORDER BY admission_source_id;

--ADMISSION SOURCE CATEGORY--
IF COL_LENGTH(
    'dbo.diabetic_data_cleaned_v2',
    'Admission_Source_Category'
) IS NULL
BEGIN
    ALTER TABLE dbo.diabetic_data_cleaned_v2
    ADD Admission_Source_Category VARCHAR(60);
END;
GO

UPDATE dbo.diabetic_data_cleaned_v2
SET Admission_Source_Category =
    CASE
        WHEN admission_source_id = 1
            THEN 'Physician Referral'

        WHEN admission_source_id = 2
            THEN 'Clinic Referral'

        WHEN admission_source_id = 3
            THEN 'HMO Referral'

        WHEN admission_source_id = 4
            THEN 'Hospital Transfer'

        WHEN admission_source_id = 5
            THEN 'Skilled Nursing Transfer'

        WHEN admission_source_id IN (6, 22)
            THEN 'Healthcare Facility Transfer'

        WHEN admission_source_id = 7
            THEN 'Emergency Room'

        WHEN admission_source_id = 8
            THEN 'Court / Law Enforcement'

        WHEN admission_source_id = 9
            THEN 'Not Available'

        WHEN admission_source_id = 10
            THEN 'Critical Access Hospital Transfer'

        WHEN admission_source_id IN (11, 13, 14)
            THEN 'Birth Related'

        WHEN admission_source_id IN (17, 20, 25)
            THEN 'Unknown / Not Mapped'

        ELSE 'Other'
    END;
GO

--VALIDATE--
SELECT
    Admission_Source_Category,
    COUNT(*) AS Total_Encounters,
    SUM(Readmission_30_Days) AS Readmitted_Encounters,
    CAST(
        SUM(Readmission_30_Days) * 100.0 / COUNT(*)
        AS DECIMAL(10,2)
    ) AS Readmission_Rate
FROM dbo.diabetic_data_cleaned_v2
GROUP BY Admission_Source_Category
ORDER BY Total_Encounters DESC;

--18.Hospital Stay and Previous Visits Analysis--

--Analyse hospital stay against previous visits--
SELECT
    Length_of_Stay_Category,
    Previous_Visit_Utilization,
    COUNT(*) AS Total_Encounters,
    SUM(Readmission_30_Days) AS Readmitted_Encounters,
    CAST(
        SUM(Readmission_30_Days) * 100.0 / COUNT(*)
        AS DECIMAL(10,2)
    ) AS Readmission_Rate
FROM dbo.diabetic_data_cleaned_v2
GROUP BY
    Length_of_Stay_Category,
    Previous_Visit_Utilization
ORDER BY
    CASE Length_of_Stay_Category
        WHEN 'Short Stay' THEN 1
        WHEN 'Moderate Stay' THEN 2
        WHEN 'Long Stay' THEN 3
        WHEN 'Very Long Stay' THEN 4
        ELSE 5
    END,
    CASE Previous_Visit_Utilization
        WHEN 'No Utilization' THEN 1
        WHEN 'Low Utilization' THEN 2
        WHEN 'Moderate Utilization' THEN 3
        WHEN 'High Utilization' THEN 4
        ELSE 5
    END;

--Overall readmission by hospital stay--
SELECT
    Length_of_Stay_Category,
    COUNT(*) AS Total_Encounters,
    SUM(Readmission_30_Days) AS Readmitted_Encounters,
    CAST(
        SUM(Readmission_30_Days) * 100.0 / COUNT(*)
        AS DECIMAL(10,2)
    ) AS Readmission_Rate
FROM dbo.diabetic_data_cleaned_v2
GROUP BY Length_of_Stay_Category
ORDER BY
    CASE Length_of_Stay_Category
        WHEN 'Short Stay' THEN 1
        WHEN 'Moderate Stay' THEN 2
        WHEN 'Long Stay' THEN 3
        WHEN 'Very Long Stay' THEN 4
        ELSE 5
    END;

--19.Diabetes Medication Change Analysis--
SELECT
    change,
    COUNT(*) AS Total_Encounters,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER()
        AS DECIMAL(10,2)
    ) AS Percentage
FROM dbo.diabetic_data_cleaned_v2
GROUP BY change
ORDER BY change;

SELECT
    change,
    COUNT(*) AS Total_Encounters,
    SUM(Readmission_30_Days) AS Readmitted_Encounters,
    CAST(
        SUM(Readmission_30_Days) * 100.0 / COUNT(*)
        AS DECIMAL(10,2)
    ) AS Readmission_Rate
FROM dbo.diabetic_data_cleaned_v2
GROUP BY change
ORDER BY change;

SELECT
    diabetesMed,
    COUNT(*) AS Total_Encounters,
    SUM(Readmission_30_Days) AS Readmitted_Encounters,
    CAST(
        SUM(Readmission_30_Days) * 100.0 / COUNT(*)
        AS DECIMAL(10,2)
    ) AS Readmission_Rate
FROM dbo.diabetic_data_cleaned_v2
GROUP BY diabetesMed
ORDER BY diabetesMed;

--20.Insulin Treatment Analysis--

--Insulin distribution--
SELECT
    insulin,
    COUNT(*) AS Total_Encounters,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER()
        AS DECIMAL(10,2)
    ) AS Percentage
FROM dbo.diabetic_data_cleaned_v2
GROUP BY insulin
ORDER BY insulin;

--Readmission by insulin treatment--
SELECT
    insulin,
    COUNT(*) AS Total_Encounters,
    SUM(Readmission_30_Days) AS Readmitted_Encounters,
    CAST(
        SUM(Readmission_30_Days) * 100.0 / COUNT(*)
        AS DECIMAL(10,2)
    ) AS Readmission_Rate
FROM dbo.diabetic_data_cleaned_v2
GROUP BY insulin
ORDER BY insulin;

--Analyse insulin treatment against medication change
SELECT
    insulin,
    change,
    COUNT(*) AS Total_Encounters,
    SUM(Readmission_30_Days) AS Readmitted_Encounters,
    CAST(
        SUM(Readmission_30_Days) * 100.0 / COUNT(*)
        AS DECIMAL(10,2)
    ) AS Readmission_Rate
FROM dbo.diabetic_data_cleaned_v2
GROUP BY insulin, change
ORDER BY insulin, change;

--21.HbA1c and Glucose Analysis--

--HbA1c distribution--
SELECT
    A1Cresult,
    COUNT(*) AS Total_Encounters,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER()
        AS DECIMAL(10,2)
    ) AS Percentage
FROM dbo.diabetic_data_cleaned_v2
GROUP BY A1Cresult
ORDER BY A1Cresult;

--Readmission by HbA1c result--
SELECT
    A1Cresult,
    COUNT(*) AS Total_Encounters,
    SUM(Readmission_30_Days) AS Readmitted_Encounters,
    CAST(
        SUM(Readmission_30_Days) * 100.0 / COUNT(*)
        AS DECIMAL(10,2)
    ) AS Readmission_Rate
FROM dbo.diabetic_data_cleaned_v2
GROUP BY A1Cresult
ORDER BY A1Cresult;

--Glucose serum distribution--
SELECT
    max_glu_serum,
    COUNT(*) AS Total_Encounters,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER()
        AS DECIMAL(10,2)
    ) AS Percentage
FROM dbo.diabetic_data_cleaned_v2
GROUP BY max_glu_serum
ORDER BY max_glu_serum;

--Readmission by glucose serum result--
SELECT
    max_glu_serum,
    COUNT(*) AS Total_Encounters,
    SUM(Readmission_30_Days) AS Readmitted_Encounters,
    CAST(
        SUM(Readmission_30_Days) * 100.0 / COUNT(*)
        AS DECIMAL(10,2)
    ) AS Readmission_Rate
FROM dbo.diabetic_data_cleaned_v2
GROUP BY max_glu_serum
ORDER BY max_glu_serum;

--Feature A: HbA1c_Measurement_Status--
IF COL_LENGTH(
    'dbo.diabetic_data_cleaned_v2',
    'HbA1c_Measurement_Status'
) IS NULL
BEGIN
    ALTER TABLE dbo.diabetic_data_cleaned_v2
    ADD HbA1c_Measurement_Status VARCHAR(20);
END;
GO

UPDATE dbo.diabetic_data_cleaned_v2
SET HbA1c_Measurement_Status =
    CASE
        WHEN A1Cresult = 'Not Measured'
            THEN 'Not Measured'
        ELSE 'Measured'
    END;
GO

SELECT
    HbA1c_Measurement_Status,
    COUNT(*) AS Total_Encounters,
    SUM(Readmission_30_Days) AS Readmitted_Encounters,
    CAST(
        SUM(Readmission_30_Days) * 100.0 / COUNT(*)
        AS DECIMAL(10,2)
    ) AS Readmission_Rate
FROM dbo.diabetic_data_cleaned_v2
GROUP BY HbA1c_Measurement_Status;

--Feature B: Glucose_Measurement_Status--
IF COL_LENGTH(
    'dbo.diabetic_data_cleaned_v2',
    'Glucose_Measurement_Status'
) IS NULL
BEGIN
    ALTER TABLE dbo.diabetic_data_cleaned_v2
    ADD Glucose_Measurement_Status VARCHAR(20);
END;
GO

UPDATE dbo.diabetic_data_cleaned_v2
SET Glucose_Measurement_Status =
    CASE
        WHEN max_glu_serum = 'Not Measured'
            THEN 'Not Measured'
        ELSE 'Measured'
    END;
GO

SELECT
    Glucose_Measurement_Status,
    COUNT(*) AS Total_Encounters,
    SUM(Readmission_30_Days) AS Readmitted_Encounters,
    CAST(
        SUM(Readmission_30_Days) * 100.0 / COUNT(*)
        AS DECIMAL(10,2)
    ) AS Readmission_Rate
FROM dbo.diabetic_data_cleaned_v2
GROUP BY Glucose_Measurement_Status;

--22.Final Feature Validation--

--Check total records and columns--
SELECT
    COUNT(*) AS Total_Encounters
FROM dbo.diabetic_data_cleaned_v2;

--Check the column count:--
SELECT
    COUNT(*) AS Total_Columns
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'diabetic_data_cleaned_v2'
AND TABLE_SCHEMA = 'dbo';

--Check duplicate encounters--
SELECT
    COUNT(*) AS Duplicate_Encounter_Count
FROM (
    SELECT encounter_id
    FROM dbo.diabetic_data_cleaned_v2
    GROUP BY encounter_id
    HAVING COUNT(*) > 1
) AS DuplicateRecords;

--Validate target distribution--
SELECT
    Readmission_30_Days,
    COUNT(*) AS Total_Encounters,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER()
        AS DECIMAL(10,2)
    ) AS Percentage
FROM dbo.diabetic_data_cleaned_v2
GROUP BY Readmission_30_Days
ORDER BY Readmission_30_Days;

--Validate newly engineered features--
SELECT
    COUNT(*) AS Total_Records,
    SUM(CASE WHEN Age_Group IS NULL THEN 1 ELSE 0 END)
        AS Missing_Age_Group,
    SUM(CASE WHEN Medication_Burden IS NULL THEN 1 ELSE 0 END)
        AS Missing_Medication_Burden,
    SUM(CASE WHEN Length_of_Stay_Category IS NULL THEN 1 ELSE 0 END)
        AS Missing_Length_of_Stay,
    SUM(CASE WHEN Previous_Visit_Utilization IS NULL THEN 1 ELSE 0 END)
        AS Missing_Previous_Visit_Utilization,
    SUM(CASE WHEN Admission_Type_Category IS NULL THEN 1 ELSE 0 END)
        AS Missing_Admission_Type,
    SUM(CASE WHEN Discharge_Disposition_Category IS NULL THEN 1 ELSE 0 END)
        AS Missing_Discharge_Disposition,
    SUM(CASE WHEN Admission_Source_Category IS NULL THEN 1 ELSE 0 END)
        AS Missing_Admission_Source,
    SUM(CASE WHEN HbA1c_Measurement_Status IS NULL THEN 1 ELSE 0 END)
        AS Missing_HbA1c_Status,
    SUM(CASE WHEN Glucose_Measurement_Status IS NULL THEN 1 ELSE 0 END)
        AS Missing_Glucose_Status
FROM dbo.diabetic_data_cleaned_v2;

--Check target consistency--
SELECT
    COUNT(*) AS Total_Encounters,
    SUM(
        CASE
            WHEN readmitted = '<30'
                 AND Readmission_30_Days = 1 THEN 0

            WHEN readmitted IN ('>30', 'NO')
                 AND Readmission_30_Days = 0 THEN 0

            ELSE 1
        END
    ) AS Target_Mismatches
FROM dbo.diabetic_data_cleaned_v2;






