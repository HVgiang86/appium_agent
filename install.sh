#!/bin/bash
DEST=~/.claude/plugins/local/appium-mobile-qa

cp -r .claude-plugin "$DEST/"
cp -r skills "$DEST/"
cp -r agents "$DEST/"
cp .mcp.json "$DEST/"

echo "Plugin installed. Run /reload-plugins in Claude Code."
