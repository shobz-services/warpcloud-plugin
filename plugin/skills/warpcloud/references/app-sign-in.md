# Sign-in for an app's users: `env.AUTH`

Every app with code has sign-in built in: on the app's address, people continue with Google or
enter their email and get a code, and stay signed in for 30 days. No passwords, no user table to
build, no Google project or email service to set up. Use it whenever the app has accounts
("members only", "each person sees their own bookings", "only my team can post"); never store
passwords yourself.

- `await env.AUTH.user(request)` → `null`, or `{ id, email, since }`. Pass `request`,
  `request.headers`, or Next.js's `await headers()`.
- `return env.AUTH.signIn(request)` when someone must sign in: a page visit goes to the sign-in
  page and comes back to the same address after; a `fetch` call gets `401 { error, signIn }`.
- Links for the page: `env.AUTH.signInUrl("/after")` and `env.AUTH.signOutUrl("/")`. The
  sign-in pages are ours; don't make your own.
- Keep each person's rows by `user.id` (it never changes; their email could). Check the user on
  the server in every route that reads or writes their data, not only in the page.
- **Ask in the plan** who may sign in: anyone with an email (the default), or a list. A list:
  `update_app` with `sign_in: ["ana@example.com", "@acme.com"]` (`null` opens it again). People
  taken off the list are signed out at once.
- `app_users` lists who signed in (email, first and last visit); `remove` signs someone out
  everywhere. Ask before removing anyone.
- An "admin" view for the owner: compare `user.email` with a setting (`env.OWNER_EMAIL`) on the
  server.
- This is for the app's users. `for: "me"` is different: only the person who owns the app can
  open it at all.

```js
// api/notes.js: each person's own notes
export async function GET(request, { env }) {
  const user = await env.AUTH.user(request);
  if (!user) return env.AUTH.signIn(request);
  const { results } = await env.DB.prepare("SELECT id, text FROM notes WHERE user_id = ? ORDER BY id DESC").bind(user.id).all();
  return results;
}
export async function POST(request, { env }) {
  const user = await env.AUTH.user(request);
  if (!user) return env.AUTH.signIn(request);
  const { text } = await request.json();
  if (typeof text !== "string" || !text.trim() || text.length > 2000) return new Response("Write a note first.", { status: 400 });
  await env.DB.prepare("INSERT INTO notes (user_id, text) VALUES (?, ?)").bind(user.id, text.trim()).run();
  return { ok: true };
}
```

```tsx
// Next.js: app/dashboard/page.tsx
import { headers } from "next/headers";
import { redirect } from "next/navigation";
import { env } from "@app/env";
export const dynamic = "force-dynamic";

export default async function Dashboard() {
  const user = await env.AUTH.user(await headers());
  if (!user) redirect(env.AUTH.signInUrl("/dashboard"));
  return <p>Signed in as {user.email}. <a href={env.AUTH.signOutUrl("/")}>Sign out</a></p>;
}
```

Not yet: Apple, Microsoft or other sign-in buttons, and an app-specific Google project (Google
shows WarpCloud's name on its consent screen).
