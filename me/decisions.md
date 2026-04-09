---
type: entity
updated: YYYY-MM-DD
sources: 0
---

# Decisions Log

## Summary
Major decisions with reasoning. Updated automatically from Claude session logs.

---

### YYYY-MM-DD — Build entity-centric LLM wiki
**Decision:** Use entity-centric hub model for personal knowledge base.
**Reasoning:** Tag-based wikis collapse past ~200 files. Domain silos prevent cross-domain graph links. Entity-centric gives strongest Obsidian graph and lowest per-session token cost (~650 tokens).
**Links:** [[me/me.md]]

---

### YYYY-MM-DD — Fully automated ingest (no manual steps)
**Decision:** Use Stop hook + fswatch watcher for zero-friction automation.
**Reasoning:** Manual systems don't stick. fswatch on macOS handles file drops; Stop hook handles session logs via transcript_path.
**Links:** [[me/me.md]]

---

### YYYY-MM-DD — Create global CLAUDE.md for cross-session wiki context
**Decision:** Write `~/.claude/CLAUDE.md` pointing all Claude sessions to the wiki.
**Reasoning:** Without a global CLAUDE.md, every Claude session outside the vault starts cold. The global file ensures pointers to me.md, acme.md, goals.md, log.md, and index.md are always loaded.
**Links:** [[sessions/example-wiki-setup.md]]

---

### YYYY-MM-DD — Choose B2B SaaS pricing model over usage-based
**Decision:** Launch with seat-based pricing at $49/seat/month.
**Reasoning:** Usage-based is harder to forecast for customers; seat-based maps to their headcount budgeting. Can migrate to hybrid later once we understand consumption patterns.
**Links:** [[acme/product/decisions.md]]

## Links
- [[me/me.md]], [[acme/acme.md]]
