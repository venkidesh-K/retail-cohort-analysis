-- RetailCohort database
-- Builds one clean sales table from both raw files.

-- joins both files into one table, fixes data types
-- and removes cancelled orders (invoice starts with C), blank customers,
-- and zero or negative quantity or price
SELECT
    InvoiceNo,
    StockCode,
    Description,
    TRY_CONVERT(int, Quantity) AS Quantity,
    TRY_CONVERT(datetime, InvoiceDate, 101) AS InvoiceDate,
    TRY_CONVERT(decimal(10,2), UnitPrice) AS UnitPrice,
    CustomerID,
    Country
INTO dbo.retail_clean
FROM (
    SELECT * FROM dbo.online_retail_09_10
    UNION ALL
    SELECT * FROM dbo.online_retail_10_11
) AS all_sales
WHERE InvoiceNo NOT LIKE 'C%'
  AND CustomerID IS NOT NULL
  AND TRY_CONVERT(int, Quantity) > 0
  AND TRY_CONVERT(decimal(10,2), UnitPrice) > 0;
-- result: 805,531 clean rows out of 1,067,371 raw rows

-- checks the dates: first date, last date, and how many failed to convert (should be 0)
SELECT
    MIN(InvoiceDate) AS first_date,
    MAX(InvoiceDate) AS last_date,
    SUM(CASE WHEN InvoiceDate IS NULL THEN 1 ELSE 0 END) AS bad_dates,
    COUNT(DISTINCT CustomerID) AS customers
FROM dbo.retail_clean;
-- result: 2009-12-01 to 2011-12-09, 0 bad dates, 5,878 customers
