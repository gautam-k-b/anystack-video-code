/* AnyStack - Video 1: Parameter sniffing
   Script 06: Fix 2 - OPTIMIZE FOR and OPTIMIZE FOR UNKNOWN */
USE AnyStackDemo;
GO
/* Part A: OPTIMIZE FOR a specific value.
   Every call gets the plan that suits the big customer. */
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
    ORDER BY Status
    OPTION (OPTIMIZE FOR (@CustomerID = 1));
END
GO
ALTER DATABASE SCOPED CONFIGURATION CLEAR PROCEDURE_CACHE;
GO
SET STATISTICS TIME ON;
EXEC dbo.usp_GetCustomerOrderSummary @CustomerID = 2;  -- small customer, big-customer plan
EXEC dbo.usp_GetCustomerOrderSummary @CustomerID = 1;  -- big customer, fast
SET STATISTICS TIME OFF;
GO
/* Part B: OPTIMIZE FOR UNKNOWN.
   SQL Server ignores the passed value and plans for the AVERAGE
   customer (about 310 rows here). Stable, but is it good? */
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
    ORDER BY Status
    OPTION (OPTIMIZE FOR UNKNOWN);
END
GO
ALTER DATABASE SCOPED CONFIGURATION CLEAR PROCEDURE_CACHE;
GO
SET STATISTICS TIME ON;
EXEC dbo.usp_GetCustomerOrderSummary @CustomerID = 1;  -- big customer FIRST this time
EXEC dbo.usp_GetCustomerOrderSummary @CustomerID = 2;
SET STATISTICS TIME OFF;
GO
