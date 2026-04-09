#!/bin/bash
# ingest.sh — called by watch-raw.sh with a single file path argument
# Runs Claude headless to ingest the file into the wiki

VAULT="$(cd "$(dirname "$0")/.." && pwd)"
FILE="$1"

if [ -z "$FILE" ] || [ ! -f "$FILE" ]; then
  echo "[ingest] ERROR: file not found: $FILE" >&2
  exit 1
fi

# Determine source type from path
if [[ "$FILE" == */raw/sessions/* ]]; then
  SOURCE_TYPE="session"
elif [[ "$FILE" == */raw/notes/* ]]; then
  SOURCE_TYPE="journal"
elif [[ "$FILE" == */raw/articles/* ]]; then
  SOURCE_TYPE="article"
elif [[ "$FILE" == */raw/books/* ]]; then
  SOURCE_TYPE="book"
else
  SOURCE_TYPE="general"
fi

echo "[ingest] Processing $SOURCE_TYPE: $FILE"

cd "$VAULT" && claude --dangerously-skip-permissions -p "
You are the wiki maintenance agent for this vault. Ingest the following file.

Source type: $SOURCE_TYPE
File path: $FILE

Follow the ingest workflow exactly:
1. Read the file at: $FILE
2. Write a compressed processing record to raw/processed/$(date +%Y-%m-%d)-$(basename "$FILE" .md)-summary.md
3. Update all relevant entity pages based on source type:
   - session → sessions/YYYY-MM-DD-topic.md + me/decisions.md + project page
   - journal → me/me.md + me/health.md or me/goals.md as relevant
   - article → topics/[topic].md
   - book → reading/[book-title].md
4. Update index.md if new pages were created
5. Append one line to log.md: ## [$(date +%Y-%m-%d)] $SOURCE_TYPE | $(basename "$FILE")
6. Move the original file to raw/processed/$(basename "$FILE")

Do this now. No need to explain, just execute.
" --allowedTools "Read,Write,Edit,Bash" 2>>"$VAULT/.automation/ingest-error.log"

echo "[ingest] Done: $FILE"
