USE EGYPT_Foreign_Trade_DB
GO
-- Q6: Standalone query. This file returns one result set.

/* ---------------------------------------------------------------------
   Q6 - Top 2 Import Sectors
   --------------------------------------------------------------------- */
SELECT TOP 2
    p.Sector,
    ROUND(SUM(f.Total_Value_USD) / 1000000.0, 2) AS Import_Value_M_USD
FROM dbo.Fact_Trade_Transactions AS f
JOIN dbo.Dim_Products AS p ON p.Product_ID = f.Product_ID
WHERE f.Trade_Flow = 'Import'
GROUP BY p.Sector
ORDER BY Import_Value_M_USD DESC;
