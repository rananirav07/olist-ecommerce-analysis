# Running the report locally

The original connection is localhost on port 5433, database olist_db, relation public.bi_fact_sales. Use your own credentials. If you already have this relation, skip the build and run [the checks](../sql/checks.sql).

## Alternative build

This is a reconstruction from the report fields. The original PostgreSQL view definition and source records are external to the PBIX. Results can vary with join and cleaning choices.

1. Download and extract the Olist CSVs linked in the README.
2. Use a fresh PostgreSQL database. Open a terminal inside the extracted CSV folder and start psql, for example `psql -h localhost -p 5433 -U postgres -d olist_db`. Adjust the port and user as needed.
3. Run `\i 'C:/path/to/sql/build.sql'` with your own full path. The script expects the standard CSV column order and refuses to overwrite existing objects. If it fails, run ROLLBACK before retrying.
4. Run `\i 'C:/path/to/sql/checks.sql'`. Compare the first result with unfiltered cards. Confirm rows equal distinct items and investigate unknown delivery flags.
5. Open Olist.pbix in Power BI Desktop. If needed, change the PostgreSQL server and database in Data source settings, sign in and refresh. Check the dates after refresh.

The [build script](../sql/build.sql) defines the full field list. It keeps one row per order item, picks the latest review and the largest payment as the primary payment method, and splits total payment value across items equally for additive totals. This allocation is an approximation. Orders without items are excluded. Delivery uses calendar dates. The unused Sellers field is a compatibility placeholder. Use Total Sellers for reporting.
