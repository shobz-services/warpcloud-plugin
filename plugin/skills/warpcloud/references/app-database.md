# An app's database

Every app has its own database, reached in code as `env.DB` and from this chat with the `sql`
tool. To the person it's always just **the database**: never tell them which kind it is, never
ask them to choose, and don't put the kind in plans, replies or Settings lines. (If they ask
directly, answer plainly, but don't bring it up.)

Under the hood there are two kinds, SQLite and Postgres, and **WarpCloud picks** from the code
you deploy: Postgres when it speaks Postgres (a Postgres ORM dialect or client, or Postgres-only
SQL like `jsonb`, `::` casts, `serial`, `ILIKE`, full-text search), SQLite otherwise. You just
write the SQL the app needs.

**Free plan: SQLite only.** Postgres needs the Starter plan ($5 a month). On Free, write SQLite
SQL (a Postgres ORM or client in the code is refused): port Postgres code to SQLite (Drizzle's
`sqlite-proxy`, `?` placeholders, `TEXT` for JSON, `INTEGER PRIMARY KEY` for `serial`). Only when
the app truly needs Postgres (see the table), tell the person "this app's database needs the
Starter plan" with https://warpcloud.co/pricing, and deploy again once they've upgraded.

## Which SQL to write

| | SQLite (most apps) | Postgres |
| --- | --- | --- |
| Good for | bookings, lists, forms, dashboards, members' data, small APIs | `jsonb` queries, arrays, full-text search (`tsvector`), `uuid`s, window functions over big tables, many people writing at the same moment all day, or the person brings a Postgres schema |
| Ready | the moment the app deploys | the moment the app deploys; sleeps after 5 idle minutes and wakes on the next query (about half a second) |
| Plans | every plan | Starter and up |
| Size | 500 MB Free, 10 GB paid | 10 GB |
| Where | with the app | the region nearest the person, or `region` (`us-east`, `us-west`, `eu-central`, `eu-west`, `asia`, `oceania`, `south-america`) |

Start in SQLite unless the app clearly needs Postgres. `database: "postgres"` / `"sqlite"` on
`deploy` (or in warp.json) only overrides the pick. The deploy and `sql` answers say which SQL to
write from then on ("for you: Postgres SQL").

## Growing into Postgres

On a paid plan, an app that started on SQLite moves on its own when it needs to: write the new version's queries
and schema for Postgres and deploy it. That deploy copies every table and row into Postgres
(the app takes no changes for those seconds), checks the counts, and the new version goes live on
it. Views, triggers, CHECK rules and expression defaults don't come along: the deploy names
them, make them again with `sql` in Postgres SQL. A move only goes one way (never back to
SQLite), and a failed move changes nothing. To the person it's "the database was upgraded".

Signs it's time: a `sql` answer says the app's database reads SQLite SQL while you wrote
Postgres; the person needs search, JSON queries or heavy writes; the database nears its size.

In the app's plan the line is only:

> **Database:** its own, with a `bookings` table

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

## Postgres in code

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
// Postgres: drizzle-orm/pg-proxy (use timestamp(..., { withTimezone: true }))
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

Moving back from Postgres to SQLite. Outside tools can't connect to either database.
