#!/usr/bin/env bash
# ~/.claude/statusline.sh
# Claude Code status line: [Model] | dir | branch | ctx 42% | $0.12

input=$(cat)

model=$(echo "$input"   | jq -r '.model.display_name // "Claude"')
cwd=$(echo "$input"     | jq -r '.workspace.current_dir // .cwd // ""')
dir=$(basename "$cwd")
[ -z "$dir" ] && dir="~"

branch=$(git -C "$cwd" --no-optional-locks symbolic-ref --short HEAD 2>/dev/null)

used_pct=$(echo "$input" | jq -r '.context_window.used_percentage // empty')
if [ -n "$used_pct" ]; then
  ctx_str="ctx $(printf '%.0f' "$used_pct")%"
else
  ctx_str="ctx 0%"
fi

cost=$(echo "$input" | jq -r '.cost.total_cost_usd // empty')
if [ -n "$cost" ]; then
  cost_str=$(printf '$%.2f' "$cost")
else
  cost_str='$0.00'
fi

parts="$model | $dir"
[ -n "$branch" ] && parts="$parts | $branch"
parts="$parts | $ctx_str | $cost_str"

printf '%s' "$parts"
