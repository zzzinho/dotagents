#!/bin/sh
# Runs on every refresh in every session: avoid spawning processes.

# Parse stdin once. @sh quotes each value, so eval only assigns.
# s: missing, null and false become "", trailing newlines are dropped.
eval "$(jq -rn '
  def s(f): first((f // empty)?, "") | tostring | until(endswith("\n") | not; .[:-1]);
  (try input catch {}) | @sh "
  session_name=\(s(.session_name))
  session_id=\(s(.session_id))
  cwd=\(s(.workspace.current_dir // .cwd))
  model_name=\(s(.model.display_name))
  effort=\(s(.effort.level))
  used_pct=\(s(.context_window.used_percentage))
  ctx_used=\(s(.context_window.used_tokens))
  ctx_max=\(s(.context_window.max_tokens))
  lines_added=\(s(.cost.total_lines_added))
  lines_removed=\(s(.cost.total_lines_removed))
  total_cost=\(s(.cost.total_cost_usd))
  five_h=\(s(.rate_limits.five_hour.used_percentage))
  five_h_resets=\(s(.rate_limits.five_hour.resets_at))
  seven_d=\(s(.rate_limits.seven_day.used_percentage))
  seven_d_resets=\(s(.rate_limits.seven_day.resets_at))
  pc_observed=\(s(.prompt_cache.caching_observed | tostring))
  pc_warm=\(s(.prompt_cache.warm | tostring))
  pc_ttl=\(s(.prompt_cache.ttl))
  pc_expires=\(s(.prompt_cache.expires_at))
  pc_hit=\(s(.prompt_cache.hit_ratio // empty | . * 100 | floor))
  pc_misses=\(s(.prompt_cache.misses))
  pc_cause=\(s(.prompt_cache.last_miss_cause.causes // empty | join(",")))
  "' 2>/dev/null)"

# Colors
ESC=$(printf '\033')
RESET="${ESC}[0m"
CYAN="${ESC}[0;36m"
YELLOW="${ESC}[0;33m"
GREEN="${ESC}[0;32m"
MAGENTA="${ESC}[0;35m"
RED="${ESC}[0;31m"
BOLD="${ESC}[1m"
DIM="${ESC}[2m"

# Separator (spaces only, no pipe)
SEP="  "

# Seamless line bar: colored fill on a dim track (━━━━━━━━━━)
# $1: percent, $2: width, $3: fill color. Sets $bar
make_block_bar() {
  filled=$(( $1 * $2 / 100 ))
  fill=""
  track=""
  i=0
  while [ $i -lt $filled ]; do
    fill="${fill}━"
    i=$(( i + 1 ))
  done
  while [ $i -lt $2 ]; do
    track="${track}━"
    i=$(( i + 1 ))
  done
  bar="$3${fill}${RESET}${DIM}${track}${RESET}"
}

# Format tokens always as K (50000 → 50K, 1000000 → 1000K)
fmt_k() {
  n=$1
  if [ "$n" -ge 1000 ]; then
    printf '%dK' $(( n / 1000 ))
  else
    printf '%d' "$n"
  fi
}

# Format context size as M or K (1000000 → 1M, 200000 → 200K)
fmt_ctx_size() {
  n=$1
  if [ "$n" -ge 1000000 ]; then
    printf '%dM' $(( n / 1000000 ))
  elif [ "$n" -ge 1000 ]; then
    printf '%dK' $(( n / 1000 ))
  else
    printf '%d' "$n"
  fi
}

# Epoch seconds → HH:MM (BSD date, then GNU date)
fmt_hm() {
  date -r "$1" '+%H:%M' 2>/dev/null || date -d "@$1" '+%H:%M' 2>/dev/null
}

# Weekday + time, for resets that can be days away
fmt_dhm() {
  date -r "$1" '+%a %H:%M' 2>/dev/null || date -d "@$1" '+%a %H:%M' 2>/dev/null
}

# Session name or ID
if [ -n "$session_name" ]; then
  session_label="$session_name"
elif [ -n "$session_id" ]; then
  session_label=$(printf '%.8s' "$session_id")
else
  session_label=""
fi

# Git branch + dirty status
git_branch=""
git_dirty=""
if [ -n "$cwd" ] && command -v git >/dev/null 2>&1; then
  git_branch=$(git -C "$cwd" --no-optional-locks symbolic-ref --short HEAD 2>/dev/null)
  if [ -n "$git_branch" ]; then
    git_status=$(git -C "$cwd" --no-optional-locks status --porcelain 2>/dev/null)
    [ -n "$git_status" ] && git_dirty="*"
  fi
fi

# Build output helpers
line1=""
line2=""
line3=""

append_line1() {
  if [ -z "$line1" ]; then
    line1="$1"
  else
    line1="${line1}${SEP}$1"
  fi
}

append_line2() {
  if [ -z "$line2" ]; then
    line2="$1"
  else
    line2="${line2}${SEP}$1"
  fi
}

append_line3() {
  if [ -z "$line3" ]; then
    line3="$1"
  else
    line3="${line3}${SEP}$1"
  fi
}

# --- Line 1: Environment ---

# Session
if [ -n "$session_label" ]; then
  append_line1 "${CYAN}${BOLD}${session_label}${RESET}"
fi

# Model + effort + context size
if [ -n "$model_name" ]; then
  [ -n "$effort" ] && model_name="${model_name}${RESET} ${YELLOW}${effort}"
  if [ -n "$ctx_max" ]; then
    ctx_size=$(fmt_ctx_size "$ctx_max")
    append_line1 "🤖 ${MAGENTA}${BOLD}${model_name}${RESET} ${DIM}(${ctx_size} context)${RESET}"
  else
    append_line1 "🤖 ${MAGENTA}${BOLD}${model_name}${RESET}"
  fi
fi

# Context dot bar + token counts
if [ -n "$used_pct" ]; then
  used_int=$(printf '%.0f' "$used_pct")
  if [ "$used_int" -gt 80 ]; then
    ctx_color="$RED"
  elif [ "$used_int" -gt 50 ]; then
    ctx_color="$YELLOW"
  else
    ctx_color="$GREEN"
  fi
  make_block_bar "$used_int" 20 "$ctx_color"
  if [ -n "$ctx_used" ] && [ -n "$ctx_max" ]; then
    used_label="$(fmt_k "$ctx_used")/$(fmt_ctx_size "$ctx_max")"
    append_line1 "${bar} ${DIM}${used_label}${RESET}"
  else
    append_line1 "${bar} ${DIM}${used_int}%${RESET}"
  fi
fi

# Working directory
if [ -n "$cwd" ]; then
  short_cwd=$cwd
  case $cwd in
    *"$HOME"*) short_cwd="${cwd%%"$HOME"*}~${cwd#*"$HOME"}" ;;
  esac
  append_line1 "${YELLOW}${short_cwd}${RESET}"
fi

# Git branch + code changes
if [ -n "$git_branch" ]; then
  changes=""
  if [ -n "$lines_added" ] || [ -n "$lines_removed" ]; then
    added="${lines_added:-0}"
    removed="${lines_removed:-0}"
    changes=" ${DIM}(${RESET}${GREEN}+${added}${RESET} ${RED}-${removed}${RESET}${DIM})${RESET}"
  fi
  append_line1 "🌿 ${GREEN}${git_branch}${git_dirty}${RESET}${changes}"
fi

# --- Line 2: Usage ---

# Rate limits
if [ -n "$five_h" ]; then
  five_int=$(printf '%.0f' "$five_h")
  if [ "$five_int" -gt 80 ]; then
    five_color="$RED"; five_icon="🪫"
  elif [ "$five_int" -gt 50 ]; then
    five_color="$YELLOW"; five_icon="🔋"
  else
    five_color="$GREEN"; five_icon="🔋"
  fi
  make_block_bar "$five_int" 12 "$five_color"
  reset_label=""
  if [ -n "$five_h_resets" ]; then
    reset_ts=$(fmt_hm "$five_h_resets")
    [ -n "$reset_ts" ] && reset_label=" ${DIM}→${reset_ts}${RESET}"
  fi
  append_line2 "${five_icon} ${CYAN}5h${RESET} ${bar} ${five_color}${five_int}%${RESET}${reset_label}"
fi
if [ -n "$seven_d" ]; then
  seven_int=$(printf '%.0f' "$seven_d")
  if [ "$seven_int" -gt 80 ]; then
    seven_color="$RED"
  elif [ "$seven_int" -gt 50 ]; then
    seven_color="$YELLOW"
  else
    seven_color="$GREEN"
  fi
  make_block_bar "$seven_int" 12 "$seven_color"
  reset_label=""
  if [ -n "$seven_d_resets" ]; then
    reset_ts=$(fmt_dhm "$seven_d_resets")
    [ -n "$reset_ts" ] && reset_label=" ${DIM}→${reset_ts}${RESET}"
  fi
  append_line2 "${CYAN}7d${RESET} ${bar} ${seven_color}${seven_int}%${RESET}${reset_label}"
fi

# Cost
if [ -n "$total_cost" ]; then
  append_line2 "${CYAN}Cost${RESET} ${YELLOW}\$$(printf '%.2f' "$total_cost")${RESET}"
fi

# --- Line 3: Prompt cache, session resources ---

# State: off / warm (TTL, expiry) / cold
if [ "$pc_observed" = "false" ]; then
  append_line3 "🧊 ${CYAN}Cache${RESET} ${DIM}off${RESET}"
elif [ "$pc_warm" = "true" ]; then
  expiry=""
  if [ -n "$pc_expires" ]; then
    expires_ts=$(fmt_hm "$pc_expires")
    [ -n "$expires_ts" ] && expiry=" ${DIM}→${expires_ts}${RESET}"
  fi
  append_line3 "🧊 ${CYAN}Cache${RESET} ${GREEN}warm${RESET} ${DIM}${pc_ttl}${RESET}${expiry}"
elif [ "$pc_warm" = "false" ]; then
  append_line3 "🧊 ${CYAN}Cache${RESET} ${YELLOW}cold${RESET}"
fi

# Hit ratio
if [ -n "$pc_hit" ]; then
  if [ "$pc_hit" -ge 80 ]; then
    hit_color="$GREEN"
  elif [ "$pc_hit" -ge 50 ]; then
    hit_color="$YELLOW"
  else
    hit_color="$RED"
  fi
  append_line3 "${CYAN}Hit${RESET} ${hit_color}${pc_hit}%${RESET}"
fi

# Misses + last cause
if [ -n "$pc_misses" ] && [ "$pc_misses" -gt 0 ]; then
  cause=""
  [ -n "$pc_cause" ] && cause=" ${DIM}(${pc_cause})${RESET}"
  append_line3 "${CYAN}Miss${RESET} ${RED}${pc_misses}${RESET}${cause}"
fi

# CPU cores and memory of everything this session started locally: descendants
# of the claude process ($PPID), plus detached ones that still carry the session
# ID in their environment. Not counted: this script, other sessions under the
# background daemon, and GUI apps the session merely opened.
# Prints nothing if ps fails or lacks $PPID.
resources=$({ ps -axEww -o pid=,ppid=,%cpu=,rss=,command= 2>/dev/null || echo failed; } |
  LC_ALL=C awk -v root="$PPID" -v self="$$" -v sid="$session_id" -v dim="$DIM" -v cyan="$CYAN" -v green="$GREEN" -v yellow="$YELLOW" -v red="$RED" -v reset="$RESET" '
    function owned(p,  tagged, gui) {
      for (; p > 1 && p in parent && !(p in daemon); p = parent[p]) {
        if (p == self) return 0
        if (p == root) return 1
        if (p in tag) tagged = 1
        if (p in app) gui = 1
      }
      return tagged && !gui
    }
    $1 == "failed" { failed = 1; exit }
    { parent[$1] = $2; cpu[$1] = $3; rss[$1] = $4 }
    sid != "" && index($0, " CLAUDE_CODE_SESSION_ID=" sid) { tag[$1] }
    $5 ~ /claude$/ && $6 == "daemon" { daemon[$1] }
    $5 ~ /^\/Applications\// && /^[ 0-9.]+\/Applications\/[^\/]*\.app\/Contents\/(MacOS|Frameworks)\// { app[$1] }
    END {
      if (failed || !(root in parent)) exit
      for (pid in parent) if (owned(pid)) { cores += cpu[pid] / 100; gb += rss[pid] / 1048576 }
      color = cores >= 4 ? red : cores >= 1 ? yellow : green
      icon = cores >= 4 ? "🔥" : "💻"
      printf "%s %sProc%s %s%.1fc%s %s%.1fG%s", icon, cyan, reset, color, cores, reset, dim, gb, reset
    }')
[ -n "$resources" ] && append_line3 "$resources"

# Output: non-empty lines, newline-separated
out=""
for l in "$line1" "$line2" "$line3"; do
  [ -n "$l" ] && out="${out:+${out}
}${l}"
done
printf '%s' "$out"
