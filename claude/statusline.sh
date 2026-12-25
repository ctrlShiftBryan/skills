#!/bin/bash
input=$(cat)

# Optional: capture metrics to sidecar file (async, non-blocking); skipped if hook not installed
[ -f ~/.claude/hooks/capture-session-metrics.js ] && echo "$input" | node ~/.claude/hooks/capture-session-metrics.js &

# One jq call for every field; numbers default to 0 and are cut to integers (cost keeps its cents)
IFS=$'\t' read -r MODEL COST IN_TOKENS OUT_TOKENS SESSION_MS API_MS CONTEXT_SIZE CURRENT PROJECT_DIR < <(
  jq -r '(.context_window.current_usage // {}) as $u | [
    (.model.display_name // "?"),
    (.cost.total_cost_usd // 0),
    ($u.input_tokens // 0),
    ($u.output_tokens // 0),
    (.cost.total_duration_ms // 0 | floor),
    (.cost.total_api_duration_ms // 0 | floor),
    (.context_window.context_window_size // 0),
    (($u.input_tokens // 0) + ($u.cache_creation_input_tokens // 0) + ($u.cache_read_input_tokens // 0)),
    (.workspace.project_dir // .cwd // "")
  ] | @tsv' <<<"$input"
)

PERCENT=0
[ "${CONTEXT_SIZE:-0}" -gt 0 ] && PERCENT=$((CURRENT * 100 / CONTEXT_SIZE))
printf -v COST '%.2f' "$COST"
printf -v SESSION_TIME '%dm%02ds' $((SESSION_MS / 60000)) $(((SESSION_MS % 60000) / 1000))
API_TIME="$((API_MS / 1000))s"
IN_K="$((IN_TOKENS / 1000)).$(((IN_TOKENS % 1000) / 100))K"
OUT_K="$((OUT_TOKENS / 1000)).$(((OUT_TOKENS % 1000) / 100))K"

# Use main worktree path for project name (handles worktrees correctly); the first line names it
DIR_NAME=${PROJECT_DIR##*/}
BRANCH=""
WORKTREES=$(git -C "$PROJECT_DIR" worktree list --porcelain 2>/dev/null)
if [ -n "$WORKTREES" ]; then
  MAIN_WORKTREE=${WORKTREES%%$'\n'*}
  DIR_NAME=${MAIN_WORKTREE##*/}
  BRANCH=$(git -C "$PROJECT_DIR" rev-parse --abbrev-ref HEAD 2>/dev/null)
fi

# Colors
R="\033[0m"       # Reset
DIM="\033[2m"     # Dim
BOLD="\033[1m"
CYAN="\033[36m"
MAGENTA="\033[35m"
YELLOW="\033[33m"
GREEN="\033[32m"
RED="\033[31m"
BLUE="\033[34m"

# Context color based on usage
if [ "$PERCENT" -lt 50 ]; then
  CTX_COLOR=$GREEN
elif [ "$PERCENT" -lt 75 ]; then
  CTX_COLOR=$YELLOW
else
  CTX_COLOR=$RED
fi

# Build dir:branch or just dir
if [ -n "$BRANCH" ]; then
  LOCATION="${CYAN}${DIR_NAME}${DIM}:${R}${MAGENTA}${BRANCH}${R}"
else
  LOCATION="${CYAN}${DIR_NAME}${R}"
fi

echo -e "${LOCATION} ${DIM}│${R} ${BOLD}${MODEL}${R} ${DIM}│${R} ${CTX_COLOR}${PERCENT}%${R} ${DIM}│${R} ${YELLOW}\$${COST}${R} ${DIM}│${R} ${DIM}in:${R}${IN_K} ${DIM}out:${R}${OUT_K} ${DIM}│${R} ${DIM}${SESSION_TIME} api:${API_TIME}${R}"
