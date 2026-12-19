# Deliver to a client

A delivery is one link the client opens on any device: a calm page that says what's in it, with each
file one tap away. The client never signs up. Each client gets their own project and address
(`maya.<links>/acme/`), so they only ever see their own work.

## Steps

1. **Find or make the client's project.** Check the person's projects (`account` or
   `list_projects`). If there's none for this client, agree its address first (`create_project`
   with `check: true`, then one line: "I'll put it at maya.warpcloud.link/acme/. OK?"; see
   `references/projects-and-domains.md`), then create it with `for: "client"`: its front page lists every
   delivery, newest first. Ask once whether to lock the client area: their emails as `viewers` on
   `update_project` (or `"@client.com"`; paid plans), or a `password` (see `references/access.md`). Either way
   the client gets in once for everything in the project, and with viewers `stats` says who at
   the client opened what.
2. **Gather the files.** Use clean, human file names: `Acme-logo-round-2.pdf`, not `final_v3_FINAL.pdf`.
   Put them in one folder.
3. **Write a `README.md` for the folder.** It becomes the cover above the files: a heading
   ("Logo round 2"), one short paragraph on what this is, and what you need from the client
   ("Reply with your pick by Friday").
4. **Upload everything.** Hash each file, call `upload` with the folder paths, and send the files
   with the share guide's commands ("Sending files": big videos and archives go in parts).
5. **Share the folder once** with the batch `upload` returned, `project: "<client slug>"` and `for: "client"`.
   It opens as a designed folder: the README on top, then the files with sizes and downloads.
6. **Hand over.** Give the person the link, its Settings lines (project, who can open it,
   comments, Approve, their emails) and a two-sentence note to send the client, in their voice.

For a single file, share it on its own into the client's project.

`for: "client"` turns on two things. **Comments**: the client clicks the exact spot they mean (a
page, a slide, a moment in a video, a cell, a point on a picture) and writes there; others can reply,
and the person hears about it by email: by default one email an hour at most, covering all their
links. **Approve or Suggest changes** sit at the bottom of the link, as in Figma: Approve is the
sign-off, and suggesting changes needs a comment (their pinned ones, or a note that becomes one). A
decision emails the person at once ("Priya approved Logo round 2"), with any comments waiting. They
can change their review later. The person picks how these emails come (one an hour, as it happens,
or none) under Emails in the web app; you can't change it for them. Opens send no email: `stats` and
the link's page show who opened it.
Say it in the hand-over note: "Comment right on anything you'd change and press Suggest changes,
or Approve when it's good." Turn either off with `comments: false` or `approvals: false`.

**Asking for a review by email** ("send it to Priya for sign-off", "ask Raj and Priya to review it"):
send `review` with their emails to `update` (right after sharing, or any time), plus a short `message`
in the person's voice. Each gets an email with the link and Approve and Suggest changes on it; they
need no account. The link then shows who it's still waiting on ("still waiting on raj@acme.com"),
and so do `stats` and `list`. On a link shared with named people, only people on its list can be asked.

When the person asks whether the client has looked or decided, call `stats` with the link: it says
who opened it, when, what was downloaded, and each person's review. `list` shows where each delivery
stands ("approved by Priya", "changes suggested by Raj", "3 open comments"). After a new round it
says "changed since Priya approved v2" until people review it again. For what the client said, call
`comments` with the link (or without one, for every link's open comments).

## The next round

When the client asks for changes, **update the same link** with `update` and the new files, so the
link they bookmarked always shows the latest round. A new round starts with no decisions: Approve
asks again for the new version. When the person wants the reviewers to look again, send `review`
with the same people and a `message` saying what changed ("Round 2: prices fixed, logo bigger"),
in the same `update` as the new files. The reviewers see "Changed since Priya approved v2" and can
open **what changed**: `<link>/_compare` lines the two rounds up (text and code line by line with the
changed words marked, pictures with a slider, PDF/Word/PowerPoint pages with the changed parts
marked, a folder file by file, a website's pages with changed text outlined). Give the person that
address when they want to show the client the difference (`?from=2&to=3` for two rounds). Turn on
`show_versions: true` when everyone with the link should also browse earlier rounds
("v3 · 2 earlier"). Start a new link only for genuinely new work.

**Working through comments** ("fix what Priya said", "go through the feedback"):

1. Call `comments` with the link. Each comment says where it is ("Page 3", "Slide 2", "At 0:42",
   "Cell B4 on Budget"; on a website, the page and the element: "On /pricing (element … > h1)"; in a
   folder, the file first: "logos/round-2.pdf · Page 3") and
   the version it was left on, with its id and any replies.
2. Make the changes in the files. Skip anything unclear or that the person should decide, and say so.
3. `update` the link with the new files, `resolve` with the ids of the comments this round fixes,
   and a short `resolve_note` ("Warmer ember, logo moved down."). Each is resolved in the new version
   and the people who left them get an email saying so.
4. Tell the person what you fixed and what's still open. To answer a question without a new round,
   use `comment` with `action: "reply"` (written as the person would, since it's signed as them).

If the person says to let the client know, send `notify: true` (and a short `message` in their
voice, e.g. "Bigger logo, as you asked"): everyone the link is shared with by email, and anyone who
approved or commented and left an email, gets one email with the link. Without `notify`,
updates are quiet. Notices go at most once every ten minutes per link.

To prepare a round before the client sees it, `update` with the new files and `pinned_version` set
to the round they're on; when the person says it's ready, `update` with `pinned_version: null`. If a
round went out by mistake, `pinned_version` with the earlier round puts it back at once.
