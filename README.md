# Claude Vault — Personal Second Brain

A fully automated, self-maintaining knowledge base built in Obsidian and powered entirely by LLMs. Every Claude session, journal entry, article, and book is automatically ingested, synthesized, and woven into a persistent wiki. Nothing gets lost between sessions.

> **v2** adds a thinking layer, structured memory hierarchy, proactive daily agent, and insight-to-action pipeline on top of the original automation.

---

## What This Solves

Every Claude session starts cold. Context has to be re-explained, decisions re-stated, project status re-described. Each session costs **1,150–1,900 tokens just to get oriented**. Nothing compounds.

This vault changes that. Claude loads your profile, current priorities, and recent session history in **~620 tokens** at the start of every session — in any project, not just this one.

---

## How It Works

Five layers work together:

```
You write or end a session
        ↓
Layer 1: Claude Code Stop Hook
  → Fires automatically at the end of every session
  → Reads the session transcript
  → Writes a compressed summary to raw/sessions/

Layer 2: fswatch Watcher (PM2, always running)
  → Watches raw/notes/, raw/articles/, raw/books/, raw/sessions/
  → Detects any new .md file
  → Calls ingest.sh

Layer 3: Ingest Pipeline (2-pass)
  → Pass 1 — Capture: updates wiki pages, log.md, index.md
  → Pass 2 — Synthesis: extracts insights → insights/YYYY-MM.md
                         detects contradictions → analysis/contradictions.md

Layer 4: Heartbeat Agent (PM2 cron, 7am daily)
  → Scores all wiki pages for staleness and importance
  → Surfaces forgotten or drifting pages
  → Checks goal alignment, queues actions

Layer 5: Thinking Tools (on-demand)
  → /challenge  → critiques an idea against past context
  → /synthesize → merges related pages into a higher-level insight
  → /pattern    → detects recurring themes across last N log entries
```

**You do nothing.** The wiki captures, synthesizes, and proactively surfaces — on its own.

---

## What's New in v2

### Thinking Layer

Three on-demand reasoning tools:

| Tool | What it does | Output |
|---|---|---|
| `./scripts/challenge.sh "idea"` | Critiques an idea using past decisions and insights | `analysis/daily/` |
| `./scripts/synthesize.sh "topic"` | Merges related wiki pages into a higher-level insight | `insights/YYYY-MM.md` + `analysis/daily/` |
| `./scripts/pattern.sh [N]` | Detects recurring themes and goal drift across last N entries | `analysis/daily/` |

Also work **inside Claude sessions**: say `/challenge my idea` and Claude executes inline.

### Memory Hierarchy

Knowledge is organized in four explicit layers:

```
Identity (me/)               ← Who you are, beliefs, goals — stable
    ↓
Decisions (me/decisions.md)  ← Choices made + reasoning — audit trail
    ↓
Insights (insights/)         ← Synthesized lessons — extracted automatically
    ↓
Raw Capture (raw/)           ← Unprocessed inputs — immutable source of truth
```

`insights/YYYY-MM.md` is auto-populated by the ingest pipeline when a session contains a non-obvious, experience-specific realization. Insights referenced ≥3 times or that directly shaped a decision get promoted to `insights/evergreen/`.

### Proactive Heartbeat Agent

A daily agent (`wiki-heartbeat` in PM2) runs at 7am:
- **Scores every wiki page** using a bounded hybrid scorer
- **Surfaces forgotten pages** above the staleness threshold
- **Checks goal alignment** — detects when sessions drift from stated goals
- **Queues actions** in `actions/pending.md`

**Scoring formula:**
```
score = min((days_stale × 5) + (link_count / 2) + (is_goal × 15) + (is_decision × 10), 100)
surface_threshold = 50   →   ~10 stale days hits threshold
```

### Contradiction Detection

After every ingest, the pipeline compares new content against existing wiki claims. Conflicts are logged in `analysis/contradictions.md` with source quotes and an `open` status for review.

### Actions Layer

`actions/pending.md` is an insight-to-action queue. The heartbeat and thinking tools append concrete next steps. Completed actions move to `actions/done.md`.

---

## Folder Structure

