---
description: Enable the Extended Status Line by wiring the bundled script into your Claude Code settings
allowed-tools: Bash(${CLAUDE_PLUGIN_ROOT}/scripts/install.sh:*)
---

The Extended Status Line installer runs below and does all the work
(back up settings, merge the `statusLine` key, validate JSON). Its output is the
source of truth — **relay it to the user; do not redo any of the steps by hand.**

!`"${CLAUDE_PLUGIN_ROOT}/scripts/install.sh"`

Then:

- If it reported success (or "already installed"), you're done — just summarize the
  result and remind the user it takes effect in a **new** Claude Code session.
- If it reported that a **different** status line is already configured and exited
  without changing anything, show the user the existing value and ask whether to
  replace it. Only if they agree, run
  `"${CLAUDE_PLUGIN_ROOT}/scripts/install.sh" --force` and relay that output.
- On any other error, relay the message verbatim — do not edit `settings.json` yourself.
