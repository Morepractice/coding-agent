#!/bin/sh
# SessionStart hook: returns the repository's AGENTS.md as additional context.
# Qoder runs hook commands under bash (Git Bash on Windows), so POSIX sh suffices.
[ -t 0 ] || cat >/dev/null 2>&1
ROOT="${QODER_PLUGIN_ROOT:-$(cd "$(dirname "$0")/.." && pwd)}"
RULES="$ROOT/AGENTS.md"
[ -f "$RULES" ] || exit 0
LC_ALL=C exec awk 'BEGIN{ORS="";printf "{\"hookSpecificOutput\":{\"hookEventName\":\"SessionStart\",\"additionalContext\":\""} {gsub(/\\/,"\\\\"); gsub(/"/,"\\\""); gsub(/\t/,"\\t"); printf "%s\\n", $0} END{printf "\"}}"}' "$RULES"
