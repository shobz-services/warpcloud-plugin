# WarpCloud plugin

WarpCloud is a personal cloud for you and your AI. Each project holds its apps, forms, portals for
clients, files and data. Launch and share from any chat, each at its own live link.

## Install

**Claude Code**

```
/plugin marketplace add warpcloudco/warpcloud
/plugin install warpcloud@warpcloud
```

Then run `/mcp` and sign in. No key needed.

**Codex**

```
codex plugin marketplace add warpcloudco/warpcloud
codex plugin add warpcloud@warpcloud
```

Or connect the server alone: `codex mcp add warpcloud --url https://mcp.warpcloud.co/mcp`, then
`codex mcp login warpcloud`.

**Claude (web, desktop, mobile)**: Settings, Connectors, Add custom connector, URL
`https://mcp.warpcloud.co/mcp`, then Connect and Allow.

**ChatGPT**: add a custom MCP server with the same URL and OAuth, then Allow.

**Grok Build**: `grok mcp add --transport http warpcloud https://mcp.warpcloud.co/mcp`.

**OpenCode**: `opencode mcp add warpcloud --url https://mcp.warpcloud.co/mcp`, then
`opencode mcp auth warpcloud`.

For the skill in apps that read `~/.agents/skills/` (Codex, Grok Build, OpenCode), copy
`plugin/skills/warpcloud` there.

**Gemini, Grok, Cursor and other apps:** see https://app.warpcloud.co/connect.

## What's inside

- `plugin/skills/warpcloud`: one skill, for building, launching and sharing. Its guides come from the server.
- `plugin/commands`: `/launch`, `/share`, `/status`, `/setup`.
- The MCP server: `https://mcp.warpcloud.co/mcp` (sign-in with OAuth).

Website: https://warpcloud.co · Privacy: https://warpcloud.co/privacy · Terms: https://warpcloud.co/terms

MIT licensed (see `LICENSE`).
