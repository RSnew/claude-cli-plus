#!/usr/bin/env bash
# Render the right-side panel: project summary, issues, next steps.
set -u

ROOT="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
NEXT_FILE="$ROOT/.claude-plus/next.md"

cols="$(tput cols 2>/dev/null || echo 32)"
inner=$((cols - 2))
[[ $inner -lt 10 ]] && inner=10

rule() { printf '%*s\n' "$inner" '' | tr ' ' '-'; }

header() {
  printf '\n%s\n' "$1"
  rule
}

show_file_head() {
  local file="$1" lines="${2:-8}"
  if [[ -f "$file" ]]; then
    head -n "$lines" "$file" | fold -s -w "$inner"
    return 0
  fi
  return 1
}

# --- project summary --------------------------------------------------------
header "PROJECT"
if [[ -f "$ROOT/CLAUDE.md" ]]; then
  show_file_head "$ROOT/CLAUDE.md" 10
elif [[ -f "$ROOT/README.md" ]]; then
  show_file_head "$ROOT/README.md" 10
else
  echo "(no CLAUDE.md or README.md)"
fi

# --- issues -----------------------------------------------------------------
header "ISSUES"
if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
  out="$(gh issue list --limit 8 --state open 2>/dev/null || true)"
  if [[ -n "$out" ]]; then
    printf '%s\n' "$out" | awk -F'\t' '
      NF>=3 {
        title=$3
        if (length(title) > 28) title = substr(title,1,27) "~"
        printf "#%-4s %s\n", $1, title
      }'
  else
    echo "(no open issues)"
  fi
elif [[ -f "$ROOT/TODO.md" ]]; then
  grep -E '^[[:space:]]*[-*][[:space:]]+\[ \]' "$ROOT/TODO.md" 2>/dev/null \
    | head -n 8 \
    | fold -s -w "$inner" \
    || echo "(empty TODO.md)"
else
  echo "(install gh, or create TODO.md)"
fi

# --- next steps -------------------------------------------------------------
header "NEXT"
if [[ -f "$NEXT_FILE" ]]; then
  fold -s -w "$inner" < "$NEXT_FILE"
else
  echo "(create .claude-plus/next.md)"
fi

# --- footer -----------------------------------------------------------------
printf '\n'
rule
printf 'refreshed %s\n' "$(date +%H:%M:%S)"
