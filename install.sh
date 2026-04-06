#!/bin/bash
set -e

PLUGIN_NAME="appium-mobile-qa"
DEST="$HOME/.claude/plugins/local/$PLUGIN_NAME"
PLUGINS_JSON="$HOME/.claude/plugins/installed_plugins.json"
VERSION=$(python3 -c "import json; print(json.load(open('.claude-plugin/plugin.json'))['version'])")
NOW=$(date -u +"%Y-%m-%dT%H:%M:%S.000Z")
GIT_SHA=$(git rev-parse HEAD 2>/dev/null || echo "")

echo "Installing $PLUGIN_NAME v$VERSION to $DEST..."

# Copy plugin files (clean first so removed files don't linger)
mkdir -p "$DEST"
rm -rf "$DEST/.claude-plugin" "$DEST/skills" "$DEST/agents"
cp -r .claude-plugin "$DEST/"
cp -r skills "$DEST/"
cp .mcp.json "$DEST/"

# Upsert entry in installed_plugins.json
python3 - <<PYEOF
import json, os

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
    "gitCommitSha": "$GIT_SHA"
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
