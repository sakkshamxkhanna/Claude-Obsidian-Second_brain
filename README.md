# Claude Vault — Personal Second Brain

A fully automated, self-maintaining knowledge base built in Obsidian and maintained entirely by LLMs. Every Claude session, journal entry, article, and book gets automatically ingested, synthesized, and woven into a persistent wiki — so no knowledge is ever lost between sessions.

---

## What This Solves

Every Claude session starts cold. Context has to be re-explained, decisions re-stated, project status re-described. Each session costs **1,150–1,900 tokens just to get oriented**. Nothing compounds.

This vault changes that. Claude loads your profile, current priorities, and recent session history in **~620 tokens** at the start of every session — in any project, not just this one.

---

## How It Works

Three layers work together:

```
You write or end a session
        ↓
Layer 1: Claude Code Stop Hook
  → Fires automatically at the end of every session
  → Reads the session transcript
  → Writes a compressed summary to raw/sessions/

Layer 2: fswatch Watcher (pm2, always running)
  → Watches raw/notes/, raw/articles/, raw/books/, raw/sessions/
  → Detects any new file
  → Calls Claude headless to ingest it into the wiki

Layer 3: Wiki Entity Pages
  → Claude updates me.md, acme.md, decisions.md, etc.
  → Appends to log.md
  → Updates index.md
  → Moves raw file to raw/processed/
```

The result: **you do nothing**. The wiki maintains itself.

---

## Folder Structure

```
claude_vault/
├── CLAUDE.md          ← Auto-loaded by Claude when working inside this vault
├── index.md           ← Full catalog of every wiki page (LLM navigates here)
├── log.md             ← Append-only log of every ingest/session/operation
├── README.md          ← This file
│
├── me/                ← Personal second brain (highest priority hub)
│   ├── me.md          ← Who you are: identity, beliefs, principles, key facts
│   ├── goals.md       ← Active goals — auto-populated from journals and sessions
│   ├── decisions.md   ← Major decisions log with reasoning
│   └── health.md      ← Health, habits, routines
│
├── acme/              ← Your company or main project (rename to match yours)
│   ├── acme.md        ← Master hub: vision, current status
│   ├── product/       ← overview, roadmap, decisions
│   ├── strategy/      ← gtm, competitive, pivots
│   ├── market/        ← customers, research
│   ├── team/          ← team, culture
│   ├── finance/       ← metrics, fundraising
│   ├── ops/           ← stack, processes
│   └── agents/        ← agent architecture, workflows, migration
│
├── projects/          ← Other projects (side projects, client work)
├── topics/            ← Research areas: finance, tech, science
├── reading/           ← Book wikis (one file per book)
├── sessions/          ← General cross-domain session logs
│
└── raw/               ← Incoming sources (never edit these manually)
    ├── notes/         ← Drop journal entries here
    ├── articles/      ← Drop web clips here (Obsidian Web Clipper)
    ├── books/         ← Drop chapter notes here
    ├── sessions/      ← Auto-written by Stop hook (do not touch)
    └── processed/     ← Files move here after ingest (audit trail)
```

---

## Setup

### 1. Prerequisites

