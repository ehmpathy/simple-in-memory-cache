#!/usr/bin/env bash
######################################################################
# .what = wait until the global commit switch opens, then exit 0
#
# .why  = a sponsor may grant local commits while the global switch
#         stays closed; a driver told to commit "the moment it opens"
#         needs one paved wait, not a hand-rolled poll loop
#
# usage:
#   rhx await.commit.uses.global                  # poll each 30s, give up after 1800s
#   rhx await.commit.uses.global --every 15 --for 600
#
# guarantee:
#   - reads the meter only (git.commit.uses get); never writes it
#   - exit 0 once the meter no longer reports `global: blocked`
#   - exit 2 when the bound passes with the switch still closed
#   - exit 1 when the meter read itself fails
######################################################################

set -euo pipefail

# read named args
every=30
for_secs=1800
while [ $# -gt 0 ]; do
  case "$1" in
    --every) every="$2"; shift 2 ;;
    --for) for_secs="$2"; shift 2 ;;
    --skill | --repo | --role) shift 2 ;; # rhx routes via these; not ours
    -h | --help) sed -n '2,19p' "$0"; exit 0 ;;
    *) echo "✋ ConstraintError: unknown arg '$1'; see --help" >&2; exit 2 ;;
  esac
done

# poll the meter until the global switch opens or the bound passes
waited=0
while true; do
  meter=$(rhx git.commit.uses get) || { echo '💥 MalfunctionError: could not read the commit meter' >&2; exit 1; }
  if ! printf '%s\n' "$meter" | grep -q 'global: blocked'; then
    echo "🐢 global commit switch open, after ${waited}s"
    exit 0
  fi
  if [ "$waited" -ge "$for_secs" ]; then
    echo "✋ ConstraintError: global commit switch still closed after ${for_secs}s" >&2
    echo '   └─ fix: a human runs `rhx git.commit.uses allow --global`, then rerun this wait' >&2
    exit 2
  fi
  sleep "$every"
  waited=$((waited + every))
done
