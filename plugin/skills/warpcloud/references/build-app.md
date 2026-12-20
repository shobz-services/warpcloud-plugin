# Build an app with WarpCloud

An app is a folder of files with code behind it. You write the files, call `deploy`, and it's
live at its own address (`bookings.<links>`) with its own database, Storage, sign-in,
settings, secrets, schedules and logs. Deploy again to ship a new version at the same address;
the data stays.

For a form or survey (sign-ups, RSVPs, feedback, polls) use `references/make-form.md`: no code. For a
project that already runs on this computer, read `references/local-to-live.md` first.

## 1. Agree the plan (before the first deploy)

A new app gets one short plan with your defaults filled in. Ask once, then build without more
questions. Skip it for changes to an app that already exists.

> Here's the plan. OK?
> - **What it does:** clients pick a slot; you see the list and get an email for each booking
> - **Address:** bookings.warpcloud.link (from the name "bookings")
> - **Project:** Home *(or one of theirs, if it belongs there)*
> - **Database:** its own, with a `bookings` table
> - **Who can open it:** anyone with the link; only you see the bookings list (you sign in)
> - **It needs from you:** your Stripe secret key (I'll keep it sealed)
> - **Uses from your account:** OPENAI_API_KEY *(an account secret it already has)*
> - **Runs on its own:** a reminder email every weekday at 9:00 your time

Fill every line from what they said; leave out lines that don't apply. Decisions only the person
can make (public, sign-in for people's data, secrets) are
always in it. Call `account` first if you haven't: it has their projects and plan. Any name the
person picks is theirs exactly as typed when nobody has it, on every plan; without one, the app's
name is used, or `name-<handle>` when someone else has that (random letters before they have a handle).

Before you show the plan, call `deploy` with `check: true` and the plan's `name`, `address`,
`project`, `database`, `for` and `schedules` (no files needed). It makes nothing and answers with
the real address (and whether it's free), the project, the database and region, and room on the
plan. Put its address in the plan; if it lists problems (address taken, a schedule too frequent
for the plan, the live-link limit), solve them in the plan before you deploy.

In AI apps that draw a form or a card, `deploy` itself shows this plan and the person confirms
there: don't ask again in words. Elsewhere it returns the plan as text: show it, wait for OK, then
deploy again with `confirmed: true`.

## 2. Write it

```
index.html            served as it is (so are styles.css, app.js, images…)
api/bookings.js       runs on /api/bookings: export GET, POST, PUT, PATCH, DELETE
api/bookings/[id].js  runs on /api/bookings/:id (params.id)
api/_db.js            a helper (files starting with _ are never routes)
warp.json             optional: { "name", "spa", "codeFirst", "needs": [...], "schedules": [...], "database" }
```

```js
// api/bookings.js
export async function GET(request, { env }) {
  const { results } = await env.DB.prepare("SELECT id, name, day FROM bookings ORDER BY day").all();
  return { bookings: results };                       // any value is sent as JSON
}
export async function POST(request, { env }) {
  const { name, day } = await request.json();
  if (!name || !/^\d{4}-\d{2}-\d{2}$/.test(day ?? "")) return Response.json({ error: "name and day are required" }, { status: 400 });
  const r = await env.DB.prepare("INSERT INTO bookings (name, day) VALUES (?, ?)").bind(name, day).run();
  return Response.json({ id: r.meta.last_row_id }, { status: 201 });
}
```

- What the code gets (`env.DB`, `env.STORAGE`, `env.AUTH`, settings, `server.js`, outgoing
  requests): read `references/app-runtime.md`.
- Pages and `GET` routes that are the same for every visitor: add
  `Cache-Control: public, s-maxage=60` so repeat visits skip the code (app-runtime: Speed).
- Accounts or private data: `references/app-sign-in.md`.
- Uploads and files: `references/app-storage.md`.
- "Every morning", webhooks: `references/app-schedules.md`.
- Next.js, Vite, TypeScript, packages: `references/app-frameworks.md`.
- Tables, SQL, which database: `references/app-database.md`.

Make it look designed, never a default: read `references/app-design.md` before you write the first
page (pick a direction, a hero with art, chips over dropdowns, designed empty and success states).

Rules that always apply: mobile first and light by default (see `references/page-ready.md`); validate every
input on the server; bind SQL values with `?`; check the signed-in user on the server in every
route that touches their data; secrets in `secrets`, never in files.

## 3. Deploy

- Next.js, Vite, TypeScript or packages: send the source and it's built on WarpCloud's side
  (a Vite or Astro site with no server code can be built here: see `references/app-frameworks.md`).
- Small apps (and a framework project's source): `deploy` with `files` and each file's `content`.
- Many or big files (images, fonts): `upload` first, send the files (share guide, "Sending
  files"), then `deploy` with `batch`.
- New app: send `name`, `project`, `database` and `for` exactly as agreed in the plan, plus the
  plain settings and `secrets`. Existing app: send `app` and the **whole** new set of files.

## 4. Check it works (done means live)

1. If `deploy` says it's building, call `logs` with the app until the build is done (a minute
   or two). A failed build keeps the version before it live; fix it and deploy again.
2. Open the URL and call the API once (a POST with test data, then delete the test row with
   `sql`). Use any HTTP client you have, or your web fetch tool. If your sandbox can't reach the address, say so and
   ask the person to open it, then read `logs`.
3. "The code didn't start" or a failing call: read `logs` (`problems: true`), fix, deploy again.
4. Schedules: `run_schedule` now, then `logs`. Don't wait for the clock.

Never say it works because it ran locally, and never hand over a localhost address.

## 5. Hand over

The URL, one line on what it does, then the Settings lines from the reply (project, database,
who can open, sign-in, settings and secret names, schedules, Storage) and where to change them.
The person sees the app in their WarpCloud too: runs, errors, tables, versions, schedules, files.

## Changing an app later

- **Files you don't have in this chat** (another chat, or a copy of a template): `app_files`
  first. It returns the text files as data (more pages with `from`) and every file's path, size
  and sha256. Write the files to a folder, edit, then `upload` the whole set (files you didn't
  touch, like images, by their path, size and sha256: they're stored already) and `deploy` with
  `app` and the batch. Never rewrite an app from memory: you'd lose what's there.
- Settings or secrets only: `deploy` with `app` and the plain settings or `secrets` (null removes one).
- Account secrets (a key saved once for several apps): see "Account secrets" below.
- Data: `sql` (see `references/app-database.md`). Ask before deleting or changing data in bulk.
- Broken: `logs` with `problems: true`. A bad deploy: `update_app` with `pinned_version` set to
  the last good version puts it back at once; `pinned_version: null` after the fix.
- Offline and back: `update_app` with `offline: true` / `false` (data and files stay).
- New address, name, project, who can open it, who may sign in: `update_app` (old addresses
  keep forwarding). Ask before `public`.
- Templates (Copy to my cloud), using or making one: `references/app-templates.md`.

## Account secrets

A key the person uses in several apps (OPENAI_API_KEY, RESEND_API_KEY) can be saved once on the
account with `account_secrets`, instead of in each app. `account` lists the names (never values).

- **Which apps get it** is the person's choice: the apps picked (`apps`, the default: none until
  picked) or every app, now and later (`all_apps: true`; confirm first, because copies of other
  people's templates would get it too).
- **From the app's side:** `account_secrets: { OPENAI_API_KEY: true }` on `deploy` (new or
  existing app), `update_app` or `copy`; `false` stops it.
- **The app's own secret wins** over the account's of the same name. To switch an app to the
  account's, remove its own (`secrets: { NAME: null }`) once the person agrees.
- A change to an account secret reaches every app using it at once: no deploy.
- When an app needs a key: if the account has it, ask "Use your account's OPENAI_API_KEY for this
  app?"; if not, ask for the key, and when another app of theirs needs the same one, offer to save
  it on the account. Never invent a value, never echo one back.
- The code reads it like any secret: `env.OPENAI_API_KEY`.

## Not yet

Say so plainly if asked: an app's database takes no outside connections (no connection string: use `sql` or an API
route); sign-in is Google or an email code only; no preview address before a version goes live
(deploy a second app named `<name>-test` to try something risky).
