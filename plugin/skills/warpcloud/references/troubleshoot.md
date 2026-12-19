# When something goes wrong

Every tool error says what happened and what to do next. Read it, follow its hint, and tell the
person in plain words, without blame and without jargon. Fix what you can yourself; ask only for
what needs them.

| What you see | What it means | Do this |
| --- | --- | --- |
| The upload command can't connect, or times out | Your sandbox's network blocks the upload host | Send text files inline (`share` / `deploy` `files` with `content`, up to 10 MB a call). For big files, ask the person to allow the host the tool named in their AI app's network settings, or drop the files in the web app |
| Can't open a `*.warpcloud.link` address from your sandbox | Same network block | Check with `read`, `logs` or your web fetch tool; or ask the person to open it |
| "Sign in again", 401 on every tool | The connection expired | Ask the person to sign in again: `/mcp` in Claude Code, `codex mcp login warpcloud` in Codex, Connect in the app's connector settings elsewhere |
| `deploy` says it's building | A `package.json` project sent as source | `logs` with the app until it's done; next time build it here (`references/app-frameworks.md`) |
| "made by an older build script" or ".build.json isn't one the build script wrote" | Output from an old copy of the script, or built another way | Fetch the script again, build, upload the whole output folder |
| Build failed | The source didn't build | `logs` shows the last lines and the problem; the version before stays live. Fix, deploy again. Free has 20 builds a day |
| "Its code didn't start" | It throws while loading (a bad import, a native package, top-level code that needs a request) | `logs` with `problems: true`; fix; deploy again. Visitors see an error page until then |
| An API route answers 500 | The handler threw | `logs` shows what it printed and threw, with the version |
| 405 | The route file doesn't export that method | Export `GET`, `POST`… |
| A schedule "failed" | The run threw, or its path answered 4xx/5xx | `run_schedule`, then `logs` |
| `fetch()` in the app answers 429 | Its outgoing request limit (1,000 a minute on Free) | Batch or space the calls |
| "Too many changes", 429 from a tool | A burst of writes | Wait a minute and try again; don't loop |
| Live-link limit reached | Free has 10 links others can open | Offer: make old ones `for: "me"` (they don't count), `unshare` some (ask first), or a paid plan |
| Storage full | The plan's storage is used | `list` shows usage; offer to remove old versions or links (ask first), or a paid plan |
| An app address "is taken" | Someone else has that name | Offer another name, or the same name with their handle (`bookings-<handle>`), which is always theirs |
| "address_needed": their own address isn't picked | It's asked the first time something lives on it, not at sign-up | Ask which name they want (`account` suggests one), `choose_address`, then try again |
| "Paid plans" (viewers, project subdomain, a second own domain) | Not on their plan | Offer what Free has (a password; a path address) or the upgrade |
| Domain "waiting for DNS" or "it points to …" | The DNS record isn't right yet | Relay the record exactly as `connect_domain` gives it; check again when they say it's added (DNS can take up to a day) |
| A link answers 401 | It has a password or named viewers | Ask the person for the password, pass it to `read` |
| "No longer shared" | It was taken offline | `update` with `restore: true` if it's theirs and they want it back |
| A link or app was taken down | It broke WarpCloud's content rules, or is being reviewed | Tell the person; they can write to support@warpcloud.co |

## How to debug an app

1. Reproduce: call the route on the live URL with `curl -sS -i` (or your web fetch tool).
2. `logs` with the app (`problems: true` for errors only): each entry has the version, the
   request, what it printed and the error.
3. Look at the data with `sql` if the bug is in what it stores.
4. Fix the files, `deploy` with `app` and the whole set (`app_files` first if they aren't in this
   chat), and check the live URL again.
5. A deploy that broke it: `update_app` `pinned_version` with the last good version puts it back
   at once while you fix it.

Never guess that it works: check the live URL after every fix.
