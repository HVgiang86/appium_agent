# Mobile Appium Plugin Install Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Rename all skill entry points from `mobile-qa` → `mobile-appium` and rewrite `install.sh` so the plugin is distributable via git clone + `./install.sh`.

**Architecture:** Git-based distribution. Users clone the repo and run `./install.sh`, which copies plugin files to `~/.claude/plugins/local/appium-mobile-qa` and upserts the entry in `installed_plugins.json`. Skill files are renamed so Claude Code exposes `/mobile-appium` and `/mobile-appium-init`.

**Tech Stack:** Bash, Python 3 (standard on macOS), Claude Code plugin system

---

### Task 1: Rename skill directories and top-level skill file

**Files:**
- Rename: `skills/mobile-qa.md` → `skills/mobile-appium.md`
- Rename: `skills/mobile-qa/` → `skills/mobile-appium/`
- Rename: `skills/mobile-qa-init/` → `skills/mobile-appium-init/`

- [ ] **Step 1: Rename the top-level orchestrator skill file**

```bash
mv skills/mobile-qa.md skills/mobile-appium.md
```

- [ ] **Step 2: Rename the orchestrator skill directory**

```bash
mv skills/mobile-qa skills/mobile-appium
```

- [ ] **Step 3: Rename the init skill directory**

```bash
mv skills/mobile-qa-init skills/mobile-appium-init
```

- [ ] **Step 4: Verify the new structure**

```bash
ls skills/
```

Expected output includes: `mobile-appium.md`, `mobile-appium/`, `mobile-appium-init/`, `setup/`, `agents/`

- [ ] **Step 5: Commit**

```bash
git add -A
git commit -m "refactor: rename mobile-qa skill dirs to mobile-appium"
```

---

### Task 2: Update orchestrator skill content (mobile-appium.md and mobile-appium/SKILL.md)

**Files:**
- Modify: `skills/mobile-appium.md`
- Modify: `skills/mobile-appium/SKILL.md`

Both files are identical — apply the same changes to each.

- [ ] **Step 1: Update frontmatter name in skills/mobile-appium.md**

Change line 2 from:
```
name: mobile-qa
```
To:
```
name: mobile-appium
```

- [ ] **Step 2: Update description in skills/mobile-appium.md**

Change line 3 from:
```
description: Orchestrator for the Mobile QA Automation multi-agent system. Invoke with /mobile-qa "Test <feature>" to run the full 6-phase test automation workflow.
```
To:
```
description: Orchestrator for the Mobile QA Automation multi-agent system. Invoke with /mobile-appium "Test <feature>" to run the full 6-phase test automation workflow.
```

- [ ] **Step 3: Replace all /mobile-qa references in skills/mobile-appium.md**

Replace every occurrence of `/mobile-qa-init` → `/mobile-appium-init` and `/mobile-qa` → `/mobile-appium` in the file body.

```bash
sed -i '' 's|/mobile-qa-init|/mobile-appium-init|g' skills/mobile-appium.md
sed -i '' 's|/mobile-qa|/mobile-appium|g' skills/mobile-appium.md
```

- [ ] **Step 4: Apply identical changes to skills/mobile-appium/SKILL.md**

```bash
sed -i '' 's|name: mobile-qa$|name: mobile-appium|' skills/mobile-appium/SKILL.md
sed -i '' 's|/mobile-qa "Test <feature>" to run|/mobile-appium "Test <feature>" to run|' skills/mobile-appium/SKILL.md
sed -i '' 's|/mobile-qa-init|/mobile-appium-init|g' skills/mobile-appium/SKILL.md
sed -i '' 's|/mobile-qa|/mobile-appium|g' skills/mobile-appium/SKILL.md
```

- [ ] **Step 5: Verify no remaining mobile-qa references in these two files**

```bash
grep "mobile-qa" skills/mobile-appium.md skills/mobile-appium/SKILL.md
```

Expected: no output

