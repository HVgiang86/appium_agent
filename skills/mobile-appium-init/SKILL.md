---
name: mobile-appium-init
description: Initialize the Mobile QA Automation environment — installs @gavrix/appium-mcp, configures Claude Code MCP settings, and scaffolds the /appium_agent/project/ directory structure
---

# Mobile QA Init

Use this skill when the user runs `/mobile-appium-init` or when the Orchestrator detects that `/appium_agent/project/` does not exist.

## What This Skill Does

1. Checks prerequisites
2. Installs `@gavrix/appium-mcp` if not present
3. Writes project-level `.mcp.json` with user-supplied Appium port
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

### Step 3 — Configure MCP for this project

Ask the user:
> "Appium port for this project? (press Enter for default: 4723)"

Wait for input. If the user presses Enter without typing, use `4723`.

Then write `.mcp.json` to the **current working directory** using this logic:

- If `.mcp.json` does NOT exist, create it with the full content below.
- If `.mcp.json` already exists, read it first, then update only the `mcpServers.appium` key — preserve all other keys.

Use this Python one-liner to merge safely (replace `<PORT>` with the value entered above):

```bash
python3 -c "
import json, sys
path = '.mcp.json'
port = sys.argv[1]
try:
    with open(path) as f:
        cfg = json.load(f)
except FileNotFoundError:
    cfg = {}
cfg.setdefault('mcpServers', {})['appium'] = {
    'type': 'stdio',
    'command': 'npx',
    'args': ['-y', '@gavrix/appium-mcp@latest'],
    'env': {'APPIUM_HOST': 'localhost', 'APPIUM_PORT': port}
}
with open(path, 'w') as f:
    json.dump(cfg, f, indent=2)
print('written')
" "<PORT>"
```

After writing, confirm:
```
✓ .mcp.json written at ./ with APPIUM_PORT=<PORT>
  You must restart Claude Code for this MCP config to take effect.
```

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
✓ MCP config: .mcp.json written at <current dir> (APPIUM_PORT=<port>)
✓ Project directory: /appium_agent/project/ created

NEXT STEPS:
1. Start Appium server:  appium server --port <port>
2. Connect a device or start an emulator
3. Run: /mobile-appium "Test <feature name>"

NOTE: Restart Claude Code for MCP changes to take effect.
```
