# Design: Per-Project MCP Appium Config

**Date:** 2026-04-06
**Status:** Approved

## Problem

The current `mobile-appium-init` skill writes Appium MCP config to the global `~/.claude/settings.json` with hardcoded `APPIUM_PORT: 4723`. When running multiple projects in parallel on different ports, users must manually edit the global config each time — a significant friction point.

## Goal

Make Appium port configurable per-project by writing a project-level `.mcp.json` during init, using Claude Code's native project-level MCP override mechanism.

## Scope

- Rewrite Step 3 of `mobile-appium-init/SKILL.md` to write `.mcp.json` at the project root
- Remove the global `~/.claude/settings.json` write from init
- Update Step 5 confirmation message

Out of scope: remote host support, auth tokens, non-localhost configs.

## Design

### Flow

```
/mobile-appium-init
  └── Step 3 (new):
        1. Ask: "Appium port? [4723]"
        2. User enters port (Enter = 4723 default)
        3. Write/update .mcp.json in current working directory
        4. Notify user to restart Claude Code
```

### Generated `.mcp.json`

```json
{
  "mcpServers": {
    "appium": {
      "type": "stdio",
      "command": "npx",
      "args": ["-y", "@gavrix/appium-mcp@latest"],
      "env": {
        "APPIUM_HOST": "localhost",
        "APPIUM_PORT": "<user-entered port>"
      }
    }
  }
}
```

This file is written to the current working directory (project root where Claude Code is opened). If `.mcp.json` already exists, only the `appium` block is updated — other MCP servers are preserved.

### Why project-level `.mcp.json`

Claude Code natively supports project-level `.mcp.json` that overrides global settings. Each project directory has its own config, committed to git or gitignored per team preference. No extra tooling required.

### Constraint

MCP servers start when Claude Code loads. After init writes `.mcp.json`, the user must restart Claude Code once. This is a fundamental MCP protocol constraint, not specific to this design.

## Changes Required

### `skills/mobile-appium-init/SKILL.md`

**Step 3 — replace entirely:**

```markdown
### Step 3 — Configure MCP for this project

Ask the user:
> "Appium port for this project? (press Enter for default: 4723)"

Wait for input. If empty, use 4723.

If `.mcp.json` exists in the current directory, read it first to preserve other MCP servers.

Write `.mcp.json` to the current working directory with the appium block using the entered port.

If `.mcp.json` already existed, merge — update only the `mcpServers.appium` key.

Confirm to the user:
> ".mcp.json written with APPIUM_PORT=<port>"
> "You must restart Claude Code for this MCP config to take effect."
```

**Step 5 — update one line:**

```
✓ MCP config: .mcp.json written at <current dir> (port <port>)
```

### No other files change

Orchestrator, agents, and all other skills are unaffected — they continue using MCP tools as-is. Claude Code automatically loads the correct `.mcp.json` per project.

## Success Criteria

- Running `/mobile-appium-init` in project A (port 4723) creates `<project-a>/.mcp.json` with port 4723
- Running `/mobile-appium-init` in project B (port 4724) creates `<project-b>/.mcp.json` with port 4724
- Re-running init in the same project updates the port without losing other MCP server entries
- After restart, Claude Code uses the correct Appium port for each project
