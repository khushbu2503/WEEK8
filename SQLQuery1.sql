--Step1:Create a Database
-- You can create a new database or use an existing one
CREATE DATABASE TimeDimensionDB;
GO

USE TimeDimensionDB;
GO

--Step2:Create the TimeDimension Table
CREATE TABLE TimeDimension (
    [Date] DATE PRIMARY KEY,
    CalendarDay INT,
    CalendarWeek INT,
    CalendarMonth INT,
    CalendarQuarter INT,
    CalendarYear INT,
    DayNameFull VARCHAR(10),
    DayNameShort VARCHAR(3),
    DayNumberOfWeek INT,
    DayNumberOfYear INT,
    DaySuffix VARCHAR(5),
    FiscalWeek INT,
    FiscalPeriod INT,
    FiscalQuarter VARCHAR(10),
    FiscalYear INT,
    FiscalYearPeriod VARCHAR(10)
);
GO

--Step3:Create the Stored Procedure
-- Make sure you're in a new query window or batch (no statements before this)
CREATE OR ALTER PROCEDURE PopulateTimeDimension @InputDate DATE
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @StartDate DATE = DATEFROMPARTS(YEAR(@InputDate), 1, 1);
    DECLARE @EndDate DATE = DATEFROMPARTS(YEAR(@InputDate), 12, 31);

    -- Recursive CTE to generate date range
    WITH DateSequence AS (
        SELECT @StartDate AS DateValue
        UNION ALL
        SELECT DATEADD(DAY, 1, DateValue)
        FROM DateSequence
        WHERE DateValue < @EndDate
    )
    INSERT INTO TimeDimension (
        [Date], CalendarDay, CalendarWeek, CalendarMonth, CalendarQuarter, CalendarYear,
        DayNameFull, DayNameShort, DayNumberOfWeek, DayNumberOfYear, DaySuffix,
        FiscalWeek, FiscalPeriod, FiscalQuarter, FiscalYear, FiscalYearPeriod
    )
    SELECT 
        DateValue,
        DAY(DateValue),
        DATEPART(WEEK, DateValue),
        MONTH(DateValue),
        DATEPART(QUARTER, DateValue),
        YEAR(DateValue),
        DATENAME(WEEKDAY, DateValue),
        LEFT(DATENAME(WEEKDAY, DateValue), 3),
        DATEPART(WEEKDAY, DateValue),
        DATEPART(DAYOFYEAR, DateValue),
        CAST(DAY(DateValue) AS VARCHAR) + 
            CASE 
                WHEN DAY(DateValue) IN (1, 21, 31) THEN 'st'
                WHEN DAY(DateValue) IN (2, 22) THEN 'nd'
                WHEN DAY(DateValue) IN (3, 23) THEN 'rd'
                ELSE 'th'
            END,
        DATEPART(WEEK, DateValue),
        MONTH(DateValue),
        NULL, -- Customize if needed
        YEAR(DateValue),
        CAST(YEAR(DateValue) AS VARCHAR) + RIGHT('0' + CAST(DATEPART(WEEK, DateValue) AS VARCHAR), 2)
    FROM DateSequence
    OPTION (MAXRECURSION 366); -- This MUST be directly after the SELECT

END;
GO

--Step4: Execute the Procedure
EXEC PopulateTimeDimension '2020-07-14';

--Step5: Verify the Output
SELECT * FROM TimeDimension ORDER BY [Date];