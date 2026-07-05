-- ============================================================
-- DataCo Supply Chain - Populate DimDate
-- Database: DWBI_DW
--
-- Generates dates from 2015-01-01 to 2030-12-31
-- covering the full DataCoSupplyChainDataset range
-- (order dates: 2015-01-01 to 2018-01-31)
-- Extended to 2030 to accommodate future data
--
-- Run this ONCE after DW_CreateTables.sql
-- ============================================================

USE DWBI_DW;
GO



DECLARE @StartDate DATE = '2015-01-01';
DECLARE @EndDate   DATE = '2030-12-31';
DECLARE @Date      DATE = @StartDate;

WHILE @Date <= @EndDate
BEGIN
    INSERT INTO dbo.DimDate (
        DateKey, FullDate, [Year], [Quarter], [Month], MonthName,
        [Day], [DayName], [DayOfWeek], WeekOfYear, IsWeekend
    )
    VALUES (
        CONVERT(INT, FORMAT(@Date, 'yyyyMMdd')),
        @Date,
        YEAR(@Date),
        DATEPART(QUARTER, @Date),
        MONTH(@Date),
        DATENAME(MONTH, @Date),
        DAY(@Date),
        DATENAME(WEEKDAY, @Date),
        DATEPART(WEEKDAY, @Date),
        DATEPART(WEEK, @Date),
        CASE WHEN DATEPART(WEEKDAY, @Date) IN (1, 7) THEN 1 ELSE 0 END
    );

    SET @Date = DATEADD(DAY, 1, @Date);
END;
GO

SELECT
    MIN(FullDate) AS FirstDate,
    MAX(FullDate) AS LastDate,
    COUNT(*)      AS TotalDays
FROM dbo.DimDate;
GO

PRINT 'DimDate populated successfully.';
GO
