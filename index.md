---
type: index
updated: YYYY-MM-DD
---

# Wiki Index

## Memory Hierarchy
```
Identity (me/)               ← Who you are, beliefs, goals — stable
    ↓
Decisions (me/decisions.md)  ← Choices made + reasoning
    ↓
Insights (insights/)         ← Synthesized lessons — extracted automatically
    ↓
Raw Capture (raw/)           ← Unprocessed inputs — immutable source of truth
```

## Core
- [[me/me.md]] — Master personal profile: identity, beliefs, goals, principles
- [[me/health.md]] — Health, habits, routines, patterns
- [[me/decisions.md]] — Major decisions log with reasoning
- [[me/goals.md]] — Active goals, progress, outcomes

## Thinking Tools (run from vault root)
- `./scripts/challenge.sh "idea"` — Critique an idea using past context → `analysis/daily/`
- `./scripts/synthesize.sh "topic"` — Merge related concepts into insight → `insights/YYYY-MM.md`
- `./scripts/pattern.sh [N]` — Detect recurring themes across last N entries → `analysis/daily/`
- `./scripts/heartbeat.sh` — Daily proactive brief (auto-runs 7am via PM2)

## Insights Layer
- [[insights/_schema.md]] — Insight format and promotion rules
- [[insights/YYYY-MM.md]] — Monthly rolling insight log (rename to current month)
- [[insights/evergreen/]] — Promoted timeless insights

## Analysis (proactive agent output)
- [[analysis/contradictions.md]] — Detected conflicts across wiki (auto-populated)
- [[analysis/daily/]] — Heartbeat briefs + thinking tool outputs

## Actions
- [[actions/pending.md]] — Insight-derived action queue (auto-populated)
- [[actions/done.md]] — Completed actions log

## Your Company / Main Project
- [[acme/acme.md]] — Company hub: vision, current status (rename acme/ to your project)
- [[acme/product/overview.md]] — Core value proposition
- [[acme/product/roadmap.md]] — Features: shipped / in progress / planned
- [[acme/product/decisions.md]] — Product decision log
- [[acme/strategy/gtm.md]] — Go-to-market strategy
- [[acme/strategy/competitive.md]] — Competitor map and differentiation
- [[acme/strategy/pivots.md]] — Pivot history and reasoning
- [[acme/market/customers.md]] — Customer personas and feedback
- [[acme/market/research.md]] — Market size, trends, signals
- [[acme/team/team.md]] — Founders, hires, advisors
- [[acme/team/culture.md]] — Operating principles and norms
- [[acme/finance/metrics.md]] — KPIs, revenue, runway
- [[acme/finance/fundraising.md]] — Raise history, investor pipeline
- [[acme/ops/stack.md]] — Tech stack decisions
- [[acme/ops/processes.md]] — Workflows and rituals
- [[acme/agents/overview.md]] — Agentic architecture overview
- [[acme/agents/workflows.md]] — Active agentic workflows
- [[acme/agents/migration.md]] — Architecture migration notes

## Topics
- [[topics/finance.md]] — Finance research and concepts
- [[topics/tech.md]] — Tech research and concepts
- [[topics/science.md]] — Science research and concepts

## Sessions
- [[sessions/example-wiki-setup.md]] — Initial vault bootstrap and automation verification
- [[sessions/example-company-strategy.md]] — Example strategy session log

## Reading
_(auto-populated on book ingest)_
