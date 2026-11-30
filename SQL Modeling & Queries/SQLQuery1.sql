USE Egypt_Foreign_Trade_DB;
GO

SELECT
    c.TABLE_SCHEMA,
    c.TABLE_NAME,
    c.ORDINAL_POSITION AS Pos,
    c.COLUMN_NAME,
    c.DATA_TYPE,
    c.CHARACTER_MAXIMUM_LENGTH AS MaxLen,
    c.IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS c
JOIN INFORMATION_SCHEMA.TABLES t
  ON  t.TABLE_SCHEMA = c.TABLE_SCHEMA
  AND t.TABLE_NAME   = c.TABLE_NAME
WHERE t.TABLE_TYPE = 'BASE TABLE'
ORDER BY c.TABLE_SCHEMA, c.TABLE_NAME, c.ORDINAL_POSITION;


----------------------------------------------------------------------------------------------------------

USE Egypt_Foreign_Trade_DB;
GO

SELECT s.name AS SchemaName, t.name AS TableName, SUM(p.rows) AS RowCnt
FROM sys.tables t
JOIN sys.schemas s    ON s.schema_id = t.schema_id
JOIN sys.partitions p ON p.object_id = t.object_id AND p.index_id IN (0,1)
GROUP BY s.name, t.name
ORDER BY RowCnt DESC;

----------------------------------------------------------------------------------------------------------

SELECT
    fk.name AS FK_Name,
    OBJECT_NAME(fk.parent_object_id)     AS FromTable,
    COL_NAME(fkc.parent_object_id, fkc.parent_column_id)         AS FromColumn,
    OBJECT_NAME(fk.referenced_object_id) AS ToTable,
    COL_NAME(fkc.referenced_object_id, fkc.referenced_column_id) AS ToColumn
FROM sys.foreign_keys fk
JOIN sys.foreign_key_columns fkc ON fkc.constraint_object_id = fk.object_id;

----------------------------------------------------------------------------------------------------------

SELECT TOP 20 * FROM dbo.Fact_Trade_Transactions;