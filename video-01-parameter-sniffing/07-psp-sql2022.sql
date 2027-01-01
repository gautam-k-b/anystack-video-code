/* AnyStack - Video 1: Parameter sniffing
   Script 07: PSP optimization (SQL Server 2022 and later only)
   Needs database compatibility level 160 or higher.
   Works only for equality predicates (WHERE CustomerID = @CustomerID). */
USE AnyStackDemo;
GO
/* Block 1: put the procedure back to the original, no hints */
CREATE OR ALTER PROCEDURE dbo.usp_GetCustomerOrderSummary
    @CustomerID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT Status,
           COUNT(*)       AS TotalOrders,
           SUM(Amount)    AS TotalAmount,
           MAX(OrderDate) AS LastOrderDate
    FROM dbo.Orders
    WHERE CustomerID = @CustomerID
    GROUP BY Status
    ORDER BY Status;
END
GO
/* Block 2: switch on SQL Server 2022 behaviour */
ALTER DATABASE AnyStackDemo SET COMPATIBILITY_LEVEL = 160;
GO
/* Block 3: the same bad order as before: small customer, then big */
ALTER DATABASE SCOPED CONFIGURATION CLEAR PROCEDURE_CACHE;
GO
SET STATISTICS TIME ON;
EXEC dbo.usp_GetCustomerOrderSummary @CustomerID = 2;
EXEC dbo.usp_GetCustomerOrderSummary @CustomerID = 1;
SET STATISTICS TIME OFF;
GO
/* Block 4: proof that PSP kicked in.
   Each query variant gets its own cached plan, and its text ends with
   a "PLAN PER VALUE" hint showing the row-count range it serves.
   Two rows here = two plans for one query. */
SELECT
    qs.execution_count               AS Executions,
    qs.total_elapsed_time / 1000     AS TotalElapsedMs,
    st.text                          AS QueryVariantText
FROM sys.dm_exec_query_stats AS qs
CROSS APPLY sys.dm_exec_sql_text(qs.sql_handle) AS st
WHERE st.text LIKE N'%PLAN PER VALUE%'
  AND st.text LIKE N'%dbo.Orders%'
  AND st.text NOT LIKE N'%dm_exec_query_stats%';
GO
/* Optional: Query Store view of the variants
   (Query Store is on by default for new databases in SQL Server 2022). */
SELECT parent_query_id, dispatcher_plan_id, query_variant_query_id
FROM sys.query_store_query_variant;
GO
