# PostgreSQL Schema and Join Queries

A PostgreSQL 14+ SQL practice project covering a chat application's schema,
CRUD operations, foreign keys, INNER and LEFT JOINs, anti-joins, aggregates,
HAVING, partial and composite indexes, seed data, and query plans.

## Database model

- `users` can have multiple `sessions`.
- `sessions` can contain multiple `messages`.
- `token_logs` records usage for messages.
- [schema.sql](schema.sql) creates and resets the tables, indexes, constraints,
  and seed data.
- [queries.sql](queries.sql) demonstrates CRUD, joins, grouping, filtering,
  and `EXPLAIN ANALYZE`.

## Setup

Create a database named `chatdb`, then execute the schema and query files.
For PostgreSQL installed with the Windows installer:

```powershell
& "C:\Program Files\PostgreSQL\19\bin\psql.exe" -U postgres -d postgres -c "CREATE DATABASE chatdb;"
& "C:\Program Files\PostgreSQL\19\bin\psql.exe" -U postgres -d chatdb -f ".\schema.sql"
& "C:\Program Files\PostgreSQL\19\bin\psql.exe" -U postgres -d chatdb -f ".\queries.sql"
```

If `chatdb` already exists, omit the `CREATE DATABASE` command. Configure
authentication using `PGPASSWORD`, `pgpass.conf`, or the password prompt;
do not commit database credentials.

On macOS or Linux with `psql` on `PATH`, the equivalent commands are:

```bash
createdb chatdb
psql -d chatdb -f schema.sql
psql -d chatdb -f queries.sql
```

## Run interactively

Open the project in pgAdmin 4 and run [queries.sql](queries.sql) in the
Query Tool, or use `psql`:

```powershell
& "C:\Program Files\PostgreSQL\19\bin\psql.exe" -U postgres -d chatdb
```

Inside `psql`, use:

```sql
\i 'd:/temptemptemp/AI/PostgreSQL schema and join queries/queries.sql'
```

Adjust the path to the location of this project.

## What to explore

| Section | Concepts |
|---|---|
| CRUD | INSERT, RETURNING, SELECT, UPDATE, DELETE, and cascading deletes |
| INNER JOINs | Combining users, sessions, messages, and token logs |
| LEFT JOINs | Keeping users/messages with no related rows |
| Anti-join | Finding users or messages that have no related row |
| GROUP BY | Session/user counts and token totals |
| HAVING | Filtering aggregated groups |
| Date reporting | `date_trunc`, intervals, and grouping usage by day |
| AI-safety filter | Querying flagged messages |
| Index checks | Composite, foreign-key, date-range, and partial indexes |

The final section runs `EXPLAIN ANALYZE` for a session-message lookup. PostgreSQL
may choose a sequential scan on small datasets; that is normal and may differ
from the plan on larger data.

## Files

- `schema.sql` - drops and recreates the project tables, creates indexes,
  constraints, and inserts seed data.
- `queries.sql` - CRUD examples, join queries, grouped reports, safety query,
  and query-plan check.
- `README.md` - setup and project walkthrough.
