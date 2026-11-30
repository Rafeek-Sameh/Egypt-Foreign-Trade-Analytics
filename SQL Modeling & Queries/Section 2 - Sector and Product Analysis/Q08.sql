USE EGYPT_Foreign_Trade_DB
GO
-- Q8: Standalone query. This file returns one result set.

/* ---------------------------------------------------------------------
   Q8 - Top 10 Products with the Largest Trade Deficits
   Step 1: Calculate imports and exports for each product in one row using CASE.
   Step 2: Calculate the deficit and sort the results in descending order.
   --------------------------------------------------------------------- */
WITH step1 AS (
    SELECT
        p.Product_ID,
        p.Product_Name,
        SUM(CASE WHEN f.Trade_Flow = 'Import' THEN f.Total_Value_USD ELSE 0 END) AS Imports,
        SUM(CASE WHEN f.Trade_Flow = 'Export' THEN f.Total_Value_USD ELSE 0 END) AS Exports
    FROM dbo.Fact_Trade_Transactions AS f
    JOIN dbo.Dim_Products AS p ON p.Product_ID = f.Product_ID
    GROUP BY p.Product_ID, p.Product_Name
)
SELECT TOP 10
    Product_ID,
    Product_Name,
    ROUND(Imports / 1000000.0, 2)             AS Imports_M_USD,
    ROUND(Exports / 1000000.0, 2)             AS Exports_M_USD,
    ROUND((Imports - Exports) / 1000000.0, 2) AS Deficit_M_USD
FROM step1
WHERE Imports > Exports
ORDER BY Imports - Exports DESC;
