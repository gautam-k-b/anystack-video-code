# AnyStack video code

SQL scripts from the AnyStack YouTube channel: https://www.youtube.com/@anystackdev

## Video 1: Parameter sniffing

Video: https://youtu.be/F85kwQk8Ceo

Folder: [video-01-parameter-sniffing](video-01-parameter-sniffing)

Run the scripts in order in SSMS:

1. `01-create-demo-db.sql` creates the demo database (about 1 GB of disk)
2. `02-create-procedure.sql` creates the stored procedure
3. `03-reproduce-slow.sql` shows the slow call
4. `04-spot-the-problem.sql` finds the cause in the execution plan
5. `05-fix-recompile.sql` is solution 1
6. `06-fix-optimize-for.sql` is solution 2
7. `07-psp-sql2022.sql` is solution 3 (SQL Server 2022 or later)
8. `99-cleanup.sql` removes the demo database

Use a test server only. Script 01 drops and recreates a database named `AnyStackDemo`, and some scripts clear the plan cache of that database.
