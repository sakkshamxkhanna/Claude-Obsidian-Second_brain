# Claude Vault — Context Loader

## Who I am
→ Read [[me/me.md]] for full profile, goals, beliefs, principles.

## Active work
→ Read [[acme/acme.md]] for startup/project status. (rename acme/ to your project)
→ Read [[me/goals.md]] for current priorities.

## Recent sessions
→ Read [[log.md]] last 5 entries.

## How this wiki works
- index.md = full page catalog (read this to navigate)
- log.md = append-only session/ingest log
- raw/ = immutable source files, never modify
- All other files = LLM-maintained wiki pages

## Thinking Tools (in-session equivalents)
When asked to `/challenge`, `/synthesize`, or `/pattern`, execute the logic inline:
- `/challenge <idea>` → Read me.md + decisions.md + insights/. Find contradictions. Steelman, then critique. Write to analysis/daily/.
- `/synthesize <topic>` → Read all related pages. Find patterns. Extract a higher-level insight. Append to insights/YYYY-MM.md.
- `/pattern [N]` → Read last N log entries + recent sessions. Find recurring themes. Check goal alignment. Write to analysis/daily/.

## Memory Hierarchy
- Identity: me/me.md (beliefs, goals, principles — stable)
- Decisions: me/decisions.md (choices + reasoning)
- Insights: insights/YYYY-MM.md (synthesized lessons — auto-populated)
- Raw: raw/ (unprocessed — never modify)

## Rules for Claude
1. Never modify files inside raw/.
2. Always append to log.md after any operation.
3. Update index.md when creating new pages.
4. Link every new page to at least one existing page.
5. When ingesting a session log, update me/decisions.md and the relevant project/topic page.
6. Keep me.md under 500 tokens. Synthesize, never accumulate.
7. Move processed raw files to raw/processed/ after ingest.
8. When extracting insights, append to insights/YYYY-MM.md using the format in insights/_schema.md.
9. When detecting contradictions, append to analysis/contradictions.md.
