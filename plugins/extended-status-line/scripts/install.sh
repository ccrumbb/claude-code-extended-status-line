#!/usr/bin/env bash
# Wire the Extended Status Line into the user's Claude Code settings.
#
# Deterministic, idempotent, and reversible. Run by the
# /extended-status-line:install-status-line command so enabling the status line
# costs (essentially) no model tokens.
#
# Behavior:
#   - self-locates statusline.sh next to this script (no reliance on env vars)
#   - backs settings.json up to settings.json.bak before any write
#   - merges only the .statusLine key; every other setting is preserved
#   - no-op if the Extended Status Line is already configured
#   - refuses to clobber a *different* existing status line unless --force
#
# Exit codes: 0 installed / already installed · 1 error · 2 conflict (needs --force)

set -euo pipefail

FORCE=0
if [ "${1:-}" = "--force" ]; then FORCE=1; fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STATUSLINE="$SCRIPT_DIR/statusline.sh"

PREVIEW='~/path/to/dir  ⎇ branch ✱N ↑N ↓N  Model'

if [ ! -f "$STATUSLINE" ]; then
  echo "✗ Could not find statusline.sh next to this installer:" >&2
  echo "    $STATUSLINE" >&2
  echo "  The plugin install looks incomplete — try reinstalling it." >&2
  exit 1
fi

if ! command -v jq >/dev/null 2>&1; then
  echo "✗ jq is required to safely edit settings.json, but it was not found." >&2
  echo "  Install jq (e.g. 'brew install jq') and re-run, or set it up by hand:" >&2
  echo "  add to your settings.json →" >&2
  echo "    \"statusLine\": { \"type\": \"command\", \"command\": \"$STATUSLINE\" }" >&2
  exit 1
fi

chmod +x "$STATUSLINE"

CONFIG_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
SETTINGS="$CONFIG_DIR/settings.json"
mkdir -p "$CONFIG_DIR"
if [ ! -f "$SETTINGS" ]; then echo '{}' > "$SETTINGS"; fi

if ! jq empty "$SETTINGS" >/dev/null 2>&1; then
  echo "✗ $SETTINGS is not valid JSON — refusing to edit it." >&2
  echo "  Fix or remove the file, then re-run." >&2
  exit 1
fi

CURRENT="$(jq -r '.statusLine.command // ""' "$SETTINGS")"
HAS="$(jq -r 'has("statusLine")' "$SETTINGS")"

if [ "$CURRENT" = "$STATUSLINE" ]; then
  echo "✓ Extended Status Line is already installed — nothing to do."
  echo "  Preview:  $PREVIEW"
  exit 0
fi

if [ "$HAS" = "true" ] && [ "$FORCE" -ne 1 ]; then
  echo "! A different status line is already configured:"
  echo "    $(jq -c '.statusLine' "$SETTINGS")"
  echo "  Re-run with --force to replace it (settings are backed up first)."
  exit 2
fi

cp "$SETTINGS" "$SETTINGS.bak"

TMP="$(mktemp)"
jq --arg cmd "$STATUSLINE" \
   '.statusLine = {type: "command", command: $cmd}' \
   "$SETTINGS" > "$TMP"

if ! jq empty "$TMP" >/dev/null 2>&1; then
  echo "✗ Produced invalid JSON — left $SETTINGS untouched." >&2
  rm -f "$TMP"
  exit 1
fi
mv "$TMP" "$SETTINGS"

echo "✓ Extended Status Line installed → $SETTINGS"
echo "  Backup saved to $SETTINGS.bak"
echo "  Takes effect in a new Claude Code session (or after reloading the status line)."
echo "  Preview:  $PREVIEW"
