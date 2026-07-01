#!/usr/bin/env bash
# Extended status line for Claude Code.
#
# Segments (left -> right):
#   directory  ·  git branch (+ dirty count, ahead/behind)  ·  model
#
# Input : session context JSON on stdin
#         (fields used: .workspace.current_dir, .cwd, .model.display_name)
# Output: a single status line on stdout, ANSI-colored unless NO_COLOR is set.
#
# Docs: https://code.claude.com/docs/en/statusline

set -u

input=$(cat)

# --- parse input (prefer jq, fall back to sed for portability) ---
if command -v jq >/dev/null 2>&1; then
  cur_dir=$(printf '%s' "$input" | jq -r '.workspace.current_dir // .cwd // empty')
  model=$(printf '%s' "$input" | jq -r '.model.display_name // empty')
else
  cur_dir=$(printf '%s' "$input" | sed -n 's/.*"current_dir"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -1)
  model=$(printf '%s' "$input" | sed -n 's/.*"display_name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -1)
fi
[ -z "${cur_dir:-}" ] && cur_dir="$PWD"

# --- colors (respect NO_COLOR: https://no-color.org) ---
if [ -n "${NO_COLOR:-}" ]; then
  CYAN=""; GREEN=""; YELLOW=""; MAGENTA=""; DIM=""; RESET=""
else
  CYAN=$'\033[36m'; GREEN=$'\033[32m'; YELLOW=$'\033[33m'
  MAGENTA=$'\033[35m'; DIM=$'\033[90m'; RESET=$'\033[0m'
fi

# --- directory ($HOME -> ~) ---
dir_display="${cur_dir/#$HOME/~}"
out="${CYAN}${dir_display}${RESET}"

# --- git: branch, dirty count, ahead/behind vs upstream (no network) ---
if branch=$(git -C "$cur_dir" symbolic-ref --short HEAD 2>/dev/null); then
  out="${out}  ${GREEN}⎇ ${branch}${RESET}"

  dirty=$(git -C "$cur_dir" status --porcelain 2>/dev/null | grep -c .)
  [ "${dirty:-0}" -gt 0 ] && out="${out} ${YELLOW}✱${dirty}${RESET}"

  if counts=$(git -C "$cur_dir" rev-list --left-right --count '@{upstream}...HEAD' 2>/dev/null); then
    behind=$(printf '%s' "$counts" | awk '{print $1}')
    ahead=$(printf '%s' "$counts" | awk '{print $2}')
    [ "${ahead:-0}" -gt 0 ]  && out="${out} ${MAGENTA}↑${ahead}${RESET}"
    [ "${behind:-0}" -gt 0 ] && out="${out} ${MAGENTA}↓${behind}${RESET}"
  fi
elif sha=$(git -C "$cur_dir" rev-parse --short HEAD 2>/dev/null); then
  out="${out}  ${GREEN}⎇ (${sha})${RESET}"   # detached HEAD
fi

# --- model ---
[ -n "${model:-}" ] && out="${out}  ${DIM}${model}${RESET}"

printf '%s' "$out"
