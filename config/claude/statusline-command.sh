#!/usr/bin/env bash
# Status line: model | context tokens used/max | cache hit rate | subscription usage
input=$(cat)

model=$(echo "$input" | jq -r '.model.display_name // "unknown"')
used=$(echo "$input" | jq -r '.context_window.total_input_tokens // empty')
max=$(echo "$input" | jq -r '.context_window.context_window_size // empty')
pct=$(echo "$input" | jq -r '.context_window.used_percentage // empty')
hit=$(echo "$input" | jq -r '.prompt_cache.hit_ratio // empty')
five=$(echo "$input" | jq -r '.rate_limits.five_hour.used_percentage // empty')
week=$(echo "$input" | jq -r '.rate_limits.seven_day.used_percentage // empty')

fmt() { awk -v n="$1" 'BEGIN{ if (n>=1000000) printf "%.1fM", n/1000000; else if (n>=1000) printf "%.1fk", n/1000; else printf "%d", n }'; }

out=$(printf '\033[36m%s\033[0m' "$model")

if [ -n "$used" ] && [ -n "$max" ]; then
  ctx="$(fmt "$used")/$(fmt "$max")"
  [ -n "$pct" ] && ctx="$ctx ($(printf '%.0f' "$pct")%)"
else
  ctx="0/$( [ -n "$max" ] && fmt "$max" || echo '?')"
fi
out="$out | ctx $ctx"

if [ -n "$hit" ]; then
  out="$out | cache $(awk -v r="$hit" 'BEGIN{printf "%.0f", r*100}')%"
else
  out="$out | cache n/a"
fi

lim=""
[ -n "$five" ] && lim="5h:$(printf '%.0f' "$five")%"
[ -n "$week" ] && lim="$lim 7d:$(printf '%.0f' "$week")%"
[ -n "$lim" ] && out="$out | $lim"

printf '%s' "$out"
