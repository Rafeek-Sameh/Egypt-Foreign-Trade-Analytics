USE EGYPT_Foreign_Trade_DB
GO
-- Q10: Standalone query. This file returns one result set.

/* ---------------------------------------------------------------------
   Q10 - Top 10 Local Manufacturing Opportunities
   Scoring formula (the weights can be adjusted):
     Opportunity_Score = Import Value (M USD)
                         x Import_Substitution_Score
                         x Priority Weight (High=3, Medium=2, Other=1)
                         x Golden License Weight (Yes=2, Other=1)
   --------------------------------------------------------------------- */
WITH step1 AS (
    SELECT
        p.Product_ID,
        p.Product_Name,
        p.Localization_Priority,
        o.Import_Substitution_Score,
        o.Golden_License_Eligible,
        SUM(f.Total_Value_USD) / 1000000.0 AS Import_M_USD
    FROM dbo.Fact_Trade_Transactions AS f
    JOIN dbo.Dim_Products AS p ON p.Product_ID = f.Product_ID
    JOIN dbo.Dim_Industrial_Opportunity AS o ON o.Product_ID = f.Product_ID
    WHERE f.Trade_Flow = 'Import'
    GROUP BY p.Product_ID, p.Product_Name, p.Localization_Priority,
             o.Import_Substitution_Score, o.Golden_License_Eligible
)
SELECT TOP 10
    Product_ID,
    Product_Name,
    ROUND(Import_M_USD, 2) AS Import_M_USD,
    Import_Substitution_Score,
    Localization_Priority,
    Golden_License_Eligible,
    ROUND(
        Import_M_USD
        * Import_Substitution_Score
        * CASE WHEN Localization_Priority LIKE '%High%' THEN 3
               WHEN Localization_Priority LIKE '%Med%'  THEN 2
               ELSE 1 END
        * CASE WHEN Golden_License_Eligible = 'Yes' THEN 2 ELSE 1 END
    , 0) AS Opportunity_Score
FROM step1
ORDER BY Opportunity_Score DESC;
