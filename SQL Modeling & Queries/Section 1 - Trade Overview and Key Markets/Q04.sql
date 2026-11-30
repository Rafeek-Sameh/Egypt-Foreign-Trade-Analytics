USE EGYPT_Foreign_Trade_DB
GO
-- Q4: Standalone query. This file returns one result set.

/* ---------------------------------------------------------------------
   Q4 - Top 10 Imported Products Across the Top 10 Import Sources
   --------------------------------------------------------------------- */
SELECT TOP 10
    p.Product_ID,
    p.Product_Name,
    p.Sector,
    ROUND(SUM(f.Total_Value_USD) / 1000000.0, 2) AS Import_Value_M_USD
FROM dbo.Fact_Trade_Transactions AS f
JOIN dbo.Dim_Products AS p ON p.Product_ID = f.Product_ID
WHERE f.Trade_Flow = 'Import'
  AND f.Country_ID IN (
        SELECT TOP 10 Country_ID
        FROM dbo.Fact_Trade_Transactions
        WHERE Trade_Flow = 'Import'
        GROUP BY Country_ID
        ORDER BY SUM(Total_Value_USD) DESC
      )
GROUP BY p.Product_ID, p.Product_Name, p.Sector
ORDER BY Import_Value_M_USD DESC;
