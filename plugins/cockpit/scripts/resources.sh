#!/bin/sh
# Prints "<CPU cores> <memory GB> <claude pid>" for everything this session started locally:
# descendants of the claude process ($PPID), plus detached ones that still carry
# the session ID ($1) in their environment. Not counted: this script, other
# sessions under the background daemon, and GUI apps the session merely opened.
# Prints nothing if ps fails or lacks $PPID. The ps output holds every process's
# environment, secrets included: it must not leave this pipe.
{ ps -axEww -o pid=,ppid=,%cpu=,rss=,command= 2>/dev/null || echo failed; } |
  LC_ALL=C awk -v root="$PPID" -v self="$$" -v sid="$1" '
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
      printf "%.2f %.2f %d\n", cores, gb, root
    }'