```
claude_vault/
├── CLAUDE.md          ← Auto-loaded by Claude when working inside this vault
├── index.md           ← Full catalog of every wiki page
├── log.md             ← Append-only operation log
├── README.md          ← This file
│
├── me/                ← Identity layer
│   ├── me.md          ← Who you are: identity, beliefs, principles
│   ├── goals.md       ← Active goals — auto-populated
│   ├── decisions.md   ← Major decisions log with reasoning
│   └── health.md      ← Health, habits, routines
│
├── insights/          ← Synthesis layer (v2)
│   ├── _schema.md     ← Insight format and promotion rules
│   ├── YYYY-MM.md     ← Monthly rolling log (auto-populated; rename to current month)
│   └── evergreen/     ← Promoted timeless insights
│
├── analysis/          ← Proactive agent output (v2)
│   ├── contradictions.md  ← Detected conflicts (auto-populated)
│   └── daily/             ← Heartbeat briefs + thinking tool outputs
│
├── actions/           ← Execution layer (v2)
│   ├── pending.md     ← Action queue (auto-populated)
│   └── done.md        ← Completed actions log
│
├── scripts/           ← Thinking tools (v2)
│   ├── challenge.sh
│   ├── synthesize.sh
│   ├── pattern.sh
│   └── heartbeat.sh   ← Also runs as PM2 cron at 7am daily
│
├── acme/              ← Your company or main project (rename to match yours)
│   ├── acme.md        ← Master hub: vision, current status
│   ├── product/       ← overview, roadmap, decisions
│   ├── strategy/      ← gtm, competitive, pivots
│   ├── market/        ← customers, research
│   ├── team/          ← team, culture
│   ├── finance/       ← metrics, fundraising
│   ├── ops/           ← stack, processes
│   └── agents/        ← agent architecture, workflows
│
├── projects/          ← Other projects
├── topics/            ← Research areas: finance, tech, science
├── reading/           ← Book wikis (one file per book)
├── sessions/          ← Cross-domain session logs
│
└── raw/               ← Incoming sources — never edit manually
    ├── notes/         ← Drop journal entries here
    ├── articles/      ← Drop web clips here (Obsidian Web Clipper)
    ├── books/         ← Drop chapter notes here
    ├── sessions/      ← Auto-written by Stop hook (do not touch)
    └── processed/     ← Files move here after ingest (audit trail)
```

---

## Setup

### Prerequisites

