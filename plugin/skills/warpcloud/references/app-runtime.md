# App runtime reference

## Files and routes

- **Static files** answer first: `/` is `index.html`, `/about` is `about.html`. Put browser files
  in `public/` when the folder also holds things that must not be served; then only `public/` is.
  Server code, `warp.json`, the package list and files holding secret values are never served.
- **Route files** in `api/` export a handler per method (`GET`, `POST`, `PUT`, `PATCH`,
  `DELETE`). A handler gets `(request, { env, params, url, waitUntil, schedule })` and returns a
  `Response`, any value (sent as JSON), or nothing (204). A method it doesn't export answers 405.
  `api/todos/[id].js` gets `params.id`. Files starting with `_` are helpers, never routes.
- **Or one `server.js`** with `export default { async fetch(request, env, ctx) { … } }` that
  answers every request that isn't a static file (your own routing, or pages rendered on the
  server). With `"codeFirst": true` in warp.json the code answers first, and
  `env.ASSETS.fetch(request)` hands a request to the static files.
- **Plain JavaScript runs as sent**: ES modules with relative imports and the extension
  (`"./lib/db.js"`), JSON imports, and Node's built-ins (`node:crypto`, `node:buffer`…). For
  TypeScript, packages or a framework, send the project's package list (see `references/app-frameworks.md`).
- There is no long-running process: no `listen()`, no in-memory state between requests, no
  files written to disk that last. Keep data in `env.DB` and files in `env.STORAGE`.

## The app's settings, secrets and built-ins

The handler's second argument holds them all:

- `env.DB`: the app's own database (SQLite, or Postgres; see `references/app-database.md`; to the person it's just "the database").
  - `env.DB.prepare(sql).bind(a, b).all()` → `{ results: [rows as objects], meta }`
  - `.first()` → the first row or `null`; `.first("count")` → one column's value
  - `.run()` → `{ meta: { changes, last_row_id } }` for INSERT, UPDATE, DELETE
  - `.raw()` → rows as arrays
  - `env.DB.batch([stmt1, stmt2])` → all or none (this is how to make a transaction; `BEGIN`
    isn't available)
  - `env.DB.exec("CREATE TABLE …; CREATE INDEX …")` → a script of statements
  - ``await env.DB.sql`SELECT * FROM notes WHERE id = ${id}` `` → the rows (values are bound);
    `await env.DB.query(text, [a, b])` → the rows
  - Always bind values; never build SQL from what visitors send.
- `env.STORAGE`: the app's files (see `references/app-storage.md`).
- `env.AUTH`: sign-in for the people using the app (see `references/app-sign-in.md`).
- `env.NAME`: the person's plain settings and secrets (both set with `deploy`), plus
  the account secrets the app uses (`account_secrets`; the app's own secret of the same name wins).
  Secrets are sealed: nobody can read them back, only the app's code.
- `env.ASSETS.fetch(request)`: the app's static files.
- `env.APP`: `{ id, name, url, database }` (`"sqlite"` or `"postgres"`). Use `env.APP.url` for
  links in emails instead of a hard-coded address.

## Calling other services

`fetch()` reaches any API on the internet. For an outside database or cache, use its HTTP API
(most hosted Postgres, Redis and search services have one). Each app may make 1,000 outgoing
requests and connections a minute on Free and 10,000 on paid plans; past that `fetch()` answers
429 with `Retry-After: 60`, so batch work or space it out. Port 25 is closed: send mail with an
email service's API (or its port 587 or 465).

## Speed: what's kept near visitors

Static files are kept near visitors until the next deploy, and build files named by their
contents (`/assets/index-BZ3x9k1a.js`, `/_next/static/…`) stay in browsers for a year. The code's
answers are fresh every time unless it says otherwise: for a page or `GET` route that is the
same for everyone (a landing page, a menu, a public list), send
`Cache-Control: public, s-maxage=60` (seconds it may be up to out of date) and repeat visits
are answered without running the code: much faster, and it keeps working under heavy traffic.
Never on answers that depend on who's asking: those kept copies only go to visitors with no
cookie, sign-in or `Authorization` header, and nothing with `Set-Cookie`, `private`,
`no-store` or a `Vary` other than `Accept-Encoding` is kept. A deploy, setting or secret change
starts fresh. Paths that only scanners try (`.php`, `/wp-admin`, hidden folders) get a 404
without reaching the code.

## warp.json (all optional)

```json
{ "name": "Bookings", "spa": true, "codeFirst": false, "needs": ["STRIPE_KEY", "NOTIFY_EMAIL"],
  "schedules": [{ "cron": "0 7 * * *" }] }
```

`spa` serves `index.html` for unknown paths (single-page apps with their own router). `needs`
lists the settings and secrets the app needs: `deploy` says which ones aren't set yet.
`database` (`"sqlite"` or `"postgres"`) overrides the kind picked from the code; `"postgres"` on a SQLite
app moves its data with that version (paid plans only; Free is SQLite only, see `references/app-database.md`).