- [ ] **Step 6: Commit**

```bash
git add skills/mobile-appium.md skills/mobile-appium/SKILL.md
git commit -m "refactor: update orchestrator skill name and refs to mobile-appium"
```

---

### Task 3: Update init skill content (mobile-appium-init/SKILL.md)

**Files:**
- Modify: `skills/mobile-appium-init/SKILL.md`

- [ ] **Step 1: Replace all mobile-qa references**

```bash
sed -i '' 's|name: mobile-qa-init|name: mobile-appium-init|' skills/mobile-appium-init/SKILL.md
sed -i '' 's|/mobile-qa-init|/mobile-appium-init|g' skills/mobile-appium-init/SKILL.md
sed -i '' 's|/mobile-qa|/mobile-appium|g' skills/mobile-appium-init/SKILL.md
```

- [ ] **Step 2: Verify no remaining mobile-qa references**

```bash
grep "mobile-qa" skills/mobile-appium-init/SKILL.md
```

Expected: no output

- [ ] **Step 3: Commit**

```bash
git add skills/mobile-appium-init/SKILL.md
git commit -m "refactor: update init skill name and refs to mobile-appium"
```

---

### Task 4: Update setup/init-project.md

**Files:**
- Modify: `skills/setup/init-project.md`

- [ ] **Step 1: Replace all mobile-qa references**

```bash
sed -i '' 's|name: mobile-qa-init|name: mobile-appium-init|' skills/setup/init-project.md
sed -i '' 's|/mobile-qa-init|/mobile-appium-init|g' skills/setup/init-project.md
sed -i '' 's|/mobile-qa|/mobile-appium|g' skills/setup/init-project.md
```

- [ ] **Step 2: Verify**

```bash
grep "mobile-qa" skills/setup/init-project.md
```

Expected: no output

- [ ] **Step 3: Commit**

```bash
git add skills/setup/init-project.md
git commit -m "refactor: update setup skill refs to mobile-appium"
```

---

### Task 5: Update agent skill frontmatter names

**Files:**
- Modify: `skills/agents/analyst.md`
- Modify: `skills/agents/coder.md`
- Modify: `skills/agents/designer.md`
- Modify: `skills/agents/executor.md`
- Modify: `skills/agents/reporter.md`
- Modify: `skills/agents/scanner.md`
- Modify: `agents/analyst.md`
- Modify: `agents/coder.md`
- Modify: `agents/designer.md`
- Modify: `agents/executor.md`
- Modify: `agents/reporter.md`
- Modify: `agents/scanner.md`

