/* AnyStack - Video 1: Parameter sniffing
   Script 03: Reproduce the problem
   Run each block on its own (select it, then F5). */
USE AnyStackDemo;
GO
/* Block 1: start clean. Clears cached plans for THIS database only. */
ALTER DATABASE SCOPED CONFIGURATION CLEAR PROCEDURE_CACHE;
GO
/* Block 2: small customer first. The plan is compiled for CustomerID = 2. */
SET STATISTICS TIME ON;
EXEC dbo.usp_GetCustomerOrderSummary @CustomerID = 2;
SET STATISTICS TIME OFF;
GO
/* Block 3: big customer. Same procedure, same cached plan... slow. */
SET STATISTICS TIME ON;
EXEC dbo.usp_GetCustomerOrderSummary @CustomerID = 1;
SET STATISTICS TIME OFF;
GO
/* Block 4: proof. Clear the cache and run the big customer first. */
ALTER DATABASE SCOPED CONFIGURATION CLEAR PROCEDURE_CACHE;
GO
SET STATISTICS TIME ON;
EXEC dbo.usp_GetCustomerOrderSummary @CustomerID = 1;
SET STATISTICS TIME OFF;
GO
