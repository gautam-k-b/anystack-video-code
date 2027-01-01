/* AnyStack - Video 1: Parameter sniffing
   Script 04: How to spot it
   Before running: press Ctrl+M (Include Actual Execution Plan). */
USE AnyStackDemo;
GO
/* Block 1: set up the bad situation again */
ALTER DATABASE SCOPED CONFIGURATION CLEAR PROCEDURE_CACHE;
GO
EXEC dbo.usp_GetCustomerOrderSummary @CustomerID = 2;
GO
/* Block 2: run the big customer with IO and TIME numbers on.
   In the plan, hover the Index Seek and the Key Lookup:
   Estimated Number of Rows vs Actual Number of Rows.
   Right-click the SELECT operator > Properties > Parameter List:
   Parameter Compiled Value vs Parameter Runtime Value. */
SET STATISTICS IO, TIME ON;
EXEC dbo.usp_GetCustomerOrderSummary @CustomerID = 1;
SET STATISTICS IO, TIME OFF;
GO
/* Block 3: which value was the cached plan compiled for?
   Reads it straight from the plan cache. */
SET QUOTED_IDENTIFIER ON;
;WITH XMLNAMESPACES (DEFAULT 'http://schemas.microsoft.com/sqlserver/2004/07/showplan')
SELECT
    OBJECT_NAME(ps.object_id)                                 AS ProcedureName,
    ps.execution_count                                        AS Executions,
    ps.total_elapsed_time / 1000                              AS TotalElapsedMs,
    p.value('@Column', 'sysname')                             AS ParameterName,
    p.value('@ParameterCompiledValue', 'varchar(50)')         AS CompiledValue
FROM sys.dm_exec_procedure_stats AS ps
CROSS APPLY sys.dm_exec_query_plan(ps.plan_handle) AS qp
CROSS APPLY qp.query_plan.nodes('//ParameterList/ColumnReference') AS t(p)
WHERE ps.database_id = DB_ID()
  AND ps.object_id   = OBJECT_ID(N'dbo.usp_GetCustomerOrderSummary');
GO