- [Claude Code](https://claude.ai/code) installed and authenticated
- [Obsidian](https://obsidian.md) installed (open this folder as a vault)
- [Node.js](https://nodejs.org) (for session-capture.js)
- [pm2](https://pm2.keymetrics.io) (`npm install -g pm2`)
- [fswatch](https://github.com/emcrisostomo/fswatch) (`brew install fswatch` on macOS)

### 2. Clone the vault

```bash
git clone https://github.com/YOUR_USERNAME/claude_vault ~/vault
cd ~/vault
```

### 3. Personalise the example content

Replace the example content:
- Edit `me/me.md` — replace Alex Johnson with yourself
- Rename `acme/` to your company or project name, update all references in `index.md` and `CLAUDE.md`
- Update `me/goals.md`, `me/decisions.md`, `me/health.md` with your own content

### 4. Add the global CLAUDE.md

Create `~/.claude/CLAUDE.md` to load the wiki into every Claude session:

```markdown
# Global Context

## Personal wiki
Full knowledge base lives at: ~/vault/

→ Read ~/vault/me/me.md for who I am, goals, beliefs.
→ Read ~/vault/acme/acme.md for startup/project status.
→ Read ~/vault/me/goals.md for current priorities.
→ Read ~/vault/log.md (last 5 entries) for recent sessions.
→ Read ~/vault/index.md to navigate all wiki pages.
```

### 5. Add the Stop hook

Add to `~/.claude/settings.json` in the `hooks.Stop` array:

```json
{
  "command": "node ~/vault/.automation/session-capture.js"
}
```

### 6. Start the watcher

```bash
cd ~/vault
pm2 start .automation/watch-raw.sh --name wiki-watcher
pm2 save
pm2 startup   # follow the printed instructions to auto-start on boot
```

### 7. Verify

Drop a test file into `raw/notes/test.md` with any text. Within 5 seconds the watcher should detect it and Claude should ingest it into the wiki.

```bash
pm2 logs wiki-watcher   # watch live output
```

---

## Automation Components

### 1. Global CLAUDE.md (`~/.claude/CLAUDE.md`)
Loads into **every Claude session**, in any project. Points Claude to `me.md`, `acme.md`, `goals.md`, and `log.md`. Claude reads these at session start before doing anything else.

### 2. Vault CLAUDE.md (`claude_vault/CLAUDE.md`)
Loads additionally when Claude is run from inside this vault. Contains the 7 rules Claude follows when maintaining the wiki.

### 3. Stop Hook (`~/.claude/settings.json`)
Fires at the end of every Claude session:
- Reads the session transcript from `transcript_path`
- Detects the project from `cwd`
- Writes a compressed raw session file to `raw/sessions/`
- Script: `.automation/session-capture.js`

### 4. fswatch Watcher (`pm2: wiki-watcher`)
Always running as a pm2 background process. Auto-starts on boot.
- Watches: `raw/notes/`, `raw/articles/`, `raw/books/`, `raw/sessions/`
- On new `.md` file: calls `ingest.sh` with the file path
- Script: `.automation/watch-raw.sh`

### 5. Ingest Script (`.automation/ingest.sh`)
Called per file. Runs Claude headless to:
1. Read the source file
2. Write a processing summary to `raw/processed/`
3. Update all relevant entity pages
4. Append to `log.md`
5. Update `index.md` if new pages were created
6. Move the original file to `raw/processed/`

---

## Token Budget

| What loads | Tokens |
|---|---|
| `~/.claude/CLAUDE.md` (global) | ~120 |
| `me/me.md` | ~300 |
| `log.md` (last 5 entries) | ~200 |
| **Total per session** | **~620** |
| Before this wiki | ~1,150–1,900 |
| **Saved per session** | **~530–1,280** |

At 5 sessions/day: saves ~2,650–6,400 tokens/day. The wiki stays the same size as it grows because Claude synthesizes, not accumulates.

---

## Day-to-day Usage

| You do | System does |
|---|---|
| End any Claude session | Stop hook captures transcript → ingested into wiki |
| Write a note, save to `raw/notes/` | Auto-ingested into `me.md` / `goals.md` / `health.md` |
| Clip an article, save to `raw/articles/` | Auto-ingested into relevant `topics/` page |
| Drop book highlights into `raw/books/` | Auto-ingested into `reading/[book].md` |
| Start a new Claude session anywhere | Wiki context loads automatically in ~620 tokens |

---

## Manual Operations

```bash
# Manual ingest
bash ~/vault/.automation/ingest.sh /path/to/file.md

# Watcher status
pm2 list
pm2 logs wiki-watcher
pm2 restart wiki-watcher

# Reload Obsidian after external changes
Cmd+R (macOS)
```

---

## Page Format Reference

Every wiki page uses this structure:

```markdown
---
type: entity | session | source
updated: YYYY-MM-DD
sources: N
---

# Title

## Summary
1-2 sentence synthesis.

## Key Facts / What we did
Bullet points.

## Open Questions / Next
What's unresolved or what to pick up.

## Links
[[related-page]], [[another-page]]
```

---

## Maintenance Notes

- `raw/` is excluded from git (personal data). Everything else is version-controlled.
- `.obsidian/workspace.json` is excluded from git (changes every Obsidian session).
- `me.md` has a 500-token soft cap — Claude compresses rather than appends on each update.
- pm2 manages the watcher process: `pm2 startup` configures it to auto-start on boot.
