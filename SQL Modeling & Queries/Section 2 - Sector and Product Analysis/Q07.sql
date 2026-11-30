USE EGYPT_Foreign_Trade_DB
GO
-- Q7: Standalone query. This file returns one result set.

/* ---------------------------------------------------------------------
   Q7 - Top 10 Imported Products with Locally Available Raw Materials
   Uses the import analysis structure with an additional Local_Raw_Material filter.
   --------------------------------------------------------------------- */
SELECT TOP 10
    p.Product_ID,
    p.Product_Name,
    p.Sector,
    ROUND(SUM(f.Total_Value_USD) / 1000000.0, 2) AS Import_Value_M_USD
FROM dbo.Fact_Trade_Transactions AS f
JOIN dbo.Dim_Products AS p ON p.Product_ID = f.Product_ID
WHERE f.Trade_Flow = 'Import'
  AND p.Local_Raw_Material = 'Yes'
GROUP BY p.Product_ID, p.Product_Name, p.Sector
ORDER BY Import_Value_M_USD DESC;
