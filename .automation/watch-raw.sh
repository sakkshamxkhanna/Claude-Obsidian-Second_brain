#!/bin/bash
# watch-raw.sh — watches raw/ subfolders, triggers ingest on new files
# Run as a pm2 background process: pm2 start .automation/watch-raw.sh --name wiki-watcher

VAULT="$(cd "$(dirname "$0")/.." && pwd)"
WATCH_DIRS=(
  "$VAULT/raw/notes"
  "$VAULT/raw/articles"
  "$VAULT/raw/books"
  "$VAULT/raw/sessions"
)

echo "[watcher] Started at $(date)" >> "$VAULT/.automation/watcher.log"

fswatch -0 --event Created --event Updated "${WATCH_DIRS[@]}" | while IFS= read -r -d '' changed_file; do
  # Skip if already in processed/, not a .md file, or empty path
  if [[ "$changed_file" == *"/processed/"* ]]; then
    continue
  fi
  if [[ "$changed_file" != *.md ]]; then
    continue
  fi
  if [ ! -f "$changed_file" ]; then
    continue
  fi

  # Small delay to ensure file is fully written
  sleep 2

  echo "[watcher] New file detected: $changed_file" >> "$VAULT/.automation/watcher.log"
  bash "$VAULT/.automation/ingest.sh" "$changed_file" >> "$VAULT/.automation/watcher.log" 2>&1
done
