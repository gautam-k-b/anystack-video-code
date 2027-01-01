/* AnyStack - Video 1: Parameter sniffing
   Script 01: Fresh demo database + skewed Orders table
   Runs on SQL Server 2019 / 2022 / 2025 (Developer edition is fine).
   Everything here is made-up demo data.
   Takes about 30-60 seconds and roughly 1 GB of disk.
   With 3,000,000 rows the slow run took about 10 seconds in testing.
   Your PC may differ: raise or lower @BigCustomerRows to suit
   (900,000 gave about 3 seconds). */

USE master;
GO
IF DB_ID(N'AnyStackDemo') IS NOT NULL
BEGIN
    ALTER DATABASE AnyStackDemo SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE AnyStackDemo;
END
GO
CREATE DATABASE AnyStackDemo;
GO
/* Compatibility level 150 = SQL Server 2019 behaviour.
   On 2022+ this keeps PSP optimization OFF, so we see the classic problem.
   (Scene 8 switches it to 160 to show PSP.) */
ALTER DATABASE AnyStackDemo SET COMPATIBILITY_LEVEL = 150;
GO
USE AnyStackDemo;
GO
CREATE TABLE dbo.Orders
(
    OrderID         INT IDENTITY(1,1) NOT NULL,
    CustomerID      INT               NOT NULL,
    OrderDate       DATETIME2(0)      NOT NULL,
    Amount          DECIMAL(10,2)     NOT NULL,
    Status          VARCHAR(20)       NOT NULL,
    ShippingAddress CHAR(200)         NOT NULL,
    CONSTRAINT PK_Orders PRIMARY KEY CLUSTERED (OrderID)
);
GO
/* Skewed data:
   - CustomerID 1  = one big corporate customer with 3,000,000 orders
   - CustomerID 2 to 10001 = 10,000 small customers with 10 orders each */
DECLARE @BigCustomerRows   INT = 3000000;
DECLARE @SmallCustomers    INT = 10000;
DECLARE @RowsPerSmall      INT = 10;
;WITH Numbers AS
(
    SELECT TOP (@BigCustomerRows + @SmallCustomers * @RowsPerSmall)
           ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.all_columns AS a
    CROSS JOIN sys.all_columns AS b
)
INSERT INTO dbo.Orders WITH (TABLOCK)
       (CustomerID, OrderDate, Amount, Status, ShippingAddress)
SELECT
    CASE WHEN n <= @BigCustomerRows
         THEN 1
         ELSE 2 + (n - @BigCustomerRows - 1) / @RowsPerSmall
    END                                                  AS CustomerID,
    DATEADD(MINUTE, -(n % 525600), '2026-12-01')         AS OrderDate,
    CAST((n % 5000) + 99.50 AS DECIMAL(10,2))            AS Amount,
    CASE n % 4 WHEN 0 THEN 'Pending'
               WHEN 1 THEN 'Shipped'
               WHEN 2 THEN 'Delivered'
               ELSE 'Cancelled' END                      AS Status,
    'Demo address ' + CAST(n AS VARCHAR(10))             AS ShippingAddress
FROM Numbers;
GO
/* The index our stored procedure will use */
CREATE NONCLUSTERED INDEX IX_Orders_CustomerID
    ON dbo.Orders (CustomerID);
GO
/* Quick look at the skew */
SELECT TOP (5) CustomerID, COUNT(*) AS OrderCount
FROM dbo.Orders
GROUP BY CustomerID
ORDER BY OrderCount DESC;
SELECT COUNT(*) AS TotalOrders FROM dbo.Orders;
GO
