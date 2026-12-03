-- RetailCohort database
-- Cohort retention: of the customers first seen in a given month,
-- how many bought again in each following month?

-- step A: for each customer, find the month of their first purchase (their cohort)
WITH first_purchase AS (
    SELECT CustomerID,
           DATEFROMPARTS(YEAR(MIN(InvoiceDate)), MONTH(MIN(InvoiceDate)), 1) AS cohort_month
    FROM dbo.retail_clean
    GROUP BY CustomerID
),
-- step B: list each month in which a customer bought something,
-- and how many months after their first purchase it was
activity AS (
    SELECT DISTINCT c.CustomerID,
           f.cohort_month,
           DATEDIFF(MONTH, f.cohort_month, c.InvoiceDate) AS months_since_first
    FROM dbo.retail_clean c
    JOIN first_purchase f ON f.CustomerID = c.CustomerID
)
-- step C: count customers per cohort and per month number
SELECT cohort_month,
       months_since_first,
       COUNT(DISTINCT CustomerID) AS customers
FROM activity
GROUP BY cohort_month, months_since_first
ORDER BY cohort_month, months_since_first;
GO

-- saves the cohort result as a view with a retention percentage
-- (the Power BI report reads this view)
CREATE VIEW dbo.cohort_retention AS
WITH first_purchase AS (
    SELECT CustomerID,
           DATEFROMPARTS(YEAR(MIN(InvoiceDate)), MONTH(MIN(InvoiceDate)), 1) AS cohort_month
    FROM dbo.retail_clean
    GROUP BY CustomerID
),
activity AS (
    SELECT DISTINCT c.CustomerID,
           f.cohort_month,
           DATEDIFF(MONTH, f.cohort_month, c.InvoiceDate) AS months_since_first
    FROM dbo.retail_clean c
    JOIN first_purchase f ON f.CustomerID = c.CustomerID
),
counts AS (
    SELECT cohort_month, months_since_first, COUNT(DISTINCT CustomerID) AS customers
    FROM activity
    GROUP BY cohort_month, months_since_first
)
-- divides each month's customers by the cohort's starting size
SELECT cohort_month,
       months_since_first,
       customers,
       CAST(100.0 * customers /
            FIRST_VALUE(customers) OVER (PARTITION BY cohort_month ORDER BY months_since_first)
            AS decimal(5,1)) AS retention_pct
FROM counts;
GO

SELECT * FROM dbo.cohort_retention ORDER BY cohort_month, months_since_first;
