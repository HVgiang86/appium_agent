# Design: appium-mobile-qa Claude Code Plugin — Install & Skill Rename

**Date:** 2026-04-06
**Status:** Approved

## Goal

Make the `appium-mobile-qa` project installable as a Claude Code plugin so users can invoke the orchestrator skill with `/mobile-appium "Test <feature>"`. The plugin must be distributable — users clone the repo and run `./install.sh`.

## Scope

1. Rename all skill entry points from `mobile-qa` → `mobile-appium`
2. Rewrite `install.sh` to be robust and idempotent

Out of scope: marketplace submission, symlink-based live-reload, auto-update.

## Section 1 — Skill Renaming

### Files to rename

| From | To |
|---|---|
| `skills/mobile-qa.md` | `skills/mobile-appium.md` |
| `skills/mobile-qa/` (directory) | `skills/mobile-appium/` |
| `skills/mobile-qa-init/` (directory) | `skills/mobile-appium-init/` |

### Content changes

- Frontmatter `name: mobile-qa` → `name: mobile-appium` in all skill files
- All `/mobile-qa` references in skill content → `/mobile-appium`
- All `/mobile-qa-init` references → `/mobile-appium-init`

### Result

- Orchestrator invoked as: `/mobile-appium "Test login flow"`
- Init skill invoked as: `/mobile-appium-init`

## Section 2 — install.sh Rewrite

### Behavior

- **Idempotent**: safe to re-run for updates
- **No external dependencies**: uses only bash + Python (standard on macOS)
- **Destination**: `~/.claude/plugins/local/appium-mobile-qa`

### Steps

1. Set `DEST=~/.claude/plugins/local/appium-mobile-qa`
2. `mkdir -p "$DEST"` — create destination if missing
3. `cp -r` plugin files: `.claude-plugin/`, `skills/`, `agents/`, `.mcp.json`
4. Upsert plugin entry in `~/.claude/plugins/installed_plugins.json`:
   - Fields: `scope: "user"`, `installPath`, `version` (from `plugin.json`), `installedAt` (preserved on update), `lastUpdated` (current timestamp), `gitCommitSha: "local"`
   - Uses a Python one-liner for JSON manipulation — no jq required
5. Print: `Plugin installed. Run /reload-plugins in Claude Code (or restart Claude Code).`

### Install command for users

```bash
git clone <repo-url>
cd appium_skill
./install.sh
```

## Architecture

```
~/.claude/plugins/local/appium-mobile-qa/
  .claude-plugin/
    plugin.json          # plugin metadata
  skills/
    mobile-appium.md     # orchestrator skill → /mobile-appium
    mobile-appium/
      SKILL.md
    mobile-appium-init/
      SKILL.md
    setup/
      SKILL.md
    agents/
  agents/
    analyst.md
    coder.md
    designer.md
    executor.md
    reporter.md
    scanner.md
  .mcp.json
```

## Success Criteria

- After running `./install.sh`, `/mobile-appium` is recognized by Claude Code
- `/mobile-appium-init` sets up the project environment
- Re-running `install.sh` updates files without errors or duplicate entries in `installed_plugins.json`
