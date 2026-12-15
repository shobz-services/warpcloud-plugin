# Files: `env.STORAGE`

Keep files in Storage, not in the database. Keys are paths (`photos/2026/ana.jpg`); files are
private unless you say `public: true`.

```js
// api/photos.js: a visitor uploads a photo (the request body is the file)
export async function POST(request, { env }) {
  const type = request.headers.get("content-type") ?? "";
  if (!/^image\/(png|jpeg|webp|gif)$/.test(type)) return Response.json({ error: "Send a PNG, JPEG, WebP or GIF." }, { status: 415 });
  const key = `photos/${crypto.randomUUID()}.${type.split("/")[1]}`;
  const file = await env.STORAGE.put(key, request, { public: true, metadata: { by: "visitor" } });
  await env.DB.prepare("INSERT INTO photos (key) VALUES (?)").bind(file.key).run();
  return Response.json({ url: await env.STORAGE.url(file.key) }, { status: 201 });
}
```

- `put(key, value, { public, contentType, metadata })`: value is the request itself (a
  visitor's upload), text, bytes, a Blob or File, or a stream with `{ size }`. Returns
  `{ key, size, contentType, public, etag, uploadedAt, metadata }`. The same key replaces the file.
- `get(key)` → `null` or the file plus `text()`, `json()`, `arrayBuffer()`, `blob()`, `body`,
  and `response()` to hand it to a visitor as it is. `head(key)` without the bytes.
- `list({ prefix, cursor, limit })` → `{ files, cursor }` (cursor is null on the last page).
  `delete(key)` or `delete([keys])`.
- `url(key, { expiresIn })`: a public file's address (`/_storage/<key>` on the app's host), or
  a signed link to a private one (an hour by default, a week at most).
- Big uploads from the browser: `uploadUrl(key, { contentType, maxBytes })` →
  `{ url, method: "PUT", headers }`; the page PUTs the file straight there (up to 100 MB), then
  tells the API it's done.
- Store the key next to the row it belongs to, check type and size before saving, and choose
  the keys yourself (never the visitor's file name as is).
- Storage counts toward the person's plan; `put` throws a `StorageError` when it's full.
- The person (and you, with the `storage` tool) can list an app's files and delete some. Ask
  before deleting files they or their visitors may need.
