Expected Plan (data flows from top to bottom here)

&#x09;

|Operator|What it does	Why SQL Server would choose it|
|-|-|
|Clustered Index Scan (Invoices)|Reads every invoice and keeps the unpaid, overdue ones	PaidAmount < TotalAmount compares two columns, so a normal index can't seek on it. Without a suitable index on DueAtUtc, a scan is the way in.|
|Sort (Top N Sort)|Keeps the 15 largest Remaining values	No index is ordered by Remaining.|
|Clustered Index Seek (StudentProfiles)|Finds each student by Id	Only about 15 lookups are needed if the sort happens before the join.|
|Nested Loops (Inner Join)|Matches those invoices to students	It is cheap when the outer input is tiny.|


Actual Plan

\*\*Operators (read right to left)\*\*


1\. Clustered Index Scan : Reads the invoices and applies the `WHERE` filters. Chosen because no suitable index exists. Returned 403,918 rows (estimated 205,821), 0.181s, 72% cost.

2\. Compute Scalar (right): Calculates values not stored in the table, such as `Remaining`. 0% cost.

3\. Sort: Orders rows by `Remaining` descending for `TOP 15`, as no index provides this order. 159 rows (estimated 15), 0.223s cumulative, 27% cost. It shows a warning.

4\. Clustered Index Seek (StudentProfiles): Finds each student by `Id` to get `StudentNumber`. 158 rows (estimated 16).

5\. Nested Loops (Inner Join): Matches each sorted invoice with its student. Efficient because the outer input is small. 158 rows (estimated 15).

6\. Parallelism (Gather Streams): Merges the parallel threads into one stream. 15 rows.

7\. Top: Returns only 15 rows. 0.225s.

8\. Compute Scalar (left): Calculates an expression for the final output; its properties show which one.

9\. SELECT\*\*: Returns the result to the client.



\*\*Missing index:\*\* SQL Server suggests an index on `DueAtUtc` with included columns (estimated impact 59%).



\*\*Guess vs. actual:\*\* I expected the scan, compute, sort, seek and nested loops. I did not expect parallelism, a separate Top operator or the Sort warning.



The "Guess vs. actual" part compares with my prediction, so replace it with yours if it was different. The task also asks for logical reads, CPU time and every property, which this screenshot doesn't show.




=============================================================================Task 10 ====================================================================================




The CTO asks: "When should we use numbers and when should we use GUIDs for ids?" 



Numbers 		 :	(int / bigint)				GUIDs
Size                     :	4 or 8 bytes            		16 bytes
Index performance        :	Compact, inserts in order		Random values cause page splits and fragmentation when clustered
Where generated	         :      Usually by the database	                Anywhere: app, mobile client, another service
Merging data	         :      IDs can collide 	                Collisions are practically impossible
Exposure in URLs	 :      Easy to guess, reveals record counts	Hard to guess (random versions)
Debugging		 :	Easy to read and type			Awkward

Choose numbers for internal, high-volume or lookup tables with a single database writing them. Use bigint if the table could pass about 2.1 billion rows.

Choose GUIDs for offline creation, several databases or services, data that will be merged, or when the client needs the ID before saving.

Trade-offs to watch in SQL Server

The clustered key is copied into every nonclustered index, so a 16-byte key makes all of them larger.
Sequential GUIDs (NEWSEQUENTIALID(), or ordering-aware generation such as EF Core's SQL Server default) greatly reduce fragmentation, but not the size cost. Sequential values are also easier to guess.
A .NET Guid.CreateVersion7() is time-ordered, but SQL Server sorts uniqueidentifier differently, so it doesn't insert in order there.
A GUID is not access control. Every request still needs an authorization check.

A common middle ground: a bigint clustered primary key for joins, plus a unique GUID column as the public ID. It costs an extra column and index.


