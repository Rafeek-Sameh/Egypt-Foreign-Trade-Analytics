USE EGYPT_Foreign_Trade_DB
GO
-- Q2: Standalone query. This file returns one result set.

/* ---------------------------------------------------------------------
   Q2 - Top 10 Import Source Countries
   Same structure as Q1, with 'Import' replacing 'Export'.
   --------------------------------------------------------------------- */
SELECT TOP 10
    c.Partner_Country,
    FORMAT(ROUND(SUM(f.Total_Value_USD), 0), 'N0', 'en-US') AS Import_Value_USD
FROM dbo.Fact_Trade_Transactions AS f
JOIN dbo.Dim_Countries AS c
    ON c.Country_ID = f.Country_ID
WHERE f.Trade_Flow = 'Import'
GROUP BY c.Partner_Country
ORDER BY SUM(f.Total_Value_USD) DESC;
