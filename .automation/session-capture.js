#!/usr/bin/env node
/**
 * session-capture.js
 * Called by Claude Code Stop hook via stdin.
 * Reads transcript_path from hook payload, writes compressed summary to raw/sessions/ for fswatch ingest.
 *
 * Setup: Add to ~/.claude/settings.json Stop hooks array:
 *   { "command": "node /path/to/your/vault/.automation/session-capture.js" }
 */

const fs = require('fs');
const path = require('path');

// Resolve vault root relative to this script's location
const VAULT = path.resolve(__dirname, '..');
const RAW_SESSIONS = path.join(VAULT, 'raw', 'sessions');

function main() {
  let payload = {};
  try {
    const raw = fs.readFileSync(0, 'utf8');
    // Pass through to stdout so Claude Code Stop chain continues
    process.stdout.write(raw);
    payload = JSON.parse(raw);
  } catch {
    process.exit(0);
  }

  const transcriptPath = payload.transcript_path;
  if (!transcriptPath || !fs.existsSync(transcriptPath)) {
    process.exit(0);
  }

  const cwd = payload.cwd || 'unknown';
  const date = new Date().toISOString().slice(0, 10);
  const timestamp = Date.now();

  // Detect project from cwd — customize these patterns to match your projects
  let project = 'general';
  if (cwd.toLowerCase().includes('acme')) project = 'acme';
  else if (cwd.toLowerCase().includes('claude_vault')) project = 'personal';

  // Read transcript (last 8000 chars to stay within limits)
  let transcript = '';
  try {
    const full = fs.readFileSync(transcriptPath, 'utf8');
    transcript = full.slice(-8000);
  } catch {
    process.exit(0);
  }

  // Write a raw session file for fswatch to pick up
  const sessionFile = path.join(RAW_SESSIONS, `${date}-${timestamp}-${project}.md`);
  const content = `---
type: raw-session
date: ${date}
project: ${project}
cwd: ${cwd}
transcript_path: ${transcriptPath}
---

# Raw Session: ${date} (${project})

## Transcript excerpt (last 8000 chars)

\`\`\`
${transcript}
\`\`\`
`;

  fs.writeFileSync(sessionFile, content);
}

main();
