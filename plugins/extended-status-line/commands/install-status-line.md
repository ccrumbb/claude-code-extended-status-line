---
description: Enable the Extended Status Line by wiring the bundled script into your Claude Code settings
---

You are enabling the **Extended Status Line** for this user. A status line cannot
be applied automatically by a plugin, so your job is to point the user's global
Claude Code settings at the script this plugin ships.

The bundled script is at:

    ${CLAUDE_PLUGIN_ROOT}/scripts/statusline.sh

Do this carefully and idempotently:

1. **Resolve the script path.** Use the path above. If it still literally contains
   `${CLAUDE_PLUGIN_ROOT}` (the variable was not expanded), locate the installed
   plugin instead — search for `scripts/statusline.sh` under the Claude plugins
   directory, e.g. `~/.claude/plugins/**/extended-status-line/scripts/statusline.sh`
   — and use that absolute path. Confirm the file exists before continuing; abort
   with a clear message if you cannot find it.

2. **Make it executable:** `chmod +x <resolved-path>`.

3. **Back up and read settings.** Read `~/.claude/settings.json` (treat a missing
   file as `{}`). Copy it to `~/.claude/settings.json.bak` before writing.

4. **Set the `statusLine` key** to exactly:
   ```json
   {
     "type": "command",
     "command": "<resolved-absolute-path>"
   }
   ```
   Preserve every other existing key untouched. If a `statusLine` already exists,
   show the user its current value and ask for confirmation before overwriting.

5. **Validate** the result is still valid JSON (e.g. `jq empty ~/.claude/settings.json`).

6. **Confirm to the user.** Tell them it is installed, that it takes effect in a
   **new** Claude Code session (or after reloading the status line), and print a
   one-line preview of what the bar will show:
   `~/path/to/dir  ⎇ branch ✱N ↑N ↓N  Model`.

Change nothing else in `settings.json`.
