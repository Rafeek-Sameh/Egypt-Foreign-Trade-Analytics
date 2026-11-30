USE EGYPT_Foreign_Trade_DB
GO

-- Q12-A: Standalone query. This file returns one result set.
-- The #port_data temporary table is built below so this file can run independently.

/* ---------------------------------------------------------------------
   Q12 - Top 10 Import-Substitution Opportunities
   Selected by annual foreign-currency savings and Golden License eligibility.
   Shows the ports through which imports entered during 2021-2025, each port's
   share of the product's imports, and the share attributed to SCZone ports.

   Approach: Create the temporary table #port_data with product, port, and value
             information, then use it to produce two result sets.

   Important: SCZone ports are identified using the port name/type conditions
              in the CASE expression below. Verify the values in Dim_Ports
              using the pre-run checks and adjust the conditions if necessary.
   --------------------------------------------------------------------- */
IF OBJECT_ID('tempdb..#port_data') IS NOT NULL DROP TABLE #port_data;

SELECT
    o.Product_ID,
    p.Product_Name,
    o.Target_Annual_FX_Savings_M_USD,
    pt.Port_Name,
    CASE WHEN pt.Port_Type LIKE '%SCZ%'    OR pt.Port_Type LIKE '%Suez%'
           OR pt.Port_Name LIKE '%Sokhna%' OR pt.Port_Name LIKE '%Sukhna%'
           OR pt.Port_Name LIKE '%East Port Said%'
           OR pt.Port_Name LIKE '%Arish%'  OR pt.Port_Name LIKE '%Adabiya%'
         THEN 'Yes' ELSE 'No' END AS Is_SCZone,
    SUM(f.Total_Value_USD) AS Port_Value
INTO #port_data
FROM dbo.Fact_Trade_Transactions AS f
JOIN dbo.Dim_Products AS p ON p.Product_ID = f.Product_ID
JOIN dbo.Dim_Ports    AS pt ON pt.Port_ID  = f.Port_ID
JOIN dbo.Dim_Industrial_Opportunity AS o ON o.Product_ID = f.Product_ID
WHERE f.Trade_Flow = 'Import'
  AND f.Date BETWEEN '2021-01-01' AND '2025-12-31'
  AND f.Product_ID IN (
        -- Select the 10 products with the highest annual FX savings among
        -- products eligible for a Golden License.
        SELECT TOP 10 Product_ID
        FROM dbo.Dim_Industrial_Opportunity
        WHERE Golden_License_Eligible = 'Yes'
        ORDER BY Target_Annual_FX_Savings_M_USD DESC
      )
GROUP BY o.Product_ID, p.Product_Name, o.Target_Annual_FX_Savings_M_USD,
         pt.Port_Name, pt.Port_Type;

-- Q12-a: One row per product-port pair, including each port's share of product imports.
SELECT
    d.Product_Name,
    d.Target_Annual_FX_Savings_M_USD,
    d.Port_Name,
    d.Is_SCZone,
    ROUND(d.Port_Value / 1000000.0, 2)         AS Port_Import_M_USD,
    ROUND(100.0 * d.Port_Value / t.Total_Value, 1) AS Port_Share_Pct
FROM #port_data AS d
JOIN (
        SELECT Product_ID, SUM(Port_Value) AS Total_Value
        FROM #port_data
        GROUP BY Product_ID
     ) AS t ON t.Product_ID = d.Product_ID
ORDER BY d.Target_Annual_FX_Savings_M_USD DESC, d.Product_ID, d.Port_Value DESC;

DROP TABLE #port_data;
