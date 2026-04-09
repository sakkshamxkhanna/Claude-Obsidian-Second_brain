#!/bin/bash
# pattern.sh — detect recurring themes or behavioral patterns over time
# Usage: ./scripts/pattern.sh [N=30]   (analyze last N log entries)
# Output: analysis/daily/YYYY-MM-DD-patterns.md

VAULT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
N="${1:-30}"
DATE=$(date +%Y-%m-%d)
OUTFILE="$VAULT/analysis/daily/${DATE}-patterns.md"

echo "[pattern] Analyzing last $N log entries"
echo "[pattern] Output → $OUTFILE"

LOG_EXCERPT=$(tail -n "$((N * 3))" "$VAULT/log.md")

cd "$VAULT" && claude --dangerously-skip-permissions -p "
You are a pattern recognition engine for this second brain vault.

## Task: Detect recurring themes in the last $N log entries

## Log excerpt (last $N entries):
$LOG_EXCERPT

## Process:
1. Read [[log.md]] to see the full recent history
2. Read [[me/goals.md]] for current stated priorities
3. Read [[me/decisions.md]] for the decision pattern
4. Check [[insights/]] for any YYYY-MM.md files present
5. Scan [[sessions/]] — read the 5 most recent session pages

## Then write a pattern analysis to: $OUTFILE

Format:
---
type: pattern-analysis
date: $DATE
entries-analyzed: $N
---

# Pattern Analysis — $DATE

## Recurring themes
<3-5 themes that appear across multiple sessions/entries, with frequency counts>

## Behavioral patterns
<What behaviors, decisions, or concerns keep recurring? Healthy pattern or a loop?>

## Goal alignment check
<Are recent sessions aligned with stated goals in me/goals.md? Where is there drift?>

## Underutilized areas
<What wiki pages or topics haven't been touched in a while?>

## Insight candidates
<2-3 patterns strong enough to promote to insights/YYYY-MM.md>

## Recommended focus
<Single most important thing to pay attention to based on patterns>

## Links
- [[me/goals.md]], [[me/decisions.md]], [[log.md]]

Execute now. No preamble.
" --allowedTools "Read,Write,Edit,Bash" 2>>"$VAULT/.automation/ingest-error.log"

echo "[pattern] Done → $OUTFILE"
