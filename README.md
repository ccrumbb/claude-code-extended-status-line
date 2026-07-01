# claude-code-extended-status-line

A small, dependency-light **status line** for [Claude Code](https://code.claude.com)
that shows more than the default — your working directory, git branch, uncommitted
change count, ahead/behind vs upstream, and the active model — all on the bottom bar.

<img width="821" height="151" alt="image" src="https://github.com/user-attachments/assets/e701bc0b-63a3-4b69-8b46-fba272fcf704" />

| Segment | Example | Meaning |
|---|---|---|
| Directory | `~/Projects/my-app` | Current working directory (`$HOME` shown as `~`) |
| Branch | `⎇ feature/login` | Current git branch (or `⎇ (a1b2c3d)` when detached) |
| Dirty count | `✱3` | Number of uncommitted changes (hidden when clean) |
| Ahead / behind | `↑2 ↓1` | Commits ahead/behind the upstream branch (no network fetch) |
| Model | `Opus 4.8` | The model Claude Code is currently using |

Colors are ANSI and honor [`NO_COLOR`](https://no-color.org).

## Why a plugin (and one manual step)

Claude Code plugins **cannot ship a `statusLine` directly** — the plugin manifest
doesn't support it, and status line configuration lives in your personal
`settings.json`. So this plugin **bundles the script** and gives you a one-shot
command that wires it into your settings for you. It's opt-in and reversible.

## Install

**1. Add the marketplace**

```
/plugin marketplace add https://github.com/ccrumbb/claude-code-extended-status-line.git
```

**2. Install the plugin**

```
/plugin install extended-status-line@claude-code-extended-status-line
```

**3. Enable the status line**

```
/extended-status-line:install-status-line
```

This points `statusLine` in your `~/.claude/settings.json` at the bundled script
(backing the file up first). It takes effect in a **new** Claude Code session.

## Manual setup (alternative to step 3)

If you'd rather wire it up by hand, find the installed script path — it lives under
your Claude plugins directory, e.g.:

```
~/.claude/plugins/**/extended-status-line/scripts/statusline.sh
```

Make it executable and add this to `~/.claude/settings.json` (keep your other keys):

```json
{
  "statusLine": {
    "type": "command",
    "command": "/absolute/path/to/extended-status-line/scripts/statusline.sh"
  }
}
```

Start a new session (or reload the status line) to see it.

## Requirements

- `git` (for the branch / dirty / ahead-behind segments)
- `jq` is used when available; the script falls back to `sed` if it's missing

## Uninstall

Remove the `statusLine` block from `~/.claude/settings.json` (a backup was saved to
`settings.json.bak` when you ran `/extended-status-line:install-status-line`), then optionally:

```
/plugin uninstall extended-status-line@claude-code-extended-status-line
```

## License

[MIT](./LICENSE)