- [Claude Code](https://claude.ai/code) installed and authenticated
- [Obsidian](https://obsidian.md) (open this folder as a vault)
- [Node.js](https://nodejs.org)
- [PM2](https://pm2.keymetrics.io): `npm install -g pm2`
- [fswatch](https://github.com/emcrisostomo/fswatch): `brew install fswatch` (macOS)

### 1. Clone the vault

```bash
git clone https://github.com/YOUR_USERNAME/Claude-Obsidian-Second_brain ~/vault
cd ~/vault
```

### 2. Personalise the example content

- Edit `me/me.md` — replace Alex Johnson with yourself
- Rename `acme/` to your company or project name
- Update all `[[acme/...]]` references in `index.md` and `CLAUDE.md`
- Rename `insights/YYYY-MM.md` to the current month (e.g. `2026-04.md`)
- Update `me/goals.md`, `me/decisions.md`, `me/health.md` with your own content

### 3. Add the global CLAUDE.md

Create `~/.claude/CLAUDE.md` so the wiki loads in every Claude session:

```markdown
# Global Context

## Personal wiki
Full knowledge base lives at: ~/vault/

→ Read ~/vault/me/me.md for who I am, goals, beliefs.
→ Read ~/vault/acme/acme.md for project status.
→ Read ~/vault/me/goals.md for current priorities.
→ Read ~/vault/log.md (last 5 entries) for recent sessions.
→ Read ~/vault/index.md to navigate all wiki pages.
```

### 4. Add the Stop hook

Add to `~/.claude/settings.json` in the `hooks.Stop` array:

```json
{
  "command": "node ~/vault/.automation/session-capture.js"
}
```

### 5. Start the watcher and heartbeat

```bash
cd ~/vault

# Always-on file watcher
pm2 start .automation/watch-raw.sh --name wiki-watcher

# Daily heartbeat (7am cron)
pm2 start scripts/heartbeat.sh --name wiki-heartbeat --cron "0 7 * * *" --no-autorestart

pm2 save
pm2 startup   # follow instructions to auto-start on boot
```

### 6. Verify

```bash
# Drop a test file — should be ingested within 5 seconds
echo "test note" > raw/notes/test.md
pm2 logs wiki-watcher   # watch live output
```

---

## Automation Components

### Stop Hook (`.automation/session-capture.js`)
Fires at the end of every Claude session. Reads the transcript, writes a compressed raw session file to `raw/sessions/`.

### Watcher (`.automation/watch-raw.sh`, PM2: `wiki-watcher`)
Watches `raw/` subdirectories. On new `.md` file, calls `ingest.sh`.

### Ingest Pipeline (`.automation/ingest.sh`)
Two-pass pipeline:

**Pass 1 — Capture:**
1. Read the source file
2. Write processing summary to `raw/processed/`
3. Update relevant wiki pages
4. Append to `log.md`
5. Update `index.md` if new pages created
6. Move file to `raw/processed/`

**Pass 2 — Synthesis:**
7. Extract non-obvious insights → `insights/YYYY-MM.md`
8. Detect contradictions → `analysis/contradictions.md`

### Heartbeat Agent (`scripts/heartbeat.sh`, PM2: `wiki-heartbeat`, cron `0 7 * * *`)
Daily proactive brief. Scores all wiki pages, surfaces stale/drifting ones, checks goal alignment, queues actions.

---

## Token Budget

| What loads | Tokens |
|---|---|
| `~/.claude/CLAUDE.md` | ~120 |
| `me/me.md` | ~300 |
| `log.md` (last 5 entries) | ~200 |
| **Total per session** | **~620** |
| Before this wiki | ~1,150–1,900 |
| **Saved per session** | **~530–1,280** |

---

## Day-to-day Usage

| You do | System does |
|---|---|
| End any Claude session | Stop hook captures transcript → ingested → insights extracted |
| Drop a note into `raw/notes/` | Auto-ingested into `me.md` / `goals.md` / `health.md` |
| Clip an article into `raw/articles/` | Auto-ingested into `topics/` |
| Drop book highlights into `raw/books/` | Auto-ingested into `reading/[book].md` |
| Start a new Claude session anywhere | Wiki context loads in ~620 tokens |
| Wake up at 7am | Heartbeat brief ready in `analysis/daily/` |

### Thinking tools

```bash
# Critique an idea using your past decisions and insights
./scripts/challenge.sh "LLMs should replace search entirely"

# Synthesize everything you know about a topic
./scripts/synthesize.sh "agentic workflows"

# Find recurring themes in your last 30 log entries
./scripts/pattern.sh 30

# Run heartbeat manually
./scripts/heartbeat.sh
```

Or ask Claude in-session: `/challenge my idea`, `/synthesize topic`, `/pattern 30`.

### Watcher / agent status

```bash
pm2 list                      # both wiki-watcher and wiki-heartbeat should be online
pm2 logs wiki-watcher         # live watcher output
pm2 logs wiki-heartbeat       # heartbeat run log
pm2 restart wiki-watcher      # restart if needed
```

---

## Page Format Reference

Wiki pages:

```markdown
---
type: entity | session | source | insights | analysis | actions
updated: YYYY-MM-DD
sources: N
---

# Title

## Summary
1-2 sentence synthesis.

## Key Facts
Bullet points.

## Open Questions
What's unresolved.

## Links
[[related-page]], [[another-page]]
```

Insight entries:

```markdown
### [YYYY-MM-DD] <title>
**Source:** <session, pattern run, or manual>
**Confidence:** low | medium | high
**Linked to:** [[page]]

<2-4 sentence insight body>

**Actions spawned:** <none | link to actions/pending.md entry>
```

---

## Maintenance Notes

- `raw/` should be in `.gitignore` (contains personal session transcripts).
- `.obsidian/workspace.json` should be in `.gitignore` (changes every Obsidian session).
- PM2 manages `wiki-watcher` (always-on) and `wiki-heartbeat` (cron). Run `pm2 startup` if either disappears after reboot.
- `me.md` has a 500-token soft cap — Claude compresses rather than appends.
- Insights are promoted to `insights/evergreen/` when referenced ≥3 times or when they directly shaped a decision.

---

## Contributing

Pull requests welcome. Focus areas:
- Additional thinking tools (`scripts/`)
- Improved heartbeat scoring logic (`scripts/heartbeat.sh` → `score_page()`)
- Support for Linux (fswatch alternatives: `inotifywait`)
- Windows support
- Alternative ingest sources (Notion, Bear, Logseq)
