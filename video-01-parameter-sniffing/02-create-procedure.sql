/* AnyStack - Video 1: Parameter sniffing
   Script 02: The stored procedure (no fix yet)
   A simple "order summary" for one customer, like a dashboard card. */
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
    ORDER BY Status;
END
GO
