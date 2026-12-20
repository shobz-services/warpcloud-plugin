# WarpCloud plugin

WarpCloud is a personal cloud for you and your AI. **Launch** apps with their own address,
its own database, Storage, sign-in and schedules, and forms with no code.
**Share** files, web pages and folders as live links with passwords, named viewers, comments,
approvals and stats. All from the chat.

The plugin brings two things:

- **The WarpCloud MCP server** (`https://mcp.warpcloud.co/mcp`): the tools.
- **The `warpcloud` skill**: how to use them well. It asks before it creates (project, database,
  who can open it), shows what it set up, and calls something done only when the live URL works.

## Install

No key needed anywhere: each app opens a WarpCloud page to sign in, then you choose **Allow**.

- **Claude Code:** add WarpCloud from Claude's plugin directory, then `/mcp`, choose `warpcloud` and
  sign in.
- **Claude, ChatGPT, Codex, Cursor, Gemini, Grok, OpenCode and other apps:** add the server
  `https://mcp.warpcloud.co/mcp` in the app's own connector or MCP settings, as its documentation
  describes, then sign in. The Connect page of your WarpCloud lists where that is in each app.
  Where the app doesn't load skills from servers, Claude reads the skill through the `guide` tool.

**Scripts and apps that can't sign in**: send a key as `Authorization: Bearer wc_…` (make one under
Keys).

## Where your data goes

Everything goes to WarpCloud, and nowhere else:

- **The WarpCloud server** (`mcp.warpcloud.co`): every tool call, with only what that call needs
  (a file, a form's questions, a setting).
- **WarpCloud's file storage**: files on disk are uploaded straight to it with the plugin's own
  `curl` command (in the share guide), to the short-lived addresses the `upload` tool gives, one
  per file.
- **Your live addresses** (`*.warpcloud.link`, or your own domain): Claude opens a new app or page
  once to check it works before calling it done.

Your files, apps, form answers and links stay in your WarpCloud until you delete them. See the
[privacy policy](https://warpcloud.co/privacy).

## Formats

This folder is one plugin in two formats: `.claude-plugin/plugin.json` and `.mcp.json` for Claude
Code, and `plugin.json` and `mcp.json` ([Agent Plugins](https://agent-plugins.org)) for Codex and
other apps. Both share `skills/`. The marketplaces are `.claude-plugin/marketplace.json` and
`.agents/plugins/marketplace.json` at the repository root.

## Commands

| Command | What it does |
| --- | --- |
| `/warpcloud:launch` | Build and launch an app or form: plan, deploy, check it live, hand over |
| `/warpcloud:share` | Share a file, page or folder as a link |
| `/warpcloud:status` | What's live, how it's set up, who opened it, usage |
| `/warpcloud:setup` | Check the connection and see what WarpCloud can do |

You don't need them: asking in plain words works the same.

## The skill

```
skills/warpcloud/
  SKILL.md            the rules every task needs (always read)
  references/         one guide per kind of work, read when the task needs it
    build-app.md  app-database.md  app-runtime.md  app-sign-in.md  app-storage.md
    app-schedules.md  app-frameworks.md  app-templates.md  make-form.md  local-to-live.md
    share.md  page-ready.md  client-delivery.md  projects-and-domains.md  access.md
    status.md  troubleshoot.md
```

It follows the [Agent Skills](https://agentskills.io) format, so any app that loads skills can
use it.
