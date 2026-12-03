USE EGYPT_Foreign_Trade_DB
GO
-- Q8: Standalone query. This file returns one result set.

/* ---------------------------------------------------------------------
   Q8 - Top 10 Products with the Largest Trade Deficits
   Step 1: Calculate imports and exports for each product in one row using CASE.
   Step 2: Calculate the deficit and sort the results in descending order.
   --------------------------------------------------------------------- */
WITH Trade_Summary AS
(
    SELECT
        p.Product_ID,
        p.Product_Name,

        SUM(CASE
            WHEN f.Trade_Flow = 'Import'
            THEN f.Total_Value_USD ELSE 0
        END) AS Imports_USD,

        SUM(CASE
            WHEN f.Trade_Flow = 'Export'
            THEN f.Total_Value_USD ELSE 0
        END) AS Exports_USD

    FROM dbo.Fact_Trade_Transactions f
    JOIN dbo.Dim_Products p
        ON f.Product_ID = p.Product_ID

    GROUP BY
        p.Product_ID,
        p.Product_Name
)

SELECT
    Product_ID,
    Product_Name,
    FORMAT(ROUND(Imports_USD, 0), 'N0', 'en-US') AS Imports_USD,
    FORMAT(ROUND(Exports_USD, 0), 'N0', 'en-US') AS Exports_USD,
    FORMAT(
        ROUND(Imports_USD, 0) - ROUND(Exports_USD, 0),
        'N0',
        'en-US'
    ) AS Deficit_USD

FROM Trade_Summary;