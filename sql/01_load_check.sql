-- RetailCohort database
-- Checks that both yearly CSV files loaded fully into SQL Server.
-- Tables online_retail_09_10 and online_retail_10_11 were imported
-- with SSMS Tasks > Import Flat File (all columns nvarchar(255), Allow Nulls).

-- counts the rows in each table to confirm both loaded fully
SELECT 'file_09_10' AS source, COUNT(*) AS total_rows FROM dbo.online_retail_09_10
UNION ALL
SELECT 'file_10_11', COUNT(*) FROM dbo.online_retail_10_11;
-- expected: 525,461 and 541,910

-- shows the first 10 rows so we can see the column names and date format
SELECT TOP 10 * FROM dbo.online_retail_10_11;
