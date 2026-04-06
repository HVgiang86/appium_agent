---
name: mobile-appium-init
description: Initialize the Mobile QA Automation environment — installs @gavrix/appium-mcp, configures Claude Code MCP settings, and scaffolds the /appium_agent/project/ directory structure
---

# Mobile QA Init

Use this skill when the user runs `/mobile-appium-init` or when the Orchestrator detects that `/appium_agent/project/` does not exist.

## What This Skill Does

1. Checks prerequisites
2. Installs `@gavrix/appium-mcp` if not present
3. Adds MCP config to `~/.claude/settings.json`
4. Creates `/appium_agent/project/` directory structure
5. Confirms readiness to user

## Step-by-Step Instructions

### Step 1 — Check Prerequisites

Run the following checks and report results to the user:

```bash
appium --version
```
If this fails: tell the user "Appium is not installed. Run: `npm install -g appium`" and stop.

```bash
node --version && npm --version
```
If this fails: tell the user "Node.js is required. Install from https://nodejs.org" and stop.

```bash
adb devices 2>/dev/null || echo "adb not found"
xcrun simctl list 2>/dev/null | head -5 || echo "Xcode tools not found"
```
Report what devices/simulators are available. This is informational — do not stop if none found.

### Step 2 — Install @gavrix/appium-mcp

```bash
npx -y @gavrix/appium-mcp@latest --version 2>/dev/null || echo "will install on first use via npx"
```

This confirms npx can fetch the package. The actual MCP server runs via `npx -y` on each session start.

### Step 3 — Configure MCP in Claude Code Settings

Read `~/.claude/settings.json`. Add the `mcpServers.appium` block if it does not already exist.

The target state of `~/.claude/settings.json` must include:

```json
{
  "mcpServers": {
    "appium": {
      "command": "npx",
      "args": ["-y", "@gavrix/appium-mcp@latest"],
      "env": {
        "APPIUM_HOST": "localhost",
        "APPIUM_PORT": "4723"
      }
    }
  }
}
```

**IMPORTANT:** Merge this into the existing settings — do not overwrite other keys (hooks, enabledPlugins, etc.).

After writing, verify:

```bash
cat ~/.claude/settings.json | python3 -m json.tool
```

If JSON is invalid, restore from backup and report the error.

### Step 4 — Create Project Directory Structure

```bash
mkdir -p /appium_agent/project/docs
mkdir -p /appium_agent/project/tests/pages
mkdir -p /appium_agent/project/tests/tests
mkdir -p /appium_agent/project/tests/utils
mkdir -p /appium_agent/project/reports
```

### Step 5 — Confirm Readiness

Report to the user:

```
✓ Appium: <version>
✓ @gavrix/appium-mcp: configured (npx @gavrix/appium-mcp@latest)
✓ MCP config: added to ~/.claude/settings.json
✓ Project directory: /appium_agent/project/ created

NEXT STEPS:
1. Start Appium server:  appium server --port 4723
2. Connect a device or start an emulator
3. Run: /mobile-appium "Test <feature name>"

NOTE: Restart Claude Code for MCP changes to take effect.
```
