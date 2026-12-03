USE EGYPT_Foreign_Trade_DB
GO
-- Q11: Standalone query. This file returns one result set.

/* ---------------------------------------------------------------------
   Q11 - Trade Agreements: Country Count, Country Names, Exports, and Imports
   Step 1 (names): Count the countries and combine their names for each agreement
                    using STRING_AGG.
   Step 2 (trade): Calculate exports and imports for each agreement.
   Finally, join the two result sets.
   --------------------------------------------------------------------- */
WITH names AS (
    SELECT
        Trade_Agreement,
        COUNT(*) AS Countries_Count,
        STRING_AGG(Partner_Country, ', ') AS Countries
    FROM dbo.Dim_Countries
    GROUP BY Trade_Agreement
),
trade AS (
    SELECT
        c.Trade_Agreement,
        SUM(CASE
            WHEN f.Trade_Flow = 'Export'
            THEN f.Total_Value_USD ELSE 0
        END) AS Exports,
        SUM(CASE
            WHEN f.Trade_Flow = 'Import'
            THEN f.Total_Value_USD ELSE 0
        END) AS Imports
    FROM dbo.Fact_Trade_Transactions AS f
    JOIN dbo.Dim_Countries AS c
        ON c.Country_ID = f.Country_ID
    GROUP BY c.Trade_Agreement
)
SELECT
    n.Trade_Agreement,
    n.Countries_Count,
    n.Countries,
    FORMAT(ROUND(t.Exports, 0), 'N0', 'en-US') AS Exports_USD,
    FORMAT(ROUND(t.Imports, 0), 'N0', 'en-US') AS Imports_USD
FROM names AS n
LEFT JOIN trade AS t
    ON t.Trade_Agreement = n.Trade_Agreement
ORDER BY
    t.Exports + t.Imports DESC;
