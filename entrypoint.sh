#!/bin/sh
# Put the cage's rules where Claude Code reads them, then hand over to the command.
set -eu
cp /opt/cage/CLAUDE.md "$CLAUDE_CONFIG_DIR/CLAUDE.md"
cp /opt/cage/settings.json "$CLAUDE_CONFIG_DIR/settings.json"
exec "$@"
