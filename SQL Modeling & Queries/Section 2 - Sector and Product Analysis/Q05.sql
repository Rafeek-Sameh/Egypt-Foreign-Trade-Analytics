USE EGYPT_Foreign_Trade_DB
GO
-- Q5: Standalone query. This file returns one result set.

/* ---------------------------------------------------------------------
   Q5 - Top 2 Export Sectors
   --------------------------------------------------------------------- */
SELECT TOP 2
    p.Sector,
    ROUND(SUM(f.Total_Value_USD) / 1000000.0, 2) AS Export_Value_M_USD
FROM dbo.Fact_Trade_Transactions AS f
JOIN dbo.Dim_Products AS p ON p.Product_ID = f.Product_ID
WHERE f.Trade_Flow = 'Export'
GROUP BY p.Sector
ORDER BY Export_Value_M_USD DESC;
