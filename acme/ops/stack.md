---
type: entity
updated: YYYY-MM-DD
sources: 0
---

# Tech Stack

## Current Stack
- **Frontend**: Next.js + Tailwind
- **Backend**: Node.js + Postgres
- **Infra**: Vercel (frontend), Railway (backend + DB)
- **Auth**: Clerk
- **Payments**: Stripe

## Decision Notes
- Chose Railway over AWS for simplicity at this stage; migrate post-seed if needed
- Clerk saves ~2 weeks of auth work

## Links
- [[acme/ops/processes.md]], [[acme/acme.md]]
