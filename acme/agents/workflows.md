---
type: entity
updated: YYYY-MM-DD
sources: 0
---

# Agent Workflows

## Active Workflows

### Wiki Ingest
- Trigger: New file in raw/ (fswatch)
- Agent: Claude headless via ingest.sh
- Output: Updated entity pages + log.md entry

### Session Capture
- Trigger: Claude Code Stop hook
- Agent: session-capture.js → writes raw session → triggers Wiki Ingest
- Output: Compressed session in sessions/

## Links
- [[acme/agents/overview.md]], [[acme/acme.md]]
