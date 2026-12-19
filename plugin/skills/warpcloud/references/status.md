# What's live and how it's set

Answer from the tools, never from memory: settings change in the web app and in other chats.

| They ask | Call | Answer with |
| --- | --- | --- |
| "What do I have?", "what's live?" | `list` (add `project` for one project) | counts first ("7 of 10 shared links, 1.2 GB of 5 GB"), then the few that matter |
| "My plan?", "how much space?", "what can I do?" | `account` | plan, usage against limits, and what the next plan adds, if they're near a limit |
| "How is X set up?" (a link) | `read` with the link | who can open it, project, protection, version, comments, approvals, emails |
| "How is X set up?" (an app or form) | `list` (its line), then `sql` with only `app` for tables, `logs` for recent runs | address, database and tables, who can open it, sign-in list, settings and secret names, schedules and their last run |
| "Did they open it?", "how's my page doing?" | `stats` with the link, or without for everything (`days` sets the window) | see below |
| "What did they say?" | `comments` | see `references/client-delivery.md` |
| "Did the form get answers?" | `responses` | totals and what each question adds up to |
| "Who signed in to my app?" | `app_users` | emails and last visit |

## Showing settings

Use the Settings lines the tools return, in the person's words, one per line:

> Q3 report: https://maya.warpcloud.link/q3-report-7hx2mp
> - Project: Acme · version 3 (2 earlier, hidden from visitors)
> - Who can open: only ana@acme.com and ben@acme.com
> - Comments on (2 open) · Approve on: Priya approved v2, changed since
>
> Want me to change anything? I can add an expiry date, give it its own name like
> /q3-report, or turn on download.

Then offer the changes the tool listed, as one quick choice, and make the one they pick with
that tool. Don't send them to the web app to change a setting.

Leave out what isn't set. Never show a secret's value (you can't read them anyway): only its
name and whether it's set.

## Who opened it

- Lead with the sentence `stats` returns, then what matters: for a client delivery, whether the
  client opened it and when; for a public page, how many people and from where.
- Keep people and AI agents apart, as `stats` does: "opened by 4 people, and read twice by ChatGPT".
- Link previews (Slack, WhatsApp, LinkedIn…) mean the link was posted there, not that someone read it.
- For a link that asks for approval, say where it stands, person by person.
- Free keeps 30 days of history; say so if they ask for longer.

## Near a limit

When usage is close to the plan's limit (8 of 10 links, 4.5 of 5 GB), say so once with the
easy fixes: links only for them don't count, `unshare` old links (ask first), or a paid plan.
