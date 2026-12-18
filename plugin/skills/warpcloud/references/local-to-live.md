# From this computer to a live app

## The rule

**Done means the WarpCloud URL works.** A run on `localhost` proves the page draws; it proves
nothing about the app's database, sign-in, Storage, settings or schedules, which exist only on
WarpCloud. So:

- Never tell the person it's ready, working or live because it ran locally.
- Never hand over a `localhost`, `127.0.0.1` or tunnel (ngrok and the like) address.
- If you ran a dev server, say so plainly ("this is a local preview; it isn't live yet"), and stop
  it when you're done.
- Finish with the live check in step 5. If your sandbox can't reach the address, say that, and ask
  the person to open it.

## 1. Look before you move it

List what ties the project to this computer. With this skill's files at hand, run
`scripts/scan-local.sh <project-folder>`: it prints localhost addresses, `.env` names (never
their values), database, uploads, sign-in, servers, timers and the framework. Without it:

```sh
grep -rnE "localhost|127\.0\.0\.1|0\.0\.0\.0|:3000|:5173|:8080|ngrok" --include=*.{js,jsx,ts,tsx,mjs,html,vue,svelte} . | grep -v node_modules
ls -a | grep -E "^\.env"; ls **/*.{db,sqlite,sqlite3} 2>/dev/null
cat package.json
```

Note: the framework and start command, `.env` names (not values in your reply), the database and
how it's reached, file uploads written to disk, auth callbacks, webhook URLs, timers.

## 2. Map each one

| On this computer | On WarpCloud |
| --- | --- |
| `fetch("http://localhost:3000/api/x")` in browser code | a relative path: `fetch("/api/x")` |
| An absolute localhost URL in emails, redirects, OAuth `redirect_uri`, CORS | `env.APP.url` (the app's own address), or the address from the plan |
| `.env` values | plain ones in `env`, keys and tokens in `secrets` on `deploy`. Never send the `.env` file |
| `DATABASE_URL` to a local Postgres, `pg`, Prisma | Paid plans: Postgres (`database: "postgres"`) through `env.DB`, or Drizzle pg-proxy. Free: port to SQLite, or the app needs Starter (see `references/app-database.md`) |
| A `.db` / `.sqlite` file, better-sqlite3 | SQLite through `env.DB`; copy its rows in with `sql` (see `references/app-database.md`) |
| Uploads written to `./uploads` | `env.STORAGE` |
| Its own login (NextAuth, Passport, a users table with passwords) | built-in sign-in `env.AUTH` (see `references/app-sign-in.md`); or keep theirs and update its callback URL to the live address |
| `node-cron`, `setInterval` jobs | `schedules` on `deploy` |
| Webhooks pointed at localhost or a tunnel | the live URL with its path, after deploy |
| Express, Fastify or Koa with `listen()` | routes in `api/` files, or one `server.js` / `server.ts` fetch handler |
| Next.js, Vite, Astro | build it here with WarpCloud's build script, or send the source with `package.json` (see `references/app-frameworks.md`) |

Things that can't move as they are (native packages like `sharp` or `bcrypt`, a long-running
process, files on disk that must last, an outside tool connecting to the database): tell the
person what changes, before you start.

## 3. Show the plan

Same plan as a new app (see `references/build-app.md`): address, project, **database** (from what the project
uses today), who can open it, sign-in, the settings and secrets it needs (by name, from `.env`),
schedules, and the list of changes from step 2. Wait for "OK".

## 4. Deploy

Make the changes, then `deploy`: a project that needs a build goes up as the build script's output
(see `references/app-frameworks.md`), anything else with its source (never `node_modules`, build
output or `.env`).
Set `env` and `secrets` in the same call. If there's local data to keep, create the tables and
copy the rows with `sql`, and say how many came over.

## 5. Check it live

1. Building? `logs` until it's done.
2. Open the live URL and call one API route with test data (`curl -sS -i <url>/api/…`, or your
   web fetch tool); delete the test row with `sql`.
3. Anything wrong: `logs` with `problems: true`, fix, deploy again.
4. Webhooks: tell the person the exact URL to paste into the service's settings.

Hand over the live URL and the Settings lines from the reply. If they keep developing locally,
say the local copy has its own data and isn't connected to the live app.
