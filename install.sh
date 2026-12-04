#!/usr/bin/env bash
# SICKO MODE (z9) installer — Claude Code and/or ChatGPT/Codex.
#
#   ./install.sh                # install for every app found on this machine
#   ./install.sh claude         # Claude Code only   (/z9)
#   ./install.sh chatgpt        # ChatGPT desktop app + Codex only   ($z9 / @z9)
#   ./install.sh both           # both
#   ./install.sh uninstall      # remove what this script installed
#
# After installing it prints the usage guide and opens the tutorial video.
# Skip the video with Z9_NO_TUTORIAL=1 (it's also skipped when not run in a terminal).
#
# One-liner (no clone needed):
#   curl -fsSL https://raw.githubusercontent.com/laquankirk/sicko-mode/main/install.sh | bash
#   curl -fsSL https://raw.githubusercontent.com/laquankirk/sicko-mode/main/install.sh | bash -s -- chatgpt

set -euo pipefail

REPO_URL="https://github.com/laquankirk/sicko-mode.git"
TUTORIAL_URL="https://www.youtube.com/watch?v=3ZSYPQYho3Q"   # Stay Down — Lil Durk feat. 6LACK & Young Thug (official video)
TARGET="${1:-auto}"

bold=$'\033[1m'; green=$'\033[32m'; dim=$'\033[2m'; reset=$'\033[0m'
say()  { printf '%s\n' "$*"; }
ok()   { printf '%s✓%s %s\n' "$green" "$reset" "$*"; }
note() { printf '%s%s%s\n' "$dim" "$*" "$reset"; }

# --- locate the repo files (or fetch them) ---------------------------------
SRC=""
if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "$(dirname "${BASH_SOURCE[0]}")/z9/SKILL.md" ]; then
  SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
else
  command -v git >/dev/null 2>&1 || { say "git is required for the one-line install. Install git, or download the repo and run ./install.sh"; exit 1; }
  SRC="$(mktemp -d)/sicko-mode"
  note "Downloading SICKO MODE from $REPO_URL ..."
  git clone --quiet --depth 1 "$REPO_URL" "$SRC"
fi

CLAUDE_SKILLS="$HOME/.claude/skills"
CLAUDE_AGENTS="$HOME/.claude/agents"
CODEX_SKILLS="$HOME/.agents/skills"
CODEX_AGENTS="$HOME/.codex/agents"
STAMP="$(date +%Y%m%d-%H%M%S)"

BACKUPS="$HOME/.z9/backups/$STAMP"

backup() {  # $1 = path; moves an existing copy OUT of the skills/agents folders so apps don't load it twice
  local rel="${1#$HOME/}"
  mkdir -p "$BACKUPS/$(dirname "$rel")"
  mv "$1" "$BACKUPS/$rel"
  note "  previous version saved to ~/.z9/backups/$STAMP/$rel"
}

copy_dir() {  # $1 = from, $2 = to (backs up only if contents differ)
  mkdir -p "$(dirname "$2")"
  if [ -e "$2" ]; then
    if diff -rq -x .claude "$1" "$2" >/dev/null 2>&1; then return 0; fi
    backup "$2"
  fi
  cp -R "$1" "$2"
  rm -rf "$2/.claude" 2>/dev/null || true
}

copy_file() {  # $1 = from, $2 = to (backs up only if contents differ)
  mkdir -p "$(dirname "$2")"
  if [ -e "$2" ]; then
    if cmp -s "$1" "$2"; then return 0; fi
    backup "$2"
  fi
  cp "$1" "$2"
}

install_claude() {
  say ""; say "${bold}Claude Code${reset}"
  copy_dir "$SRC/z9" "$CLAUDE_SKILLS/z9"
  ok "skill  → ~/.claude/skills/z9   (command: /z9)"
  for a in z9-builder z9-researcher z9-editor z9-specialist; do
    copy_file "$SRC/z9/assets/agents/$a.md" "$CLAUDE_AGENTS/$a.md"
  done
  ok "agents → ~/.claude/agents/z9-builder, z9-researcher, z9-editor (Haiku), z9-specialist (Sonnet)"
}

