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

# ─────────────────────────────────────────────────────────
# Pass 2: Insight extraction + contradiction detection
# Runs after the standard ingest pass.
# ─────────────────────────────────────────────────────────
MONTH=$(date +%Y-%m)
INSIGHTS_FILE="$VAULT/insights/${MONTH}.md"

if [ ! -f "$INSIGHTS_FILE" ]; then
  cat > "$INSIGHTS_FILE" <<EOF
---
type: insights
month: $MONTH
updated: $(date +%Y-%m-%d)
---

# Insights — $(date +"%B %Y")

## Links
- [[insights/_schema.md]], [[me/decisions.md]], [[analysis/contradictions.md]]
EOF
fi

cd "$VAULT" && claude --dangerously-skip-permissions -p "
You are the insight extraction and contradiction detection agent.

A file was just ingested:
- Source type: $SOURCE_TYPE
- Processing record: raw/processed/$(date +%Y-%m-%d)-$(basename "$FILE" .md)-summary.md

## Task 1: Extract insights
Read the processing record above.
Read [[insights/_schema.md]] for the insight format.
Read [[insights/${MONTH}.md]].

If the content contains a realization or lesson that is:
- non-obvious (not generic advice)
- specific to this vault's user and situation
- likely to remain true for >1 month

Append it to [[insights/${MONTH}.md]] using the format from _schema.md.
If no such insight exists, skip silently.

## Task 2: Check for contradictions
Read [[me/me.md]], [[me/decisions.md]], [[insights/${MONTH}.md]].
Compare the ingested content against existing wiki content.

If you find a genuine contradiction (not just nuance), append to [[analysis/contradictions.md]]:
### [$(date +%Y-%m-%d)] <short label>
**File A:** <existing page> — \"<quote>\"
**File B:** <new file basename> — \"<quote>\"
**Status:** open
**Notes:** <brief description of the tension>

If no contradiction, skip silently.

Execute now. Write only if there is something genuinely worth writing.
" --allowedTools "Read,Write,Edit,Bash" 2>>"$VAULT/.automation/ingest-error.log"

echo "[ingest] Insight pass done: $FILE"
