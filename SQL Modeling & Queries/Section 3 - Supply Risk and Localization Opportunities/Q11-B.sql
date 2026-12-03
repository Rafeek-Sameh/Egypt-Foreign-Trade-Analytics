USE EGYPT_Foreign_Trade_DB;
GO

-- Q12-B: SCZone Share by Product

IF OBJECT_ID('tempdb..#port_data') IS NOT NULL
    DROP TABLE #port_data;

SELECT
    o.Product_ID,
    p.Product_Name,
    o.Target_Annual_FX_Savings_M_USD,
    pt.Port_Name,

    CASE
        WHEN pt.Port_Type LIKE '%SCZ%'
          OR pt.Port_Type LIKE '%Suez%'
          OR pt.Port_Name LIKE '%Sokhna%'
          OR pt.Port_Name LIKE '%Sukhna%'
          OR pt.Port_Name LIKE '%East Port Said%'
          OR pt.Port_Name LIKE '%Arish%'
          OR pt.Port_Name LIKE '%Adabiya%'
        THEN 'Yes'
        ELSE 'No'
    END AS Is_SCZone,

    SUM(f.Total_Value_USD) AS Port_Value

INTO #port_data

FROM dbo.Fact_Trade_Transactions AS f

JOIN dbo.Dim_Products AS p
    ON p.Product_ID = f.Product_ID

JOIN dbo.Dim_Ports AS pt
    ON pt.Port_ID = f.Port_ID

JOIN dbo.Dim_Industrial_Opportunity AS o
    ON o.Product_ID = f.Product_ID

WHERE f.Trade_Flow = 'Import'
  AND f.Date >= '2021-01-01'
  AND f.Date < '2026-01-01'

  AND f.Product_ID IN (
        SELECT TOP 10 Product_ID
        FROM dbo.Dim_Industrial_Opportunity
        WHERE Golden_License_Eligible = 'Yes'
        ORDER BY Target_Annual_FX_Savings_M_USD DESC
  )

GROUP BY
    o.Product_ID,
    p.Product_Name,
    o.Target_Annual_FX_Savings_M_USD,
    pt.Port_Name,
    pt.Port_Type;


-- Final Results

SELECT
    Product_Name,

    FORMAT(
        ROUND(Target_Annual_FX_Savings_M_USD * 1000000.0, 0),
        'N0',
        'en-US'
    ) AS Target_Annual_FX_Savings_USD,

    COUNT(*) AS Ports_Count,

    CAST(
        ROUND(
            100.0 *
            SUM(
                CASE
                    WHEN Is_SCZone = 'Yes' THEN Port_Value
                    ELSE 0
                END
            ) / NULLIF(SUM(Port_Value), 0),
            1
        ) AS DECIMAL(5,1)
    ) AS SCZone_Share_Pct

FROM #port_data

GROUP BY
    Product_ID,
    Product_Name,
    Target_Annual_FX_Savings_M_USD

ORDER BY
    Target_Annual_FX_Savings_M_USD DESC;

DROP TABLE #port_data;
