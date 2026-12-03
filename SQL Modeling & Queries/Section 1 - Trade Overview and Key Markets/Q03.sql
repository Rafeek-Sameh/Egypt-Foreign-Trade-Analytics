USE EGYPT_Foreign_Trade_DB
GO
-- Q3: Standalone query. This file returns one result set.

/* ---------------------------------------------------------------------
   Q3 - Top 10 Exported Products Across the Top 10 Export Markets
   The IN subquery uses the Q1 logic and returns only the Country_ID values.
   --------------------------------------------------------------------- */
SELECT TOP 10
    p.Product_ID,
    p.Product_Name,
    p.Sector,
    FORMAT(ROUND(SUM(f.Total_Value_USD), 0), 'N0', 'en-US') AS Export_Value_USD
FROM dbo.Fact_Trade_Transactions AS f
JOIN dbo.Dim_Products AS p
    ON p.Product_ID = f.Product_ID
WHERE f.Trade_Flow = 'Export'
  AND f.Country_ID IN (
        SELECT TOP 10 Country_ID
        FROM dbo.Fact_Trade_Transactions
        WHERE Trade_Flow = 'Export'
        GROUP BY Country_ID
        ORDER BY SUM(Total_Value_USD) DESC
      )
GROUP BY
    p.Product_ID,
    p.Product_Name,
    p.Sector
ORDER BY
    SUM(f.Total_Value_USD) DESC;
