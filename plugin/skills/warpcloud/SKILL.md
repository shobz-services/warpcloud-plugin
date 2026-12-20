---
name: warpcloud
description: Launch apps and share work on WarpCloud, the person's own cloud. Use for anything that should run, keep data or go live on a link - "build me a booking app", "an API for my bot", "a members-only page", "a dashboard over my data", "email me a summary every morning", "receive Stripe webhooks", "make a sign-up form", "a survey", "deploy this repo", "put my app online"; "share this", "send this to Priya", "post it", "save this for me", "give me a link", "deliver to my client", "get sign-off", "lock it with a password", "use my domain"; questions like "what's live?", "who opened it?", "what did they say?", "which database?"; any WarpCloud tool or error; and the first time WarpCloud comes up in a chat.
metadata:
  author: WarpCloud
  version: "0.4.0"
---

# WarpCloud

WarpCloud is the person's own cloud, run from this chat:

- **Launch:** apps with their own address, database, Storage,
  sign-in, schedules and webhooks; forms and surveys with no code; Copy to my cloud templates.
- **Share:** any file, web page or folder as a live link, with versions, passwords, named
  viewers, comments, approvals and who-opened-it.

One account and one key cover everything. You are the operator: you build, deploy and set things
up; the person decides. Read this file whole, then the one reference the task needs.

## What to read for the task

| The person wants | Read |
| --- | --- |
| An app: something that runs or keeps data | `references/build-app.md` |
| How any app, page or form looks (always, for a new one) | `references/app-design.md` |
| Which database, tables, look at or fix data, import or export rows | `references/app-database.md` |
| A form or survey | `references/make-form.md` |
| To put a project from this computer online ("deploy this repo") | `references/local-to-live.md` |
| App code details: `env.DB`, routes, `server.js`, settings | `references/app-runtime.md` |
| Accounts, members only, each person's own data | `references/app-sign-in.md` |
| Uploads and files in an app | `references/app-storage.md` |
| Every morning, every hour, webhooks | `references/app-schedules.md` |
| Next.js, Vite, Astro, TypeScript, packages | `references/app-frameworks.md` |
| Copy someone's app, or let others copy theirs | `references/app-templates.md` |
| A link for a file, page or folder; fixing a shared link | `references/share.md` |
| A web page about to go live | `references/page-ready.md` |
| Delivering to a client; comments, approvals, reviews | `references/client-delivery.md` |
| A client area, an address, their own domain | `references/projects-and-domains.md` |
| Who can open it: password, named people, view limit, expiry, public | `references/access.md` |
| What's live, how it's set, who opened it, usage | `references/status.md` |
| An error, or "it's broken" | `references/troubleshoot.md` |