install_chatgpt() {
  say ""; say "${bold}ChatGPT desktop app + Codex${reset}"
  copy_dir "$SRC/chatgpt/sicko-mode/skills/z9" "$CODEX_SKILLS/z9"
  ok "skill  → ~/.agents/skills/z9   (Codex: \$z9 · ChatGPT: @z9)"
  for a in z9_builder z9_researcher z9_editor z9_specialist; do
    copy_file "$SRC/chatgpt/sicko-mode/skills/z9/assets/codex-agents/$a.toml" "$CODEX_AGENTS/$a.toml"
  done
  ok "agents → ~/.codex/agents/z9_builder, z9_researcher, z9_editor (gpt-6-luna), z9_specialist (gpt-6.2-sol)"
  note "  Optional: add this to ~/.codex/config.toml so subagents default to the cheap model:"
  note "    [agents]"
  note "    max_concurrent_threads_per_session = 8"
  note "    default_subagent_model = \"gpt-6-luna\""
  note "    default_subagent_reasoning_effort = \"high\""
  note "  (Or ask: \$z9 install — it will merge this for you after showing the change.)"
}

uninstall() {
  say "${bold}Removing SICKO MODE (z9)${reset}"
  rm -rf "$CLAUDE_SKILLS/z9" "$CODEX_SKILLS/z9"
  rm -f "$CLAUDE_AGENTS"/z9-builder.md "$CLAUDE_AGENTS"/z9-researcher.md "$CLAUDE_AGENTS"/z9-specialist.md "$CLAUDE_AGENTS"/z9-editor.md
  rm -f "$CODEX_AGENTS"/z9_builder.toml "$CODEX_AGENTS"/z9_researcher.toml "$CODEX_AGENTS"/z9_specialist.toml "$CODEX_AGENTS"/z9_editor.toml
  rm -f "$HOME/.z9/.welcomed"
  ok "Removed the z9 skills and agents. Your lessons in ~/.z9 and any .z9/ project folders were kept."
  note "Backups from earlier installs (if any) are in ~/.z9/backups."
}

open_tutorial() {  # opens the tutorial video unless opted out or non-interactive
  if [ "${Z9_NO_TUTORIAL:-0}" = "1" ] || [ -n "${CI:-}" ] || [ ! -t 1 ]; then
    note "Tutorial: $TUTORIAL_URL"
    return 0
  fi
  say "🎥 Opening the tutorial — he be spitting on the cloud computer: $TUTORIAL_URL"
  note "   (skip next time with Z9_NO_TUTORIAL=1)"
  if command -v open >/dev/null 2>&1; then open "$TUTORIAL_URL" >/dev/null 2>&1 || true
  elif command -v xdg-open >/dev/null 2>&1; then xdg-open "$TUTORIAL_URL" >/dev/null 2>&1 || true
  elif command -v cmd.exe >/dev/null 2>&1; then cmd.exe /c start "" "$TUTORIAL_URL" >/dev/null 2>&1 || true
  fi
}

print_guide() {  # prints a welcome.md without its internal header
  sed -n '/^---$/,$p' "$1" | sed '1d'
}

# --- decide what to install -------------------------------------------------
do_claude=0; do_chatgpt=0
case "$TARGET" in
  claude)  do_claude=1 ;;
  chatgpt|codex|openai) do_chatgpt=1 ;;
  both|all) do_claude=1; do_chatgpt=1 ;;
  uninstall|remove) uninstall; exit 0 ;;
  auto)
    [ -d "$HOME/.claude" ] && do_claude=1
    { [ -d "$HOME/.codex" ] || [ -d "$HOME/.agents" ] || [ -d "/Applications/ChatGPT.app" ]; } && do_chatgpt=1
    if [ $do_claude -eq 0 ] && [ $do_chatgpt -eq 0 ]; then do_claude=1; do_chatgpt=1; fi
    ;;
  -h|--help|help) sed -n '2,12p' "$0" 2>/dev/null || true; exit 0 ;;
  *) say "Unknown option: $TARGET (use claude, chatgpt, both or uninstall)"; exit 1 ;;
esac

say "${bold}🌵 Installing SICKO MODE (z9)${reset}"
[ $do_claude -eq 1 ] && install_claude
[ $do_chatgpt -eq 1 ] && install_chatgpt

mkdir -p "$HOME/.z9" && touch "$HOME/.z9/.welcomed"

say ""
say "────────────────────────────────────────────────────────────"
if [ $do_claude -eq 1 ]; then print_guide "$SRC/z9/references/welcome.md"; fi
if [ $do_chatgpt -eq 1 ]; then
  [ $do_claude -eq 1 ] && say "" && say "────────────────────── ChatGPT / Codex ──────────────────────"
  print_guide "$SRC/chatgpt/sicko-mode/skills/z9/references/welcome.md"
fi
say "────────────────────────────────────────────────────────────"
say ""
open_tutorial
ok "Done. Open a new session and run /z9 (Claude Code), \$z9 (Codex) or @z9 (ChatGPT) with no task to see this guide again."
