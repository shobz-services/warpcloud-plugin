# Next.js, Vite and packages

These need a build before they go live.

1. **Send the source** with its package list (and its pinned versions list, if there is one), and it's built
   on WarpCloud's side. Never send the downloaded packages folder, build output, or files that hold secret values.
   `deploy` answers at once ("Building…"); the build takes a minute or two, and the version before
   it stays live meanwhile. Call `logs` with the app to follow it: it shows the build's last lines
   while it runs, and why it failed if it did.
2. **A Vite or Astro site with no server code** (no `api/` or `server.ts`) can be built here
   instead, with the project's own `build` script (after fetching its packages). Deploy
   its output folder (`dist`, or what the build prints) as the app's files, with `spa: true` for a
   single-page app: it's served as it is, and it doesn't count toward the plan's builds a day.

- **Next.js** (a `next` dependency): App Router with server components, server actions, route
  handlers (`app/api/…/route.ts`) and `middleware.ts`; or the Pages Router
  (`getServerSideProps`, `pages/api`). Every page renders on each request. Reach the app's
  database, files and settings with:

  ```ts
  // app/notes/page.tsx
  import { env } from "@app/env";   // added at build time: not a package to fetch
  export const dynamic = "force-dynamic";   // pages that read data

  export default async function Notes() {
    const { results } = await env.DB.prepare("SELECT id, text FROM notes ORDER BY id").all();
    return <ul>{results.map((n) => <li key={n.id}>{n.text}</li>)}</ul>;
  }
  ```

  Code that reads settings and secrets the usual Node way (from the process) gets them too. Images are served as they are (`next/image`
  doesn't resize them). `revalidate` timers don't refresh pages in the background: to keep a page
  for everyone, send `Cache-Control: public, s-maxage=N` (app-runtime: Speed).
- **Vite, Astro, or any `build` script**: it runs, and its output folder (`dist`, `build` or
  `out`) is served. A single-page app's routes show `index.html`. Server code goes beside it as
  `api/*.ts` or `server.ts`.
- **TypeScript and packages in server code** (`server.ts`, `api/*.ts`, with the project's
  package list): bundled into the app. The handler's second argument holds the settings, secrets,
  database and Storage; `import { env } from "@app/env"` works too.
- Packages must be plain JavaScript or WebAssembly: ones with native binaries don't run (use
  `bcryptjs`, not `bcrypt`; resize images in the browser, not with `sharp`).
- A server that calls `listen()` (Express, Fastify, Koa) doesn't run as it is: move its routes
  into `api/` files, or into one `server.ts` fetch handler (Hono is a close fit).
- Database libraries that need a connection string (Prisma, pg Pool, Sequelize, TypeORM,
  better-sqlite3) don't work: use `env.DB`, or Drizzle through it (see `references/app-database.md`).
- A build on WarpCloud's side that fails keeps the version before it live. Read the problem in
  `logs`, fix the source, deploy again. Free plans get 20 of those a day; a site built here with
  its own build script doesn't count.
