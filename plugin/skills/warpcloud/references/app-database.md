# An app's database

Every app has its own database, reached in code as `env.DB` and from this chat with the `sql`
tool. There are two kinds, and the choice is made **once, before the first deploy**: an app's
database can't switch kind later.

## Choose: SQLite or Serverless Postgres

| | SQLite (default) | Serverless Postgres |
| --- | --- | --- |
| Good for | most apps: bookings, lists, forms, dashboards, members' data, small APIs | apps that need Postgres itself |
| Pick it when | nothing below applies | the person asks for Postgres or brings a Postgres schema or queries; it leans on `jsonb` queries, arrays, full-text search (`tsvector`), `uuid`s, window functions over big tables; many people write at the same moment all day |
| Ready | the moment the app deploys | the moment the app deploys; sleeps after 5 idle minutes and wakes on the next query (about half a second) |
| Size | 500 MB Free, 10 GB paid | same; Free also has 100 hours awake a month |
| Where | with the app | the region nearest the person, or `region` (`us-east`, `us-west`, `eu-central`, `eu-west`, `asia`, `oceania`, `south-america`) when their users are elsewhere |

**Always show the choice in the app's plan**, with your pick and a one-line reason, and say it
can't change later:

> **Database:** SQLite: a bookings list doesn't need more. Say "Postgres" if you'd rather have
> Serverless Postgres (better for search and heavy JSON); this can't change once it's live.

When signals point to Postgres, recommend it and say why. Pass the choice as `database:
"postgres"` (and `region`) on the first `deploy`, or `"database"` in warp.json. Never mention
who runs either database: say "SQLite" and "Serverless Postgres".

## Tables

- Create tables right after the first deploy with `sql` (several `statements` run all or none),
  or with `CREATE TABLE IF NOT EXISTS` in a helper the routes call. Keep the schema in the app's
  folder (`schema.sql`) so the next change starts from it.
- Change a table with `sql` (`ALTER TABLE … ADD COLUMN …`), then update `schema.sql` and the code
  in the same round. Never drop a column or table holding data without asking.
- `sql` with only `app` lists the tables, their columns, row counts and size.

## SQLite in code

`env.DB.prepare(sql).bind(...).all()` / `.first()` / `.run()` / `.raw()`, `batch([...])` for
all-or-none, `exec` for a script, ``env.DB.sql`…` `` and `env.DB.query(text, params)` for rows.
See `references/app-runtime.md`.

## Serverless Postgres in code

Same `env.DB`, with Postgres SQL:

```js
// $1, $2 placeholders (? works too); RETURNING instead of meta.last_row_id.
const [note] = await env.DB.query("INSERT INTO notes (text, tags) VALUES ($1, $2) RETURNING id, at", [text, tags]);
const rows = await env.DB.sql`SELECT id, text FROM notes
  WHERE to_tsvector('english', text) @@ plainto_tsquery('english', ${q}) ORDER BY at DESC LIMIT 50`;
```

- Tables: `CREATE TABLE notes (id serial PRIMARY KEY, text text NOT NULL, tags text[], meta jsonb,
  at timestamptz NOT NULL DEFAULT now())`.
- `jsonb` comes back as objects, arrays as arrays, `timestamptz` as `Date`, booleans as
  booleans. `bigint`, `count(*)` and `numeric` come back as strings: write `count(*)::int`.
- `batch([...])` and `exec` run as one transaction; `BEGIN` isn't available.

## ORMs

There's no connection string: everything goes through `env.DB`. Libraries that need one (Prisma,
pg Pool, Sequelize, TypeORM, better-sqlite3) don't work. Drizzle works through `env.DB`:

```ts
// Serverless Postgres: drizzle-orm/pg-proxy (use timestamp(..., { withTimezone: true }))
import { drizzle } from "drizzle-orm/pg-proxy";
const db = drizzle(async (sql, params, method) => {
  const stmt = env.DB.prepare(sql).bind(...params);
  return { rows: method === "all" ? await stmt.raw() : (await stmt.all()).results };
});
```

```ts
// SQLite: drizzle-orm/sqlite-proxy
import { drizzle } from "drizzle-orm/sqlite-proxy";
const db = drizzle(async (sql, params, method) => {
  const stmt = env.DB.prepare(sql).bind(...params);
  if (method === "run") { await stmt.run(); return { rows: [] }; }
  const rows = await stmt.raw();
  return { rows: method === "get" ? rows[0] : rows };
});
```

## Working with the data from this chat

- Look: `sql` with a `SELECT` (it shows up to 50 rows; use `LIMIT` and `WHERE`).
- Fix: `sql` with `params` for values, never pasted-in text. Show the person what will change
  (a `SELECT` of the rows first) and **ask before** deleting or updating more than a few rows.
- Import (a CSV or sheet the person gave you): create the table, then insert in calls of a few
  hundred rows with `statements`, each with `params`. Say how many rows landed.
- Export: `SELECT` the rows, write a CSV, and offer to share it as a link (`for: "me"` unless they
  say otherwise).
- Before a risky change, export the affected rows first. There's no undo for data.
- Forms keep answers in the table `responses` (see `references/make-form.md`).

## Not yet

Moving an app between SQLite and Serverless Postgres in place: make a new app with the other one
and copy the rows with `sql`. Outside tools can't connect to either database.
