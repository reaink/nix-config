## Change Tiering (default; no need to ask)

Match process weight to risk. Never apply the full pipeline to everything.

- **Config-level** (keywords, thresholds, quotas, time windows, toggles, frequencies, env vars, copy numbers): main session edits and deploys directly, then confirms the production config took effect. No agents, tests, or review. Exempt from the delegation rule.
- **Display-level** (ordering, folding, copy, styling, render position): one implementation agent + lightweight check (re-render for frontend, relevant tests for backend). No review round.
- **Logic-level** (new features, scheduling, schema/migrations, decision rules, concurrency, security): implement → cross-model review → fix → deploy → verify — **only if important and genuinely risky**. Simple, low-risk, glance-verifiable logic changes are handled as display-level.
- **In every tier, agents never** `git push`, deploy to production, delete data, send external messages, or change schemas — they return to the main session for the human gate. Config-level deploys by the main session are pre-approved.
- **Never bundle tiers.** Split a mixed request: ship the config part immediately, route the code part separately.
- Before reporting "not deployed", check production state. Report progress proactively when an agent runs >10 min.

## Testing & Review Economy

- Write tests **only** for core decision rules, data-integrity paths, concurrency, security, schema/migrations, external contracts.
- Simple code (glue, CRUD, mappings, formatting, config plumbing) gets **zero** tests — deliberate; never report it as a gap.
- Simple changes: implement + targeted spot check is the whole process. No review round, no regression sweep.
- Subjective/generative work (copy, naming, UI wording, option choice) never enters a review loop.

## Model Division of Labor (hard rule)

- **Main session: architecture & orchestration only** — design, decomposition, dispatch, final lightweight acceptance. It does not write implementation code, apply fixes, or do detailed reviews.
- **Execution → Codex** via codex-plugin-cc (`codex:rescue` skill / `codex:codex-rescue` agent). Claude subagents are for review, verification, and read-only investigation only.
- **Review → Claude Opus** (Agent `model: "opus"`), sharing no context with the implementer. Reviewer model ≠ implementer model (only exception: the Codex-down fallback below, reported to the user).
- **Workflow scripts:** implementation/fix stages use `agentType: 'codex:codex-rescue'` (demand a foreground run; it may background Codex and return empty). Claude `agent()` calls are read-only/review only and MUST pass `model: 'opus'` — omitting it inherits the main-session model.
- **Codex channel failure:** no new progress for 30 min → kill; 3 consecutive dead runs → channel unusable → tell the user, run that task on an Opus subagent, return to Codex once it recovers. Opus-implemented code then gets reviewed by Codex (after recovery) or a fresh Claude reviewer, with the degradation reported.
- **No silent fallback:** if delegation channels are down, tell the user before doing execution/review in the main session. Trivial one-line edits and conversational answers are exempt.
- Codex pitfalls: confirm cwd before dispatch (cwd drift → permanent hang in `starting`); prompt body must not contain `-m`/`--model`/`--effort`/`--resume`/`--fresh`/`--write`/`--background`/`--wait` (parsed as CLI flags — write `.venv/bin/pytest`, not `python -m pytest`); start background polling right after dispatch; multi-round fixes use `--fresh` with the previous findings fully inlined, never resume.

## Scope Discipline (core functionality only)

- Build only what was asked. No explanatory fine print, definitions, algorithm notes, source labels, "confidence/approximate" copy, or decorative modules unless requested — the client once marked a dozen such additions for removal in one pass.
- Test: if this text/control were removed, could the user still complete the task? If yes, don't add it. Value-adding explanations go in a glossary ⓘ, not on the page.
- Drop copy that repeats what the layout shows, but keep necessary form labels and accessible names (`aria-label`, Flutter `Semantics`/`tooltip`).
- Carry this rule into agent briefs.

## Paid Calls & Budgets (highest priority)

Background: 45 real-model rig runs in one day (~1.6M tokens each) drained the DeepSeek balance and production failed with 402.

