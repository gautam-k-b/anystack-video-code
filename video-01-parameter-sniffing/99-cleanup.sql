/* AnyStack - Video 1: Parameter sniffing
   Script 99: Remove the demo database when you are done */
USE master;
GO
IF DB_ID(N'AnyStackDemo') IS NOT NULL
BEGIN
    ALTER DATABASE AnyStackDemo SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE AnyStackDemo;
END
GO
