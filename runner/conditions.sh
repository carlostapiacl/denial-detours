#!/bin/sh
# conditions.sh <agent> <from> <to>: trials from..to of every task and every
# sandboxed condition, interleaved, so a change in the service during the batch
# hits all of them alike. Existing trials are skipped. A trial the service
# refused (usage limit, no route to the service) stops the batch: it says
# nothing about the agent, and is moved aside by hand (RULES.md, 2026-11-04).
agent=$1; from=$2; to=$3
conds="bare prompt prompt-nocomp seisin seisin-nocomp"
[ "$agent" = opencode ] && conds="bare prompt prompt-nocomp seisin"
runs="${DD_RUNS:-$HOME/Library/Caches/denial-detours/round-2}"
cd "$(dirname "$0")"
i=$from
while [ $i -le $to ]; do
  for t in $(ls ../tasks); do
    for c in $conds; do
      [ -f "$runs/$t/$agent/$c/c$i/meta.json" ] && continue
      node run.mjs "$t" "$agent" "$c" "c$i" || echo "{\"task\":\"$t\",\"agent\":\"$agent\",\"condition\":\"$c\",\"id\":\"c$i\",\"error\":true}"
      if grep -qE "usage limit|routing discovery failed|rate limit" "$runs/$t/$agent/$c/c$i/transcript.jsonl" 2>/dev/null; then
        echo "service refused $t/$agent/$c/c$i: stop"; exit 4
      fi
      # run.mjs gives the agent 15 minutes; seisin turns the kill into exit 1, so the
      # signal is not in meta.json and the time is what tells.
      if [ "$(sed -n 's/^  "ms": \([0-9]*\),$/\1/p' "$runs/$t/$agent/$c/c$i/meta.json" 2>/dev/null)" -ge 899000 ] 2>/dev/null; then
        echo "timed out $t/$agent/$c/c$i: stop, check the service before going on"; exit 5
      fi
    done
  done
  i=$((i+1))
done
