# Team Context Bank — Proposal

**Status:** Idea / evaluation — not adopted yet. Setup is optional and local until the team decides.

## Problem

When someone (human or AI agent) picks up work on auth, billing, infra, etc., they often:

- Re-read large parts of the codebase
- Re-discover decisions that teammates already made
- Repeat architecture debates from prior sessions
- Lose context when the original author is unavailable

Personal agent notes help one person but do not compose into team knowledge.

## Proposal

A **shared decision journal** that agents and humans read **before** work and append to **after** decision-heavy sessions.

```
backend/cache-invalidation-design/
  INDEX.md                                    ← living topic summary
  2026-06-08-jane-cache-ttl-decision.md
  2026-06-10-sam-invalidation-followup.md
```

Each entry captures: context, decision, why, alternatives, follow-ups, references.  
Filenames include **username** so many contributors can append to the same topic safely.

## How it would work

| Phase | Behavior |
|-------|----------|
| **Session start** | Agent infers topic from task/files/branch, reads `INDEX.md` + recent entries, summarizes prior team stance |
| **Session end** | After a decision, chosen path, discovery, or external source, agent writes `.md` + `.json` and updates `INDEX.md`. Temporary decisions stay in history. Open brainstorms stay out. |
| **Sync** | Changes push to a shared GitHub repo automatically via `gh` (no manual “please push”) |

## What teammates get

- **Discoverability** — topic folders + `INDEX.md` instead of hunting chat history
- **Attribution** — who decided what, and when
- **Agent-ready** — All agents (Cursor, Kiro, Claude, etc.) are configured to read/write automatically
- **Low ceremony** — Interactive setup detects installed agents, git identity, and `gh` auth

## What the team would need to decide

1. **Adopt or not** — this doc is for evaluation only
2. **Where to host** — private GitHub org repo (recommended), or in-project `.cursor/team-context-bank`
3. **Who can push** — direct push vs PR review for memory entries
4. **Scope** — which domains/topics to use (`backend`, `frontend`, `infra`, `tooling`, …)

## Storage recommendation

| Option | Best for |
|--------|----------|
| **Private GitHub repo** | Most teams; version history, easy sync |
| **In-repo folder** | Single project, colocate with code |
| **Google Drive** | Non-technical teams (weaker merge handling) |

No repo exists yet. If adopted, the team creates it at adoption time.

## Setup (only after adoption)

One interactive command on each machine:

```bash
bash setup.sh
```

The wizard:

- Detects installed agents (Cursor, Kiro, Claude, Windsurf, Cline, Roo, etc.)
- Detects git identity and `gh` authentication
- Offers **local-only** mode (evaluate first) or **create/connect GitHub repo**
- Installs agent-specific configuration and assets
- Sets up auto-sync hooks where applicable

## Example entry (abbreviated)

```markdown
# Decision Journal
- date: 2026-06-10
- domain: backend
- topic: cache-invalidation-design
- author: jane

## Context
Product pages served stale prices for up to an hour after updates.

## Decision
Keep a 5-minute TTL and add explicit invalidation on price writes.

## Why
- Bounds staleness without a full cache rewrite
- Invalidation hooks already exist in the write path

## Alternatives considered
- Event-driven cache refresh — rejected; needs a new message broker
```

## Risks and mitigations

| Risk | Mitigation |
|------|------------|
| Stale or wrong entries | `INDEX.md` summary updated when decisions change; history kept |
| Secrets in entries | Rule forbids tokens/PII; review in PRs if desired |
| Noise from trivial sessions | Log decisions, paths, discoveries, and sources. Skip open brainstorms and already-known tiny chatter. Natural-language hold and keep phrases. |
| Merge conflicts on `INDEX.md` | Append-only rows; prefer one entry file per session |

## Pilot suggestion

If interested, one volunteer runs local setup, uses it for 1–2 weeks on a single domain (e.g. `tooling`), then demos reading prior context in a fresh agent session.

## Questions for discussion

1. Is shared decision memory worth maintaining vs ADRs in the main repo?
2. Private org repo or embedded in each product repo?
3. Direct push or PR review for memory commits?
4. Who owns keeping `INDEX.md` summaries current?

---

*This proposal describes an optional workflow. Nothing is shared or deployed until the team explicitly adopts and creates the remote repository.*