- [ ] **Step 1: Update frontmatter names in skills/agents/**

```bash
for f in skills/agents/*.md; do
  sed -i '' 's|name: mobile-qa-|name: mobile-appium-|g' "$f"
done
```

- [ ] **Step 2: Update frontmatter names in agents/**

```bash
for f in agents/*.md; do
  sed -i '' 's|name: mobile-qa-|name: mobile-appium-|g' "$f"
done
```

- [ ] **Step 3: Verify**

```bash
grep "mobile-qa" skills/agents/*.md agents/*.md
```

Expected: no output

- [ ] **Step 4: Commit**

```bash
git add skills/agents/ agents/
git commit -m "refactor: update agent skill names to mobile-appium-*"
```

---

### Task 6: Rewrite install.sh

**Files:**
- Modify: `install.sh`

- [ ] **Step 1: Write the new install.sh**

Replace the entire contents of `install.sh` with:

```bash
#!/bin/bash
set -e

PLUGIN_NAME="appium-mobile-qa"
DEST="$HOME/.claude/plugins/local/$PLUGIN_NAME"
PLUGINS_JSON="$HOME/.claude/plugins/installed_plugins.json"
VERSION=$(python3 -c "import json; print(json.load(open('.claude-plugin/plugin.json'))['version'])")
NOW=$(date -u +"%Y-%m-%dT%H:%M:%S.000Z")

echo "Installing $PLUGIN_NAME v$VERSION to $DEST..."

# Copy plugin files
mkdir -p "$DEST"
cp -r .claude-plugin "$DEST/"
cp -r skills "$DEST/"
cp -r agents "$DEST/"
cp .mcp.json "$DEST/"

# Upsert entry in installed_plugins.json
python3 - <<PYEOF
import json, os, sys
from datetime import datetime, timezone

plugins_path = os.path.expanduser("$PLUGINS_JSON")
plugin_key = "${PLUGIN_NAME}@local"
install_path = os.path.expanduser("$DEST")
version = "$VERSION"
now = "$NOW"

if os.path.exists(plugins_path):
    with open(plugins_path) as f:
        data = json.load(f)
else:
    data = {"version": 2, "plugins": {}}

existing = data["plugins"].get(plugin_key, [{}])
installed_at = existing[0].get("installedAt", now) if existing else now

entry = {
    "scope": "user",
    "installPath": install_path,
    "version": version,
    "installedAt": installed_at,
    "lastUpdated": now,
    "gitCommitSha": "local"
}
data["plugins"][plugin_key] = [entry]

with open(plugins_path, "w") as f:
    json.dump(data, f, indent=2)
print(f"Updated {plugins_path}")
PYEOF

echo ""
echo "Plugin installed successfully."
echo "Run /reload-plugins in Claude Code (or restart Claude Code)."
echo "Then use /mobile-appium \"Test <feature>\" to start."
```

- [ ] **Step 2: Make it executable**

```bash
chmod +x install.sh
```

- [ ] **Step 3: Run the install script to verify it works**

```bash
./install.sh
```

Expected output:
```
Installing appium-mobile-qa v1.0.0 to /Users/<you>/.claude/plugins/local/appium-mobile-qa...
Updated /Users/<you>/.claude/plugins/installed_plugins.json
Plugin installed successfully.
Run /reload-plugins in Claude Code (or restart Claude Code).
Then use /mobile-appium "Test <feature>" to start.
```

- [ ] **Step 4: Verify installed_plugins.json was updated correctly**

```bash
python3 -c "import json; d=json.load(open('$HOME/.claude/plugins/installed_plugins.json')); print(json.dumps(d['plugins']['appium-mobile-qa@local'], indent=2))"
```

Expected: entry with `installPath`, `version: "1.0.0"`, `lastUpdated` timestamp, `gitCommitSha: "local"`

- [ ] **Step 5: Verify installed skills have the new name**

```bash
ls ~/.claude/plugins/local/appium-mobile-qa/skills/
```

Expected: `mobile-appium.md`, `mobile-appium/`, `mobile-appium-init/`, `setup/`, `agents/`

- [ ] **Step 6: Commit**

```bash
git add install.sh
git commit -m "feat: rewrite install.sh — idempotent, updates installed_plugins.json"
```

---

### Task 7: Final verification and global grep

**Files:** None modified

- [ ] **Step 1: Check no remaining mobile-qa skill name references**

```bash
grep -r "name: mobile-qa" skills/ agents/
```

Expected: no output

- [ ] **Step 2: Check no remaining /mobile-qa slash command references**

```bash
grep -r "/mobile-qa" skills/ agents/
```

Expected: no output

- [ ] **Step 3: Confirm final skill names**

```bash
grep -r "^name:" skills/mobile-appium.md skills/mobile-appium/SKILL.md skills/mobile-appium-init/SKILL.md
```

Expected:
```
skills/mobile-appium.md:name: mobile-appium
skills/mobile-appium/SKILL.md:name: mobile-appium
skills/mobile-appium-init/SKILL.md:name: mobile-appium-init
```

- [ ] **Step 4: Commit any remaining changes**

```bash
git status
# If clean, nothing to do. Otherwise:
git add -A && git commit -m "chore: final cleanup after mobile-appium rename"
```
