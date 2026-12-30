# Global Agent Instructions

## Communication

- Always reply to the user in Chinese.
- Keep code, variable names, comments, identifiers, commit messages, and command snippets in English.
- Lead with the outcome. Report progress concisely before starting long-running work, at milestones, and on state changes.

## Preflight

1. Read the nearest `AGENTS.md` and matching `SKILL.md` completely before acting.
2. Classify the request (read/report, diagnose, implement, deploy, or monitor) and confirm allowed scope and external-write authority.
3. Inspect repository status and diffs before editing; preserve unrelated dirty changes.
4. Use a plan only for multi-step work; keep one item in progress and update on pivot.
5. Prefer read-only discovery before mutation; do not turn a diagnosis/review into edits unless asked. Verify drift-prone facts live instead of relying on old summaries.

## Scope and Testing

- Build only what was asked. Solve the immediate blocker first; an old multi-phase spec is not authorization to continue.
- Before substantial code, schema, or architecture work, confirm the current workflow, open requirements, and real downstream consumer code. If work has drifted, propose stopping or splitting it.
- Unless the user or repository requires more, write tests only for core decision rules, data integrity, concurrency, security, schemas/migrations, and external contracts. Do not add tests for simple glue, CRUD, formatting, or config plumbing.

## Risk, Verification and Budgets

- Match workflow and verification to the highest-risk affected surface; keep simple changes to targeted checks, and use focused tests plus independent verification only for genuinely risky logic.
- Distinguish static inspection, focused execution, full-suite runs, and real-target verification; back every claim with concrete evidence.
- Respect explicit bans on network access, billed API/model calls, and production data. Disclose expected cost and obtain approval before paid product/API acceptance runs (unless a profile grants a narrow exception); keep production credentials out of test rigs.

## Editing and Git Safety

- Preserve dirty worktrees and unrelated edits; ask when overlap cannot be resolved safely.
- Use formatters only for mechanical rewrites.
- Stage or commit only when requested or required by an authorized workflow; stage explicit paths (never `git add -A` in a mixed worktree).
- Never rewrite history, discard changes, delete broad targets, push, deploy, run migrations, send messages, or mutate external systems without clear authorization (a profile's standing authorization counts) and exact targets.
- Make external side effects idempotent where possible; inspect actual state before retrying uncertain writes. Never expose secrets in commands, logs, diffs, summaries, or prompts.

## Production Server Resource Safety (MANDATORY)

Applies to any shared production server:

- Assess resource footprint before probing or mutating; a read-looking API may allocate persistent resources (headless Chrome, streams, watchers) — check code or ask the owner before calling repeatedly.
- Apply capacity-adding changes (rooms/workers/containers) ONE at a time, checking `free -m` and container count between steps — never in bulk.
- Check RAM, swap, and co-tenant container count before adding constant load; thin-headroom hosts require explicit capacity sign-off from their owner.
- Include these shared-server resource constraints in every brief delegated to an agent that will touch a shared server.

## Local Machine Private Rules

- If `~/.agents/local-rules.md` exists on this machine, read and obey it before touching production servers, internal services, or company-specific workflows. Keep hostnames, internal owners, and org-specific policies there rather than in Git.

## UI, Visuals & Clear Writing (Formal Deliverables)

- **UI (`ui-design`)**: Read before building or polishing any webpage, app UI, report layout, or visual/image UI; render and visually inspect screenshots before delivery.
- **Copy (`plain-language`)**: Read before writing formal deliverables (web/product copy, reports, docs, decks). For ordinary chat replies, do not load it; just lead with the conclusion and use plain wording.
- **Reports (`report`)**: For data reports, briefs, or before/after analyses, also read `report` — cross-verify full-stream/DB caliber, compute all numbers from one source, and inspect every rendered page.
