---
description: Build and launch an app or a form on WarpCloud, with its own address and database
argument-hint: what it should do, e.g. "a booking page that emails me each request"
---

Launch what the person describes on WarpCloud.

Use the warpcloud skill. Read `references/build-app.md` first, or `references/make-form.md` if
it's a form or survey, or `references/local-to-live.md` if it's a project on this computer.

1. Call `account` if you haven't in this chat.
2. Show one short plan with your defaults filled in (what it does, address, project, database
   and why, who can open it, sign-in, the settings and secrets it needs, schedules in the
   person's time zone). Wait for OK.
3. Build and deploy it. Then open the live URL (or call its API) and check it works. Never call
   a local run done, and never hand over a localhost address.
4. Hand over the URL and the Settings lines from the reply, and one next step worth offering.

If nothing was described, ask what it should do in one line, with two examples.
