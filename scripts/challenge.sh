#!/bin/bash
# challenge.sh — critique an idea or belief using past context
# Usage: ./scripts/challenge.sh "your idea or belief"
# Output: analysis/daily/YYYY-MM-DD-challenge-<slug>.md

VAULT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IDEA="$*"
DATE=$(date +%Y-%m-%d)
SLUG=$(echo "$IDEA" | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9]/-/g' | cut -c1-40)
OUTFILE="$VAULT/analysis/daily/${DATE}-challenge-${SLUG}.md"

if [ -z "$IDEA" ]; then
  echo "Usage: $0 \"your idea or belief to challenge\""
  exit 1
fi

echo "[challenge] Critiquing: $IDEA"
echo "[challenge] Output → $OUTFILE"

cd "$VAULT" && claude --dangerously-skip-permissions -p "
You are a rigorous intellectual critic for this second brain vault.

## Task: Challenge this idea using past context

**Idea to challenge:** $IDEA

## Process (execute in order):
1. Read [[me/me.md]] to understand the user's identity and beliefs
2. Read [[me/decisions.md]] to find past decisions that relate to this idea
3. Read [[insights/]] for relevant insights (check any YYYY-MM.md files present)
4. Read [[analysis/contradictions.md]] for existing tensions
5. Check [[index.md]] for any other relevant pages

## Then write a critique to: $OUTFILE

Format:
---
type: challenge
date: $DATE
idea: \"$IDEA\"
---

# Challenge: $IDEA

## Steel-man (best version of the idea)
<2-3 sentences — the strongest form of this idea>

## Contradictions with past context
<List specific contradictions found in decisions.md, insights/, or prior sessions>

## Blind spots
<What assumptions is this idea making that may not hold?>

## Verdict
**Confidence in idea:** low | medium | high
**Key risk:** <single most important risk>
**Recommendation:** <adopt / refine / abandon — with one-sentence reason>

## Links
- [[analysis/contradictions.md]], [[me/decisions.md]]

Execute now. No preamble.
" --allowedTools "Read,Write,Edit,Bash" 2>>"$VAULT/.automation/ingest-error.log"

echo "[challenge] Done → $OUTFILE"
