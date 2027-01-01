/* AnyStack - Video 1: Parameter sniffing
   Script 05: Fix 1 - OPTION (RECOMPILE)
   A fresh plan for every call. Costs a little CPU per call. */
USE AnyStackDemo;
GO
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
    OPTION (RECOMPILE);
END
GO
/* Test: small customer first, then big customer. Both should be fast. */
ALTER DATABASE SCOPED CONFIGURATION CLEAR PROCEDURE_CACHE;
GO
SET STATISTICS TIME ON;
EXEC dbo.usp_GetCustomerOrderSummary @CustomerID = 2;
EXEC dbo.usp_GetCustomerOrderSummary @CustomerID = 1;
SET STATISTICS TIME OFF;
GO
