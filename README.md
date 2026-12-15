# WarpCloud plugin

WarpCloud is a personal cloud for you and your AI. Launch apps with their own address, database
(SQLite or Serverless Postgres), Storage, sign-in and schedules, or forms with no code. Share files,
pages and folders as live links. From any chat.

## Install

**Claude Code**

```
/plugin marketplace add shobz-services/warpcloud-plugin
/plugin install warpcloud@warpcloud
```

Then run `/mcp` and sign in. No key needed.

**Codex**

```
codex plugin marketplace add shobz-services/warpcloud-plugin
```

Or connect the server alone: `codex mcp add warpcloud --url https://mcp.warpcloud.co/mcp`, then
`codex mcp login warpcloud`.

**Claude, ChatGPT, Gemini, Grok, Grok Build, OpenCode, Cursor and other apps:** see https://app.warpcloud.co/connect.

## What's inside

- `plugin/skills/warpcloud`: one skill with references and scripts, for building, launching and sharing.
- `plugin/commands`: `/launch`, `/share`, `/status`, `/setup`.
- The MCP server: `https://mcp.warpcloud.co/mcp` (sign-in with OAuth).

Website: https://warpcloud.co · Privacy: https://warpcloud.co/privacy · Terms: https://warpcloud.co/terms

MIT licensed (see `LICENSE`).
