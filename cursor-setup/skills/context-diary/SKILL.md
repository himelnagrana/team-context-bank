---
name: context-diary
description: Creates structured decision journal entries in markdown and json after implementation or decision sessions. Use when a session concludes with meaningful decisions, trade-offs, architecture choices, or follow-up actions that should be remembered. Prefer team-context-bank when shared storage is configured.
---

# Context Diary

Write durable session memory after decision-heavy sessions. **If `~/.cursor/team-context-bank-config.json` exists, use the [team-context-bank](../team-context-bank/SKILL.md) skill instead** — it is the canonical path for shared, topic-organized entries.

## When to use

Use this skill (personal fallback only) when:
- team context bank is not configured
- the user explicitly wants a local-only entry
- offline work should be mirrored locally before team sync

For team-visible decisions, always use `team-context-bank`.

## When not to use

Skip for trivial chats or simple one-line fixes with no enduring value.

## Personal storage

`~/.cursor/context-diary` — flat directory, no username in filename.

## Required outputs

Create two files for the same journal record:

- `YYYY-MM-DD-<domain>-<topic>.md`
- `YYYY-MM-DD-<domain>-<topic>.json`

Use lowercase kebab-case for `<domain>` and `<topic>`.

## Naming guidance

- `domain`: one concise technical area (`frontend`, `backend`, `testing`, `infra`, `tooling`)
- `topic`: specific subject (`cache-invalidation-design`, `retry-policy-design`)

## Markdown template

```markdown
# Decision Journal

- date: YYYY-MM-DD
- domain: <domain>
- topic: <topic>
- participants: user, cursor

## Context
<What problem or opportunity triggered this session?>

## Decision
<What was decided?>

## Why
- <reason 1>
- <reason 2>

## Alternatives considered
- <alternative A and why rejected>
- <alternative B and why rejected>

## Follow-ups
- [ ] <task 1>
- [ ] <task 2>

## References
- <repo/path/or/url>
```

## JSON schema

```json
{
  "date": "YYYY-MM-DD",
  "domain": "<domain>",
  "topic": "<topic>",
  "participants": ["user", "cursor"],
  "context": "<session context>",
  "decision": "<final decision>",
  "why": ["<reason 1>", "<reason 2>"],
  "alternativesConsidered": [
    { "option": "<option A>", "reasonRejected": "<why not chosen>" }
  ],
  "followUps": ["<task 1>", "<task 2>"],
  "references": ["<path or url>"]
}
```

## Quality checks

Before finishing:
- Ensure `.md` and `.json` contain the same core decision facts.
- Avoid vague text; make entries useful for future retrieval.
- Keep personally sensitive details out unless explicitly needed.
- Include concrete follow-up actions when any are known.

## Migrating to team context bank

To promote a personal entry to the team bank:

1. Copy content into `<storagePath>/<domain>/<topic>/`
2. Rename with `YYYY-MM-DD-<username>-<slug>` format
3. Add row to topic `INDEX.md`
4. Commit and push if git-backed

See [team-context-bank/storage-setup.md](../team-context-bank/storage-setup.md) for bootstrap steps.
