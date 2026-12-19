# Schedules and webhooks

## Jobs on a schedule

For "every morning", "each hour", "on the 1st of the month": send `schedules` to `deploy` (or
put them in warp.json). Each is a cron line in **UTC** (5 fields: minute hour day month weekday):

- `{ "cron": "0 7 * * *" }` calls `scheduled` in server.js:

  ```js
  export default {
    async fetch(request, env, ctx) { /* … */ },
    async scheduled(event, env, ctx) {   // event.cron, event.scheduledTime (ms)
      const { results } = await env.DB.prepare("SELECT … WHERE day = date('now')").all();
      await fetch("https://api.example.com/send", { method: "POST", headers: { authorization: `Bearer ${env.MAIL_KEY}` }, body: JSON.stringify(results) });
    },
  };
  ```

- `{ "cron": "*/15 * * * *", "path": "/api/sync" }` POSTs `{ cron, scheduledTime }` to that
  route, which sees `schedule` in its context (null for visitors, who can't fake it):

  ```js
  export async function POST(request, { env, schedule }) {
    if (!schedule) return new Response("Not found", { status: 404 });
    return { ok: true };
  }
  ```

- **Ask the person's time zone** (or use the one `account` shows) and convert: "9 am in New York
  on weekdays" is `0 14 * * 1-5` in winter. Say the time back in their zone, not UTC.
- Free runs a schedule every 15 minutes at most; paid plans every minute. Up to 10 per app.
  `schedules: []` removes them; leaving it out keeps them.
- A run that throws, or a path that answers 4xx or 5xx, counts as failed.
- After deploying, test each with `run_schedule` and read `logs`: don't wait for the clock.

## Webhooks

A webhook is a route. Give the service the app's live URL with the path
(`https://…/api/stripe`), never a localhost or tunnel address.

- Read the raw body **once** with `await request.text()`, verify the sender's signature on that
  text with the signing secret (in `secrets`, never in files), then `JSON.parse` it.
- Answer within a few seconds (a 2xx); hand slow work to `waitUntil(promise)`.
- Store the event's id and skip ids you've seen: services retry.
- The app must be open to anyone with the link (the default): an app only the person can open
  (`for: "me"`) can't receive webhooks.

```js
// api/stripe.js: Stripe's "t=…,v1=…" signature, HMAC-SHA256 of `${t}.${body}`
export async function POST(request, { env, waitUntil }) {
  const body = await request.text();
  const sig = Object.fromEntries((request.headers.get("stripe-signature") ?? "").split(",").map((p) => p.split("=")));
  const key = await crypto.subtle.importKey("raw", new TextEncoder().encode(env.STRIPE_WEBHOOK_SECRET), { name: "HMAC", hash: "SHA-256" }, false, ["verify"]);
  const given = new Uint8Array((sig.v1?.match(/[0-9a-f]{2}/g) ?? []).map((h) => parseInt(h, 16)));
  // verify() compares in constant time; a string compare would leak the signature.
  const ok = given.length === 32 && (await crypto.subtle.verify("HMAC", key, given, new TextEncoder().encode(`${sig.t}.${body}`)));
  if (!ok || Math.abs(Date.now() / 1000 - Number(sig.t)) > 300) return new Response("Bad signature", { status: 400 });
  const event = JSON.parse(body);
  const seen = await env.DB.prepare("INSERT OR IGNORE INTO events (id) VALUES (?)").bind(event.id).run();
  if (seen.meta.changes) waitUntil(handle(env, event));
  return { received: true };
}
```
