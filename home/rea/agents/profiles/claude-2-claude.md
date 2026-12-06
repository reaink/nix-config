## Change Tiering (see ~/.claude-2/AGENTS.md for detail)

Match process weight to change risk — do NOT apply the full pipeline to everything:

- **Config-level** (keywords, thresholds, quotas, time windows, toggles, frequencies, copy numbers): edit and deploy directly from the main session with targeted verification only. No subagent, no tests, no review, no full-pipeline run. This is an explicit exemption from the delegation rule below — such edits count as trivial edits.
- **Display-level** (ordering, folding, copy, styling, render position): one implementation agent + lightweight verification. No separate review round.
- **Logic-level** (new features, scheduling mechanisms, schema/migrations, decision rules, concurrency, security): full flow — implement → cross-model review → fix → deploy → verify.

Never bundle config-level changes into a code-level batch; ship the config part immediately and route the code part separately.

## Testing & Review Economy (MANDATORY)

Tests, review rounds, and regression checks are reserved for important logic only:

- **Write tests ONLY for the most important logic**: core decision rules, data-integrity paths, concurrency, security, schema/migrations, external contracts.
- **Simple code gets ZERO test coverage** (glue, simple CRUD, straightforward mappings, formatting, config plumbing) — this is deliberate, not an omission; never report missing tests there as a gap.
- **Simple changes skip review and regression entirely**: no review round, no bidirectional regression checks. Implement + targeted spot verification IS the complete process.
- **Logic-level ≠ automatic full pipeline.** A change that technically hits logic-level criteria but is simple, low-risk, and trivially verifiable is handled like display-level: one implementation pass + lightweight verification. The full flow (review + tests) runs only for changes that are both important and genuinely risky.

## Model Division of Labor (MANDATORY)

Strict role split by model — this is a hard rule, not a preference. This profile runs on a GLM proxy (`glm-5.3[1m]` via `ANTHROPIC_BASE_URL`), not Anthropic Fable/Opus, so the cross-model executor is Codex.

- **GLM 5.3 (main session, `glm-5.3[1m]`): architecture & orchestration ONLY.** Architecture, design, task decomposition, dispatching work to agents, and final lightweight acceptance of delegated results. GLM 5.3 must NOT write implementation code, apply fixes, or do detailed reviews itself.
- **Execution (implementation, bug fixes, investigation, mechanical coding): delegate to Codex.** Use Codex agents (GPT 5.5/5.6) via the codex-plugin-cc plugin (`codex:rescue` skill or `codex:codex-rescue` agent type). The Agent tool's `model: "opus"` is NOT a cross-model path in this profile — the proxy maps it back to GLM 5.3 (`ANTHROPIC_DEFAULT_OPUS_MODEL=glm-5.3[1m]`), so it does not satisfy the division.
- **Workflow tool included.** Every `agent()` call inside a Workflow script MUST run on a non-GLM executor: pass the Codex agentType (`agentType: "codex:codex-rescue"`) or another non-GLM model. Never omit it — omitting inherits the main-session GLM model, which violates this rule. This overrides the Workflow tool's own "default to omitting model" guidance.
- **Review: also delegate to Codex.** Cross-model review is automatic by construction here — GLM 5.3 orchestrates, Codex implements/reviews, so reviewer and implementer are always different model families. No same-family self-review.
- **No silent fallback.** If the Codex channel is unavailable (plugin not installed/enabled, or the channel hangs — see ~/.claude-2/AGENTS.md §7's 30-min stop-loss and "3 hangs ⇒ channel down" rule), inform the user before doing any execution/review work on GLM 5.3 directly. Trivial one-line edits and conversational answers are exempt.
