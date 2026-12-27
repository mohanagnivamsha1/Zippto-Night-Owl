/*
ZIPPTO NIGHT OWL - STEP 2: FULL TABLE SCHEMA
Database: ZipptoNightOwl
READ-ONLY: metadata query only; no data is changed.
*/
USE [ZipptoNightOwl];
GO

SELECT
    s.name AS schema_name,
    o.name AS table_name,
    c.column_id,
    c.name AS column_name,
    ty.name AS data_type,
    CASE
        WHEN ty.name IN ('nvarchar','nchar') AND c.max_length > 0
            THEN CAST(c.max_length / 2 AS varchar(20))
        WHEN ty.name IN ('varchar','char','varbinary','binary') AND c.max_length > 0
            THEN CAST(c.max_length AS varchar(20))
        WHEN c.max_length = -1 THEN 'MAX'
        ELSE CAST(c.max_length AS varchar(20))
    END AS max_length,
    c.precision,
    c.scale,
    c.is_nullable
FROM sys.tables AS o
JOIN sys.schemas AS s
    ON o.schema_id = s.schema_id
JOIN sys.columns AS c
    ON o.object_id = c.object_id
JOIN sys.types AS ty
    ON c.user_type_id = ty.user_type_id
ORDER BY s.name, o.name, c.column_id;
GO