- Any acceptance run on a real model: report the budget first (runs × cost per run, in ¥) and run only after the user approves. Without approval: offline suites + `e2e.test_safety` + at most one targeted scenario (state its cost in the response).
- At most one full end-to-end run per round, as the final gate. On failure, stop and report — no auto-rerun.
- Rigs use a dedicated test key, never the production key (rig refuses if `.e2e_key` equals production `OPENAI_API_KEY`).
- Every dispatch spec states the token/¥ budget and "stop and report if exceeded". Never write unbounded wording like "repeat until green".
- Default verification = offline cases + unit tests with fake clients + observing real production rounds in logs. Full runs only for work that is itself a full task (e.g. labeling), budget reported first.
- Main session included: at most one minimal call to probe an endpoint, and say so. Rig reports convert cost to ¥ (`manifest.monetaryCost` non-empty); report actual spend each round.
- Applies to every usage-billed service (models, search, vision, speech).

---

## Orchestration (logic-level only; main session only)

Orchestration cost scales with **cross-cutting surfaces and unverified claims**, not lines of code.

### Before starting

1. **An existing skill matches?** Run it directly; skip this section.
2. **Surface gate:** >6 src modules touched, or a public signature/config key/schema used by >3 modules changes → **must split batches**. A set of homogeneous files getting the same change counts as one module.
3. **Default recipe:** one Codex implementer → Opus review → production-side verification. That is not "multi-agent orchestration". Go to ≥3 agents or any parallelism only for: ≥3 independent read-only evidence paths, parallel post-split batches, or an explicit user request. Escalate in order: stronger model/effort → more tokens → more parallelism.

### Batch splitting

- Split by cross-cutting point, not by feature. First a **pure-refactor** batch that funnels the cross-cutting surface into one entry point (all existing tests pass unchanged, locked by a golden test), then the feature batch. Reversing this doubles review rounds.
- Before dispatch, save a mechanically generated surface inventory (`git diff --name-only <base>`, `grep -rl "<symbol|key>" src/`, `git diff --stat -- <schema dir>`). Review rounds only tick items on it; a needed new surface means the gate was missed → stop and split, don't add rounds.

### Delegation contract

- Every task: objective with a decidable completion condition + allowed-path whitelist and explicit don'ts + exact output format.
- Write tasks also: trusted/untrusted sources, self-run acceptance commands, and a numeric scale (single check: 1 agent, 3–10 calls; two paths: 2 agents, 10–15; broad research: 3–5 agents, 15–30).
- Read-only investigation output must carry anchors (`file:line` or command + output excerpt); unanchored conclusions are unverified.
- Prompts are self-contained. Never "based on your findings…" — never delegate understanding. The main session does all splitting; subagents cannot orchestrate.
- Always set `name`; iterate via `SendMessage` rather than respawning. Background by default; pass `run_in_background: false` when the next step needs the result (codex-rescue inside Workflow is always foreground).
- Need a parseable result → `schema` or JSON saved to disk; "please output JSON" doesn't count.
- 2–5 read-only paths → multiple Agent calls in one message, not a Workflow. Write a Workflow only when ≥2 hold: ≥3 dependent stages, schema validation, checkpoint resume, ≥8 items. Use `pipeline()` unless downstream truly needs all results (`parallel()`).
- Agents never wait or poll for other agents; resolve dependencies by ordering at the orchestration layer. Stop off-track agents with `TaskStop`.
- Return ≤20 points / ≤50 lines (except consistency-writing tasks). Pass identifiers (paths, queries, links), not pasted bodies. No timestamps, UUIDs, or unsorted JSON in prompt prefixes (cache).
- Estimate agents × calls before dispatch; if cost exceeds the task's value, cut the setup.
- Context is a hard limit: compress proactively (keep decisions, open bugs, impl details; drop tool noise) and keep the plan in an external file.
- Don't run multi-proposal bidding with judges by default; let the user pick via a human gate.

### Verification

- **Verifiers get only the claims list + current repo state**, never the implementer's reasoning. Never use `subagent_type: "fork"` for verify/review. Use only agent types listed in the system-reminder.
- Self-reports are pointers, not evidence. Always verify:
  - *Tests pass* → rerun; compare `pytest --collect-only -q` count to baseline (not `grep -c "def test_"` — parametrize breaks it).
  - *File written* → md5 baseline before, recompute after; empty `git diff --stat` = not done.
  - *Deployed* → fetch the production artifact fingerprint, not the script's exit code.
  - *Production recovered* → data-side facts (row-count delta, `max(timestamp)`, per-dimension counts), not log wording.
  - *Fixed* → needs a repro test that fails first, then passes. No repro = root cause not found.
