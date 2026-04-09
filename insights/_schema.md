---
type: schema
layer: insights
---

# Insights Layer — Schema

## Purpose
The Insights layer sits between Raw Capture and Identity/Decisions.
It holds synthesized lessons — patterns noticed, realizations reached, lessons extracted from experience.
Unlike decisions (which log *choices*), insights log *understanding*.

## Insight Format

```md
### [YYYY-MM-DD] <title>
**Source:** <what triggered this insight — session, pattern run, manual>
**Confidence:** low | medium | high
**Linked to:** [[page]], [[page]]

<2-4 sentence insight body. What was understood? Why does it matter?>

**Actions spawned:** <none | link to actions/pending.md entry>
```

## Files
- `insights/YYYY-MM.md` — monthly rolling log (auto-populated by ingest pipeline)
- `insights/evergreen/` — timeless insights promoted from monthly logs

## Promotion Rule
An insight is promoted to `evergreen/` when:
- it has been referenced ≥3 times across sessions, OR
- it directly shaped a decision in `me/decisions.md`

## Links
- [[me/decisions.md]], [[analysis/contradictions.md]]
