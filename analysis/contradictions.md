---
type: analysis
updated: YYYY-MM-DD
---

# Contradiction Log

Auto-populated by the ingest pipeline when a new entry conflicts with existing wiki content.
Review and resolve manually or via `./scripts/challenge.sh`.

## Format
```
### [YYYY-MM-DD] <short label>
**File A:** [[page]] — "<quote>"
**File B:** [[page or raw file]] — "<quote>"
**Status:** open | resolved | dismissed
**Notes:** <resolution or reason for dismissal>
```

## Open Contradictions
_(none yet — auto-populated on ingest)_

## Resolved
_(auto-populated)_

## Links
- [[insights/_schema.md]], [[actions/pending.md]]
