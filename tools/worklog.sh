#!/usr/bin/env bash
# =============================================================================
# MediBook work journal (macOS / Linux)
# Saves a snapshot of lib/, test/ and pubspec.yaml every 5 minutes while you
# work. It records ONLY these project files and the time of each snapshot.
# Nothing outside this project folder is read or recorded.
#
#   Start:  bash tools/worklog.sh        (from your project's root folder)
#   Stop:   press Ctrl+C
# =============================================================================
set -u
INTERVAL=300                       # seconds between snapshots
cd "$(dirname "$0")/.." || exit 1  # project root (script lives in tools/)

if [ ! -f pubspec.yaml ]; then
  echo "Run this from inside your Flutter project (pubspec.yaml not found)."; exit 1
fi
command -v git >/dev/null || { echo "git is required."; exit 1; }

J=(git --git-dir=.worklog --work-tree=.)
if [ ! -d .worklog ]; then
  git init -q --bare .worklog
  "${J[@]}" config user.name  "worklog"
  "${J[@]}" config user.email "worklog@local"
  "${J[@]}" config core.autocrlf false
  echo "Work journal created in .worklog/"
fi
# keep the journal out of the student's own repository
grep -qx '.worklog/' .gitignore 2>/dev/null || echo '.worklog/' >> .gitignore

log() { echo "$1 $(date -u +%Y-%m-%dT%H:%M:%SZ) host=$(hostname)" >> .worklog/sessions.log; }

snapshot() {
  "${J[@]}" add -A -- lib test pubspec.yaml 2>/dev/null
  if ! "${J[@]}" diff --cached --quiet 2>/dev/null; then
    "${J[@]}" commit -q -m "snapshot $(date -u +%Y-%m-%dT%H:%M:%SZ)" && \
      echo "[$(date +%H:%M)] snapshot saved"
  fi
}

log START
trap 'snapshot; log STOP; echo "Work journal stopped."; exit 0' INT TERM
echo "Work journal running. Keep this window open while you work. Ctrl+C to stop."
while true; do
  snapshot
  sleep "$INTERVAL" &
  wait $!
done
