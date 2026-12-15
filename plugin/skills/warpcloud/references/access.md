# Who can open it

Every link, project, app and form has one answer to "who can open this?". Set it from what the
person said, show it after every change, and ask before the risky ones.

## The options

| Want | Link (`share` / `update`) | Whole project (`update_project`) | App or form |
| --- | --- | --- | --- |
| Only the person | `for: "me"` | `for: "me"` (front page) | `for: "me"` (they sign in on its address) |
| Anyone with the link | `for: "person"`, `client` or `team` | `for: "client"` | the default |
| Same as its project | leave `for` out on `share`; `follow_project: true` on `update` | | |
| Named people ("only Ana and Ben", "only @acme.com") | `viewers: [...]` (paid) | `viewers: [...]` (paid) | `update_app` `sign_in: [...]`, with sign-in in the code |
| A password | `password` | `password` | (use sign-in instead) |
| A few opens ("one look only") | `max_opens` | | |
| Until a date ("until Friday") | `expires_at` | | forms: `closes_at` |
| On Google | `for: "public"`: **ask first** | `for: "public"`: ask first | `for: "public"`: ask first |
| Offline for now | `unshare` (ask first); `update` `restore: true` brings it back | | `update_app` `offline: true` / `false` |

`null` removes a password, viewers, a view limit or an expiry.

A project's settings cover its front page and every link that follows it (one live link for all
of them). A link given other access with `for` keeps it whatever the project does.

## When to suggest protection

Offer once, in a line, when something holds client names, prices, contracts, personal data,
unreleased work or anything the person called private. Prefer **named people** when they know
who it's for (each person confirms their email with a code once, and `stats` then says who opened
it by name); a **password** otherwise, or on Free (named people need a paid plan). For an app
with people's data, offer **sign-in** so each person sees only their rows.

## Rules

- Ask before making anything public, and before taking anything offline.
- Passwords: tell the person to send it separately from the link (another message or a call).
  Never put it in the URL, the title or the shared content. Changing it signs out everyone who
  unlocked it before. Agents and scripts send it in the `X-Link-Password` header.
- Named people: the list you pass replaces the old one; someone taken off can't open it on their
  next visit. A whole client area: set `viewers` on the project.
- View limits: each visitor counts once and can come back for 12 hours; link previews in chats
  don't count. A rush at the last open can let a few extra in, so never promise "exactly once"
  for secrets (and never share secrets anyway). The person can always open their own link.
- Expiry: say the date and time back in the person's time zone.
- App sign-in lists: people taken off are signed out at once; `app_users` shows who signed in.
  Ask before removing anyone.

## Show it

After any change, say who can open it now in one line ("Only ana@acme.com and ben@acme.com can
open it; they confirm their email the first time"), plus what else is set (expiry, view limit).
