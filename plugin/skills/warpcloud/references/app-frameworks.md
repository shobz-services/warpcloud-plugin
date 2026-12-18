# Next.js, Vite and packages

These need a build before they go live. Build here when you can: it's faster, you see the errors
at once, and it doesn't count toward the plan's builds a day.

1. **Your shell has Node 20 or newer** (`node -v`): run WarpCloud's build script on the project
   folder:
   `curl -fsSL https://app.warpcloud.co/tools/build-app.mjs -o /tmp/build-app.mjs && node /tmp/build-app.mjs <project folder>`.
   It builds a copy (the project isn't changed), the way WarpCloud would, into
   `<project>/.warpcloud/build`, and prints that folder's files as JSON. Pass that list as
   `upload`'s files, run its command, then `deploy` with its `batch` and nothing else from the
   project (`.build.json` must go with it). A build error is the project's own: fix it and run
   the script again. Use only this script: output you built another way isn't accepted.
2. **No Node, the script can't be fetched, or the upload host can't be reached**: send the
   project's **source** with its `package.json` (and its lockfile, if there is one), and it's
   built on WarpCloud's side. Never send `node_modules`, `.next`, `dist`, `.warpcloud` or `.env`
   files. `deploy` answers at once ("Building…"); the build takes a minute or two, and the version
   before it stays live meanwhile. Call `logs` with the app to follow it: it shows the build's
   last lines while it runs, and why it failed if it did.

- **Next.js** (a `next` dependency): App Router with server components, server actions, route
  handlers (`app/api/…/route.ts`) and `middleware.ts`; or the Pages Router
  (`getServerSideProps`, `pages/api`). Every page renders on each request. Reach the app's
  database, files and settings with:

  ```ts
  // app/notes/page.tsx
  import { env } from "@app/env";   // added at build time: no package to install
  export const dynamic = "force-dynamic";   // pages that read data

  export default async function Notes() {
    const { results } = await env.DB.prepare("SELECT id, text FROM notes ORDER BY id").all();
    return <ul>{results.map((n) => <li key={n.id}>{n.text}</li>)}</ul>;
  }
  ```

  Settings and secrets are also in `process.env`. Images are served as they are (`next/image`
  doesn't resize them). `revalidate` timers don't refresh pages in the background: to keep a page
  for everyone, send `Cache-Control: public, s-maxage=N` (app-runtime: Speed).
- **Vite, Astro, or any `build` script**: it runs, and its output folder (`dist`, `build` or
  `out`) is served. A single-page app's routes show `index.html`. Server code goes beside it as
  `api/*.ts` or `server.ts`.
- **TypeScript and npm packages in server code** (`server.ts`, `api/*.ts`, with a
  `package.json` listing the packages): bundled into the app. `env` is the handler's argument;
  `import { env } from "@app/env"` works too.
- Packages must be plain JavaScript or WebAssembly: ones with native binaries don't run (use
  `bcryptjs`, not `bcrypt`; resize images in the browser, not with `sharp`).
- A server that calls `listen()` (Express, Fastify, Koa) doesn't run as it is: move its routes
  into `api/` files, or into one `server.ts` fetch handler (Hono is a close fit).
- Database libraries that need a connection string (Prisma, pg Pool, Sequelize, TypeORM,
  better-sqlite3) don't work: use `env.DB`, or Drizzle through it (see `references/app-database.md`).
- A build on WarpCloud's side that fails keeps the version before it live. Read the problem in
  `logs`, fix the source, deploy again. Free plans get 20 of those a day; builds made here with
  the script don't count.
