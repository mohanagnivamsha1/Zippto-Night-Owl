/*
ZIPPTO NIGHT OWL - STEP 0: DATABASE INSPECTION
READ-ONLY: This script does not create, update, or delete data.
If your database is not named ZipptoNightOwl, change the USE line.
*/
USE [ZipptoNightOwl];
GO
SET NOCOUNT ON;

PRINT 'STEP 1 - DATABASE AND SERVER';
SELECT @@SERVERNAME AS server_name, DB_NAME() AS database_name, @@VERSION AS sql_server_version;

PRINT 'STEP 2 - TABLES AND VIEWS';
SELECT s.name AS schema_name, o.name AS object_name, o.type_desc AS object_type,
       SUM(CASE WHEN p.index_id IN (0,1) THEN p.rows ELSE 0 END) AS approximate_row_count
FROM sys.objects AS o
JOIN sys.schemas AS s ON o.schema_id = s.schema_id
LEFT JOIN sys.partitions AS p ON o.object_id = p.object_id
WHERE o.type IN ('U','V')
GROUP BY s.name, o.name, o.type_desc
ORDER BY s.name, o.name;

PRINT 'STEP 3 - COLUMNS AND DATA TYPES';
SELECT s.name AS schema_name, o.name AS object_name, c.column_id,
       c.name AS column_name, ty.name AS data_type, c.max_length,
       c.precision, c.scale, c.is_nullable
FROM sys.objects AS o
JOIN sys.schemas AS s ON o.schema_id = s.schema_id
JOIN sys.columns AS c ON o.object_id = c.object_id
JOIN sys.types AS ty ON c.user_type_id = ty.user_type_id
WHERE o.type IN ('U','V')
ORDER BY s.name, o.name, c.column_id;

PRINT 'STEP 4 - SAMPLE dbo.orders TABLE (IF PRESENT)';
IF OBJECT_ID('dbo.orders', 'U') IS NOT NULL
    SELECT TOP (5) * FROM dbo.orders;
ELSE
    PRINT 'dbo.orders not found. Identify the orders table from Steps 2 and 3.';

PRINT 'INSPECTION COMPLETE - NO DATA WAS CHANGED.';
GO
