USE EGYPT_Foreign_Trade_DB
GO
-- Q2: Standalone query. This file returns one result set.

/* ---------------------------------------------------------------------
   Q2 - Top 10 Import Source Countries
   Same structure as Q1, with 'Import' replacing 'Export'.
   --------------------------------------------------------------------- */
SELECT TOP 10
    c.Partner_Country,
    ROUND(SUM(f.Total_Value_USD) / 1000000.0, 2) AS Import_Value_M_USD
FROM dbo.Fact_Trade_Transactions AS f
JOIN dbo.Dim_Countries AS c ON c.Country_ID = f.Country_ID
WHERE f.Trade_Flow = 'Import'
GROUP BY c.Partner_Country
ORDER BY Import_Value_M_USD DESC;
