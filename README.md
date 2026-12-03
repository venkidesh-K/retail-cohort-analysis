# Customer retention cohort analysis

Of the customers who first bought in a given month, how many come back in the following months?

I built this as a learning project with SQL Server Express (SSMS) and Power BI Desktop, using the public Online Retail II dataset (a UK online gift shop's sales from December 2009 to December 2011).

## What I did

1. **SQL Server:** imported the two yearly CSV files as raw text (1,067,371 rows), then built one clean table of 805,531 rows, removing cancelled orders, rows without a customer, and zero or negative quantities and prices.
2. **SQL Server:** wrote a cohort retention query with CTEs and a window function and saved it as the view `cohort_retention`.
3. **Power BI:** loaded the view and built a two-page report: a cohort retention heatmap and an average retention line chart.

## The rules

- **Cohort:** all customers whose first observed purchase falls in the same calendar month.
- **months_since_first:** how many months after the cohort month a purchase happened. Month 0 is the starting month itself.
- **Retention %:** customers who bought in that month, divided by the cohort's starting size.

## Results

- 5,878 customers between December 2009 and December 9, 2011.
- About **21 to 22%** of a cohort buys again in the first month after joining.
- Retention falls to about **15% by month 10**, so most repeat buying happens early.
- Retention is fairly stable across cohorts. There is no single clearly "better" month of customers once you compare cohorts at the same month offsets.
- Months 18 to 24 on the line chart bounce up, but only the oldest cohorts have data there, so those points are shaky and should not be read as a recovery.

![Cohort retention heatmap](https://github.com/user-attachments/assets/6a19ccdb-ef34-44b4-b1ec-b6e6a6ccf133)

![Average retention by months since first purchase](https://github.com/user-attachments/assets/de34de82-5a75-4614-99ad-59fd1504f441)

## Repository contents

| Path | What it is |
| --- | --- |
| `sql/01_load_check.sql` | Row counts and a sample of the raw imported tables |
| `sql/02_clean_data.sql` | Builds the clean `retail_clean` table and checks the dates |
| `sql/03_cohort_retention.sql` | Cohort counts query and the `cohort_retention` view |

The Power BI file itself is not included; the two report pages are shown above.

## Limits

- A cohort is the month of the first *observed* purchase. The data starts in December 2009, so that month's cohort also contains customers who were already shopping before, and it is not comparable to later cohorts.
- The data ends on December 9, 2011. Blank cells on the right of the heatmap are months that had not happened yet, not true zero-return months.
- Cancelled orders and returns were removed, so retention reflects buying customers only.
- The line chart averages the cohort percentages without weighting by cohort size.
- Descriptive analysis only. No prediction or machine learning, and 2009 to 2011 sales do not describe current customer behavior.

## Data

The data is not included in this repository. Download "Online Retail II" from Kaggle: https://www.kaggle.com/datasets/jillwang87/online-retail-ii (original: UCI Machine Learning Repository, https://archive.ics.uci.edu/dataset/502/online+retail+ii).