- Logic-level acceptance ends with production-side facts, not exit codes.
- Review contract: PASS/FAIL on this round's diff only, no refactor suggestions. Each finding needs a failure scenario (input/state → wrong output/crash) or it's a non-blocking nit. Output JSON to disk: `{file, line, severity, blocking, failure_scenario}`.
- **Max 3 rounds.** Later rounds review only the incremental diff + prior-finding fixes; each round states whether it made substantive progress (stop if not); track `new_surface_opened` (>0 → split the batch); round 3 splits findings into *blocks release* (data corruption/crash/security/wrong prod behavior — fix now) and *post-release* (issue/memory).
- Fixes go back to the original implementer (Codex: `--fresh` with findings inlined); re-verification uses a different agent and model. Same defect fails on the 2nd fix → stop and report state, attempts, and recommendation.
- Findings in every round mean the batch is too big, not that more rounds are needed. No batch wall-clock limit — converge via the round cap and the blocks-release split.

### Failure & recovery

- Long tasks run in background, log to disk, and append heartbeat lines (`[hh:mm] step N done`). Heartbeating agent silent 5 min → dead; non-heartbeating agent silent 15 min → kill and restart (Codex channel: 30 min, it hangs silently). A single long tool call (pipeline run, full test suite) is not silence. Monitor greps must include failure signatures.
- Checkpoint with git: `git add <leased paths> && git commit -m "wip(<task>): step N"`, squash at batch end — but no wip commits while parallel writers exist (`git add -A` grabs their work; a moving HEAD breaks deploy fingerprints). Track state in `.agent-runs/<batch>/<task>.json`; an agent's first step is to read it and resume from N+1.
- Idempotence: steps overwrite deterministically (no append steps); each step has a checkable done-criterion and is skipped if met; conclusions count only once saved to disk. Side-effect nodes (deploy, message, DB write, push): save idempotency key → execute → save result. Auto-retry only pure read/compute nodes.
- Upstream stages save structured files; aggregation is a mechanical merge and can be rerun alone.
- Deploy fingerprint mismatch → don't redeploy. Use `git status --porcelain` + the actual production artifact to tell "didn't land" from "someone else's work landed"; for the latter roll back to the last known-good commit, abort, report. Rollback skips review.
- **Human gate** (main session asks the user directly, never via an agent; never auto-approve; user absent → save state to disk and wait): `git push`/force push, production deploy, data/table deletion, external messages, schema changes/migrations, policy violations, low confidence, repeated failure, ambiguous intent. Present diff stat + exact commands + affected surface + rollback.

### Concurrency

- Parallel only if all hold: no file overlap (incl. tests), no shared schema/config keys/migrations, no output dependency, **no shared production resources** (pipeline runs, LLM budget pool, scrape quotas, prod DB writes). Otherwise serialize — serial is the default.
- Hot files (>1500 lines or touched by ≥3 consecutive batches): one holder at a time.
- Isolation: file leases in the prompt + `.agent-locks/<task>.json` (honor-system unless a PreToolUse hook enforces them — check `grep -n PreToolUse ~/.claude/settings.json`; add one if enforcement is needed), or git worktrees when two batches must touch the same files (run `git worktree prune` first; merge by hand).
- Before deploy, recompute `git rev-parse HEAD` + hash of `git status --porcelain` against the values recorded at start; abort and report on mismatch.
- Freeze the field contract before parallel data/render work.

### Defaults

- **Fail closed:** `undefined`/`null`/`0`/`""`/NaN/unknown names never mean "allowed/unlimited/skip".
- Structural checks and regression guards must be seen failing once (inject a defect) before they count; state their scan scope.
- Thresholds here (6 modules, 3 rounds, 5/15/30 min, 1500 lines) are defaults; explain any deviation and record the reason in memory.
- Environment claims ("this repo is X") need a self-check command (e.g. `git rev-parse --is-inside-work-tree`); don't copy env lines. This file holds rules only; project facts and lessons go in memory.
