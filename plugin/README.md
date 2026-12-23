# WarpCloud plugin

WarpCloud is a personal cloud for you and your AI. Everything lives in a project:
**apps** with a database, Storage, sign-in and schedules, **forms** with no code, **portals** where a
client finds files and apps behind one link, and **files** at links of their own, with passwords,
invited people, comments, approvals and stats. All from the chat.

The plugin brings two things:

- **The WarpCloud MCP server** (`https://mcp.warpcloud.co/mcp`): the tools.
- **The `warpcloud` skill**: how to use them well.

## You stay in charge

These wait for your own yes, which no AI can give for you: letting more people open something,
emailing people, answering in your name, deleting a project, and erasing data in bulk. You see exactly
what will happen first. Sharing and emails take one button in the chat; erasing opens a WarpCloud page.
Keys and passwords are typed on a private page, never in the chat.

Smaller deletions don't wait. An app, form, file or database can come back for 7 days. A portal, a saved
key, a comment or a few rows of data can't.

## Connect

No key needed anywhere: each app opens a WarpCloud page to sign in, then you choose **Allow**.

- **Claude Code:** add WarpCloud from Claude's plugin directory, then `/mcp`, choose `warpcloud` and
  sign in.
- **Claude, ChatGPT, Codex, Cursor, Gemini, Grok, OpenCode and other apps:** add the server
  `https://mcp.warpcloud.co/mcp` in the app's own connector or MCP settings, as its documentation
  describes, then sign in. The Connect page of your WarpCloud lists where that is in each app.
  Where the app doesn't load skills from servers, Claude reads the skill through the `guide` tool.

## Where your data goes

Everything goes to WarpCloud, and nowhere else:

- **The WarpCloud server** (`mcp.warpcloud.co`): every tool call, with only what that call needs
  (a file, a form's questions, a setting).
- **WarpCloud's file storage**: files on disk are uploaded straight to it as the share guide
  describes, to short-lived addresses, one per file.
- **Your live addresses** (`*.warpcloud.link`, or your own domain): Claude opens a new app or page
  once to check it works before calling it done.

Your files, apps, form answers and links stay in your WarpCloud until you delete them. See the
[privacy policy](https://warpcloud.co/privacy).

## Formats

This folder is one plugin in two formats: one for Claude Code, and one in the
[Agent Plugins](https://agent-plugins.org) format for Codex and other apps. Both share the same skill.

## Commands

| Command | What it does |
| --- | --- |
| `/warpcloud:launch` | Build an app or form, put it live and check it |
| `/warpcloud:share` | Share a file, page or folder at a link |
| `/warpcloud:status` | What's live, how it's set up, who opened it |
| `/warpcloud:setup` | Check the connection and see what WarpCloud can do |

You don't need them: asking in plain words works the same.

## The skill

`skills/warpcloud/SKILL.md` holds the rules every task needs. The detailed guides, one per kind
of work (building an app, its database, forms, sharing, client portals, access, fixing errors),
come from WarpCloud's server through the `guide` tool, so every AI app reads the same, current
version.

It follows the [Agent Skills](https://agentskills.io) format, so any app that loads skills can
use it.
