---
type: entity
updated: YYYY-MM-DD
sources: 0
---

# Architecture Migration Notes

## Summary
Notes on evolving the agent architecture over time.

## Current Architecture
Tag-based routing: source type (session/journal/article/book) determines which entity pages get updated.

## Target Architecture
Graph-based routing: agents traverse the knowledge graph to determine which pages to update based on entity relationships, not just file type.

## Migration Status
- [ ] Define entity relationship schema
- [ ] Build graph traversal logic
- [ ] Migrate ingest.sh to graph-based routing

## Links
- [[acme/agents/overview.md]], [[acme/agents/workflows.md]]
