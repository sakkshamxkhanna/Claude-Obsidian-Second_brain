#!/bin/bash
# synthesize.sh — merge related concepts into a higher-level insight
# Usage: ./scripts/synthesize.sh "topic or theme to synthesize"
# Output: insights/YYYY-MM.md (appended) + analysis/daily/YYYY-MM-DD-synthesis-<slug>.md

VAULT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TOPIC="$*"
DATE=$(date +%Y-%m-%d)
MONTH=$(date +%Y-%m)
SLUG=$(echo "$TOPIC" | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9]/-/g' | cut -c1-40)
OUTFILE="$VAULT/analysis/daily/${DATE}-synthesis-${SLUG}.md"
INSIGHTS_FILE="$VAULT/insights/${MONTH}.md"

if [ -z "$TOPIC" ]; then
  echo "Usage: $0 \"topic or theme to synthesize\""
  exit 1
fi

echo "[synthesize] Topic: $TOPIC"
echo "[synthesize] Output → $OUTFILE"

# Ensure monthly insights file exists
if [ ! -f "$INSIGHTS_FILE" ]; then
  cat > "$INSIGHTS_FILE" <<EOF
---
type: insights
month: $MONTH
updated: $DATE
---

# Insights — $(date +"%B %Y")

## Links
- [[insights/_schema.md]], [[me/decisions.md]], [[analysis/contradictions.md]]
EOF
fi

cd "$VAULT" && claude --dangerously-skip-permissions -p "
You are a synthesis engine for this second brain vault.

## Task: Synthesize all knowledge about this topic

**Topic:** $TOPIC

## Process (execute in order):
1. Read [[index.md]] to find all pages that might relate to: $TOPIC
2. Read the relevant pages (me/, sessions/, insights/ as appropriate)
3. Find connections, recurring themes, and emergent patterns
4. Identify what's known, what's uncertain, what's missing

## Then write TWO outputs:

### Output 1: Full synthesis report → $OUTFILE
Format:
---
type: synthesis
date: $DATE
topic: \"$TOPIC\"
---

# Synthesis: $TOPIC

## What we know (from existing wiki)
<bullet list of confirmed facts/beliefs from existing pages>

## Patterns found
<recurring themes across multiple entries>

## Tensions / open questions
<what remains unresolved or contradictory>

## Higher-level insight
<the 2-3 sentence insight that emerges — what's true at a higher level of abstraction?>

## Recommended actions
<1-3 concrete next steps>

## Links
<all pages cited>

### Output 2: Append the higher-level insight to $INSIGHTS_FILE
Use the insight format from [[insights/_schema.md]].

Execute now. No preamble.
" --allowedTools "Read,Write,Edit,Bash" 2>>"$VAULT/.automation/ingest-error.log"

echo "[synthesize] Done → $OUTFILE"