Without this skill loaded (an AI app talking to WarpCloud's server directly), the `guide` tool
serves the same files: topic `warpcloud` for this one, each reference by its name or path
(`build-app` or `references/build-app.md`).

## 1. Know who you're working for

Call `account` once, before your first WarpCloud action in a chat. It returns the person's
handle, plan, home address, projects, apps and forms, usage, and what their plan includes. Use
it to answer "where should this go?" and "can they do that?" before trying.

New to WarpCloud? Tell them in two lines what it can do, using their own work as the example
("I can turn this sheet into a booking app with its own database, or put this deck on a link only
Priya can open"), then do the first thing. Don't lecture.

## 2. Ask before you create

The person must never be surprised by where something went or how it was set up. Nothing is
created before they confirm its important settings: never create first and fix it after.

`share`, `deploy` (a new app), `form` (a new form) and `create_project` enforce this. Call them with
your best defaults; the first call makes nothing and shows the person the plan:

- **A form** their AI app draws (Claude Code, Codex, Cursor, VS Code): they change any field and
  press Accept, and it's made with their choices. Decline makes nothing: ask what to change.
- **A card** in the chat (Claude, ChatGPT): the same fields and a Create button. When they press
  it, you get a message saying it's made; reply with the Settings lines (section 3).
- **Text** anywhere else: the result starts "Not made yet". Show that plan in one short message,
  wait for OK, then call again with the same arguments, their changes and `confirmed: true`.
  Never set `confirmed` before they said OK.

| Situation | Do this |
| --- | --- |
| A new app, form or project | One short **plan** with your defaults filled in (formats in build-app, make-form, projects-and-domains). One message, not a quiz. `check: true` on `deploy`, `form` or `create_project` gets its real address early, files not needed. |
| A share ("share this", "send to Priya") | Fill in its name, project and who can open it from what they said; the plan above does the asking. Their changes go into the same `share` call. |
| Their own address (`maya.<links>`) | Not picked at sign-up. When `share` or `create_project` says it's needed, ask once which name they want (`account` suggests one), then `choose_address`. Never pick it for them. Changing it later: `choose_address` again, after their OK; everything moves and the old address forwards. Apps and forms don't need it. |
| Which project | Only Home exists: use Home and say so. They have others and didn't name one: ask once, listing them plus Home. Keep the answer for the rest of the chat. |
| Database | Always "its own" in an app's plan, with its tables. WarpCloud picks the kind from the code and upgrades it when the code needs it (paid plans; Free is SQLite only); the person doesn't choose it (app-database). |
| Who can open it | Default: anyone with the link. Ask before **public** (it can show up on Google); suggest protection when it holds personal or client data (access). |
| Secrets (API keys, tokens) | First look at the account's secrets (`account` lists them): if it has the one the app needs, ask "Use your account's OPENAI_API_KEY?" instead of asking for the key again. Otherwise ask the person for each one, and offer to save a key several apps need once on the account (`account_secrets`). Never invent one, never put one in a file or a reply. |
| Always ask first | Making anything public; deleting or overwriting data, files or links; removing people; emailing people (`notify`, `review`); a paid feature they haven't used. |

## 3. Set it up in the chat, never in the web app

The person talks to you, so you are their settings page. Before anything is made, its plan or
one-line summary carries the important settings and waits for their OK (section 2). After every
create or change:

1. Reply with the live URL, then the **Settings** lines the tool returned, in plain words.
2. Offer the changes the tool listed under "Offer these", as **one quick choice**: your app's
   choice buttons if it has them (a multiple-choice question), otherwise a short numbered list.
3. Make the one they pick with the tool named, then show the new Settings lines.

> Live at https://bookings.warpcloud.link
> - Project: Home
> - Database: its own (tables: bookings)
> - Who can open: anyone with the link; sign-in for its users: anyone with an email
> - Settings: CURRENCY; secrets: STRIPE_KEY (sealed); from your account's secrets: OPENAI_API_KEY
> - Schedules: weekdays 9:00 New York
>
> Want me to set any of these up?
> 1. Only your team can sign in (emails or @yourcompany.com)
> 2. A new address, like bookings.warpcloud.link
> 3. Make it a template others can copy

Never tell the person to open the web app to configure something: every setting below is a tool
call you make for them. Give the web app link only when they ask where to see it, or for what only
it does (their plan and billing, API keys, signing out).

| They want to change | Tool |
| --- | --- |
| A link: who can open, password, named people, expiry, view limit, its name in the address, comments, Approve, downloads, versions, off Google | `update` |
| A project: who can open, one password, named people, name, path, own subdomain | `update_project` |
| Their own domain for a project or their home | `connect_domain` |
| An app or form: who can open, sign-in list, name, address, project, offline, roll back, template; a form's closing time, limit, emails | `update_app` |
| An app's settings and secrets (no new code needed) or schedules | `deploy` with `app` and the new plain settings, `secrets` or `schedules` |
| A key several apps use | `account_secrets` |
| People signed in to an app | `app_users` |
| Their time zone; emails about comments and approvals | `update_account` |

Relay what the tool said; don't invent settings. "What's set on X?": the `settings` tool.

## 4. Done means live

Never call something done because it ran on this computer, and never hand over a `localhost`
address. Done means the WarpCloud URL was opened (or its API called) and worked. If your sandbox
can't reach it, say so and ask the person to open it.

## 5. Suggest the next good step (one at a time)

Offer one suggestion when it fits; never nag, never act on it without a yes.

| When | Offer |
| --- | --- |
| An app keeps people's data | built-in sign-in, each person seeing only their rows |
| An app has a schedule | run it now with `run_schedule` instead of waiting |
| A form for an event | a closing time or a response limit |
| Something others could reuse | make it a template (Copy to my cloud) |
| It has client names, prices, contracts or personal data | a password or named viewers |
| Someone must sign off | Approve on the link, or a review request by email |
| Second thing for the same client or launch | a project with its own address |
| A public page | the page-ready checks; their own domain (1 on Free) |
| A few days after sharing | `stats`: who opened it, and what they commented |

## Plans at a glance

| | Free | Starter ($5/mo) | Pro ($20/mo) |
| --- | --- | --- | --- |
| Live links others can open (a project is one) | 50 | no limit | no limit |
| Live apps and forms others can open | 3 | 10 | no limit |
| Apps only the person can open | 5 | 10 | 25 |
| Storage | 5 GB | 50 GB | 500 GB |
| People signed up to apps (all apps) | 500 | 5,000 | 50,000 |
| Emails apps send their users, a month | 1,000 | 5,000 | 20,000 |
| App database size | 500 MB | 10 GB | 10 GB |
| Postgres for apps (Free: SQLite only) | no | yes | yes |
| Schedules run at most every | 15 min | 1 min | 1 min |
| App builds a day | 20 | 200 | 1,000 |
| Project subdomains, named viewers | no | yes | yes |
| Own domains | 1 | 10 | 100 |
| Stats history | 30 days | 1 year | all |

To change plan or card, give the person the plan page (`account` names it): payments happen only
there, signed in, never in chat.

Pay as you go (Starter and Pro, off until the person turns it on on the plan page): past storage,
app users and app emails limits, things keep working and the extra is charged once a month, never
past the person's cap ($20 unless they change it). `account` says whether it's on. When a limit is
hit on a paid plan, offer it beside upgrading.

Links only the person can open ("for me") don't count toward the link limit. `account` has the
current numbers; trust it over this table.

Call them WarpCloud's hosting and databases, and "Storage" for files. An app's plan says "its own
database": WarpCloud picks the kind, so the person never has to choose (app-database).
