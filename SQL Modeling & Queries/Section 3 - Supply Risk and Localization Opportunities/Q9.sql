USE EGYPT_Foreign_Trade_DB
GO

WITH step1 AS (
    SELECT
        p.Product_ID,
        p.Product_Name,
        p.Localization_Priority,
        o.Import_Substitution_Score,
        o.Golden_License_Eligible,
        SUM(f.Total_Value_USD) AS Import_USD
    FROM dbo.Fact_Trade_Transactions AS f
    JOIN dbo.Dim_Products AS p
        ON p.Product_ID = f.Product_ID
    JOIN dbo.Dim_Industrial_Opportunity AS o
        ON o.Product_ID = f.Product_ID
    WHERE f.Trade_Flow = 'Import'
    GROUP BY
        p.Product_ID,
        p.Product_Name,
        p.Localization_Priority,
        o.Import_Substitution_Score,
        o.Golden_License_Eligible
),
step2 AS (
    SELECT
        *,
        MAX(Import_USD) OVER () AS Max_Import_USD
    FROM step1
)
SELECT TOP 10
    Product_ID,
    Product_Name,
    FORMAT(ROUND(Import_USD, 0), 'N0', 'en-US') AS Import_Value_USD,
    Import_Substitution_Score,
    Localization_Priority,
    Golden_License_Eligible,

    CAST(ROUND(
        (Import_Substitution_Score * 0.50)
        + ((Import_USD / NULLIF(Max_Import_USD, 0)) * 30)
        + (CASE
            WHEN Localization_Priority LIKE '%High%' THEN 10
            WHEN Localization_Priority LIKE '%Med%' THEN 7
            ELSE 3
          END)
        + (CASE
            WHEN Golden_License_Eligible = 'Yes' THEN 10
            ELSE 0
          END),
        0
    ) AS INT) AS Opportunity_Score

FROM step2
ORDER BY Opportunity_Score DESC;



