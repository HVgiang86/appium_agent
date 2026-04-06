# Per-Project MCP Appium Config Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Rewrite Step 3 of `mobile-appium-init` to ask for port and write a project-level `.mcp.json` instead of patching the global `~/.claude/settings.json`.

**Architecture:** Single skill file change. Init skill prompts user for Appium port, writes/merges `.mcp.json` at the current working directory. Claude Code's native project-level MCP override handles the rest.

**Tech Stack:** Markdown skill file, bash (Python one-liner for JSON merge if `.mcp.json` already exists)

---

### Task 1: Rewrite Step 3 and update Step 5 in `mobile-appium-init/SKILL.md`

**Files:**
- Modify: `skills/mobile-appium-init/SKILL.md`

- [ ] **Step 1: Read the current file**

Open `skills/mobile-appium-init/SKILL.md` and locate:
- Step 3 (lines ~49–76): the block starting with `### Step 3 — Configure MCP in Claude Code Settings`
- Step 5 (lines ~89–104): the confirmation block, specifically the line `✓ MCP config: added to ~/.claude/settings.json`

- [ ] **Step 2: Replace Step 3 entirely**

Replace the entire `### Step 3 — Configure MCP in Claude Code Settings` block with:

```markdown
### Step 3 — Configure MCP for this project

Ask the user:
> "Appium port for this project? (press Enter for default: 4723)"

Wait for input. If the user presses Enter without typing, use `4723`.

Then write `.mcp.json` to the **current working directory** using this logic:

- If `.mcp.json` does NOT exist, create it with the full content below.
- If `.mcp.json` already exists, read it first, then update only the `mcpServers.appium` key — preserve all other keys.

Target content of the `appium` block (PORT = value entered above):

```json
{
  "mcpServers": {
    "appium": {
      "type": "stdio",
      "command": "npx",
      "args": ["-y", "@gavrix/appium-mcp@latest"],
      "env": {
        "APPIUM_HOST": "localhost",
        "APPIUM_PORT": "<PORT>"
      }
    }
  }
}
```

Use this Python one-liner to merge safely when the file already exists:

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
```

- [ ] **Step 3: Update the confirmation line in Step 5**

In the Step 5 block, replace:
```
✓ MCP config: added to ~/.claude/settings.json
```
with:
```
✓ MCP config: .mcp.json written at <current dir> (APPIUM_PORT=<port>)
```

- [ ] **Step 4: Verify the file renders correctly**

Read back `skills/mobile-appium-init/SKILL.md` and confirm:
- Step 3 no longer references `~/.claude/settings.json`
- Step 3 contains the Python merge one-liner
- Step 5 shows the new confirmation line
- All other steps (1, 2, 4) are unchanged

- [ ] **Step 5: Commit**

```bash
git add skills/mobile-appium-init/SKILL.md
git commit -m "feat: write per-project .mcp.json with user-supplied port in init skill"
```

---

### Task 2: Update the plugin-level `.mcp.json`

**Files:**
- Modify: `.mcp.json` (repo root)

The repo-level `.mcp.json` is copied into plugin installs via `install.sh`. It currently hardcodes port 4723. This is fine as a shipped default (init overwrites it at project setup time), but add a comment header so users understand its role.

- [ ] **Step 1: Update `.mcp.json` to clarify it's a default**

Replace the current content of `.mcp.json` with:

```json
{
  "_comment": "Default config — overwritten by /mobile-appium-init with your project's Appium port",
  "mcpServers": {
    "appium": {
      "type": "stdio",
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

- [ ] **Step 2: Commit**

```bash
git add .mcp.json
git commit -m "docs: mark .mcp.json as default, overwritten by init skill"
```
