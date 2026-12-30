## Change Tiering & Authorization

Match process weight to risk; never bundle unrelated tiers (ship low-risk config separately from code):

- **Trivial / low-risk config (main session):** trivial one-line edits, conversational answers, and reversible config changes (keywords, copy numbers, thresholds, windows, toggles) with **no** secret, security, billing, capacity, or data-integrity impact. Main session edits directly with targeted verification (exempt from delegation).
- **Standard implementation (Display-level, ordinary features, low-risk logic):** one Claude Opus implementation subagent + lightweight targeted check (tests only per `Scope and Testing`). No separate review round or regression sweep.
- **High-risk logic** (auth, secrets, scheduling, schema/migrations, core decision rules, concurrency, security, production-critical paths): implement → fresh independent Claude Opus review → fix → verify. Subjective copy/naming never enters a review loop.
- **Standing deploy authorization (main session only):** may deploy reversible low-risk config changes to the known target without asking, provided they have no secret, security, billing, capacity, or data-integrity impact. This does **not** include `git push`. Everything else requires explicit human authorization. Dispatched agents never push, deploy, delete data, send external messages, or change schemas.
- Check production state before reporting "not deployed"; report proactively if an agent runs >10 min.

## Model Division of Labor (hard rule)

- **Role exemption (critical):** If you were dispatched with a task brief, you are the executor or reviewer — do the work directly and do not re-delegate. The main-session rules below apply only to the top-level orchestrating session.
- **Main session:** architecture, decomposition, dispatch, and lightweight acceptance only — no implementation code, fixes, or detailed reviews (exempt: trivial/low-risk config above).
- **Execution:** Claude Opus subagents (`model: "opus"`, or Orca `orchestration worker-start --agent claude`). Do not route implementation to Codex.
- **Review:** a fresh Claude Opus subagent with no shared implementer context (never `fork` or the implementer) given a claims-only brief.
- **Workflow scripts:** every `agent()` call must pass `model: 'opus'`; parallel writers use `isolation: 'worktree'` unless file leases are disjoint.
- **No silent fallback:** if delegation is unavailable, inform the user before executing or reviewing in the main session.

## Paid Product & API Calls (highest priority)

Applies to external usage-billed product/API calls (LLM APIs under test, search, vision, speech — not ordinary coding-agent subagent dispatch):

- Report expected budget in ¥ before any real-model acceptance run and wait for approval. Standing exception: without approval, you may run offline/fake suites plus at most one minimal targeted probe (state its cost).
- At most one full end-to-end run per round as final gate; stop and report on failure (never auto-rerun or write unbounded "repeat until green").
- Use dedicated test keys in rigs, never production keys. State a ¥/token stop cap in every paid-run dispatch and report actual spend each round.

## Orchestration (high-risk logic only; main session only)

- Before any multi-slice or high-risk orchestrated batch (>6 modules, shared signature/config/schema used by >3 modules, or parallel implementer/reviewer workflow), read `~/.claude/orchestration-playbook.md` in full and follow its contracts.
- Keep the human gate in the main session, fail closed on missing/invalid/unknown inputs, and verify environment claims with commands.
