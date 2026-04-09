#!/bin/bash
# heartbeat.sh — daily proactive analysis agent
# Runs automatically via PM2 cron every morning at 7am
# Usage: ./scripts/heartbeat.sh
# Output: analysis/daily/YYYY-MM-DD-heartbeat.md + actions/pending.md (appended)

VAULT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DATE=$(date +%Y-%m-%d)
OUTFILE="$VAULT/analysis/daily/${DATE}-heartbeat.md"

echo "[heartbeat] Starting daily analysis — $DATE"

# ─────────────────────────────────────────────────────────
# SCORING FUNCTION
# Decides which wiki pages to surface today.
#
# Inputs:
#   $1 page_path  — full path to the wiki page
#   $2 last_mod   — days since last modification (integer)
#   $3 link_count — number of [[links]] in the file (integer)
#   $4 is_goal    — 1 if page is me/goals.md, else 0
#   $5 is_decision — 1 if page is me/decisions.md, else 0
#
# Output: integer score 0–100 (higher = more urgent to surface)
# Pages scoring above SURFACE_THRESHOLD appear in today's brief.
#
# Formula (bounded hybrid):
#   base  = days_stale × 5         (primary signal)
#   hub   = link_count / 2         (importance proxy, dampened)
#   boost = goal×15 + decision×10  (type priority)
#   score = min(base + hub + boost, 100)
# ─────────────────────────────────────────────────────────
score_page() {
  local page_path="$1"
  local last_mod="$2"
  local link_count="$3"
  local is_goal="$4"
  local is_decision="$5"

  local base=$(( last_mod * 5 ))
  local hub=$(( (link_count > 0 ? ( (link_count + 1) > 1 ? ( (link_count + 1) / 2 ) : 1 ) : 0) ))
  local boost=$(( is_goal * 15 + is_decision * 10 ))
  local score=$(( base + hub + boost ))
  (( score > 100 )) && score=100
  echo $score
}

SURFACE_THRESHOLD=50

# ─────────────────────────────────────────────────────────
# Scan wiki pages, score each, return top 10 above threshold
# ─────────────────────────────────────────────────────────
rank_pages() {
  local results=()
  local today_epoch
  today_epoch=$(date +%s)

  while IFS= read -r -d '' page; do
    local mod_epoch
    mod_epoch=$(stat -f %m "$page" 2>/dev/null || stat -c %Y "$page" 2>/dev/null)
    local last_mod=$(( (today_epoch - mod_epoch) / 86400 ))

    local link_count
    link_count=$(grep -o '\[\[' "$page" 2>/dev/null | wc -l | tr -d ' ')

    local is_goal=0
    local is_decision=0
    [[ "$page" == *"/me/goals"* ]] && is_goal=1
    [[ "$page" == *"/me/decisions"* ]] && is_decision=1

    local score
    score=$(score_page "$page" "$last_mod" "$link_count" "$is_goal" "$is_decision")

    if [ "$score" -gt "$SURFACE_THRESHOLD" ] 2>/dev/null; then
      results+=("$score|${last_mod}d stale|$page")
    fi
  done < <(find "$VAULT" \
    -not -path "*/raw/*" \
    -not -path "*/scripts/*" \
    -not -path "*/analysis/*" \
    -not -path "*/.automation/*" \
    -not -path "*/.obsidian/*" \
    -name "*.md" -print0)

  printf '%s\n' "${results[@]}" | sort -t'|' -k1 -nr | head -10
}

RANKED=$(rank_pages)
RANKED_LIST="${RANKED:-"(no pages above staleness threshold today)"}"

cd "$VAULT" && claude --dangerously-skip-permissions -p "
You are a proactive analysis agent running a daily heartbeat on $DATE.

## Pre-scored pages needing attention (score > $SURFACE_THRESHOLD):
$RANKED_LIST

## Tasks (execute in order):

1. Read [[me/me.md]], [[me/goals.md]], [[me/decisions.md]]
2. Check [[insights/]] — read any YYYY-MM.md files present
3. Read [[analysis/contradictions.md]]
4. Read [[log.md]] — last 20 entries
5. Read the 3 most recent session pages from [[sessions/]]

## Write the daily brief to: $OUTFILE

Format:
---
type: heartbeat
date: $DATE
---

# Daily Brief — $DATE

## Surfaced today (stale or drifting pages)
<From pre-scored list above — what needs attention and why>

## Goal drift check
<Are recent sessions aligned with goals in me/goals.md? Any silent drift?>

## Open questions unresolved >7 days
<List open questions from any wiki page not yet addressed>

## Insight candidates
<1-2 patterns worth promoting to insights/ based on recent activity>

## Today's recommended focus
<Single most important thing to work on or think about today>

## Append any new actions to $VAULT/actions/pending.md
Use the format from [[actions/pending.md]].

Execute now. No preamble.
" --allowedTools "Read,Write,Edit,Bash" 2>>"$VAULT/.automation/ingest-error.log"

echo "[heartbeat] Done → $OUTFILE"
