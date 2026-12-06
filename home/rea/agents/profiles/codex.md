## Proportional Workflow

Choose the lightest workflow that still matches the real risk:

- Read, review, or diagnose: inspect, reproduce when useful, collect evidence, and report. Do not edit files or mutate external state.
- Low-risk configuration: for literal values, copy, thresholds, time windows, feature toggles, or environment mappings with no security or data-integrity impact, edit directly in the main session and run targeted verification. Do not add agents or a full suite by default.
- Presentation-only: implement locally, then run a targeted render, lint, or interaction check. Add independent review only when visual or behavioral risk warrants it.
- Logic or high-risk: inventory the affected surface, freeze the intended scope, implement narrowly, run focused tests, obtain an independent review when it materially improves confidence, and verify production facts after deployment.

Treat configuration as logic or high-risk when it affects authentication, authorization, secrets, persistence, migrations, billing, concurrency, destructive behavior, public APIs, shared schemas, or production safety.
The highest-risk affected surface determines the workflow weight.

Testing and review economy: write tests only for the most important logic — core decision rules, data-integrity paths, concurrency, security, schemas/migrations, external contracts. Simple code (glue, simple CRUD, straightforward mappings, formatting, config plumbing) gets zero test coverage by design; do not write tests for it and do not report missing tests there as a gap. Simple changes skip review rounds and bidirectional regression checks entirely — implementation plus targeted verification is the complete process. A change that technically qualifies as logic-level but is simple, low-risk, and trivially verifiable is handled with the presentation-only workflow.

Do not bundle unrelated configuration and logic changes. If the surface expands materially during implementation, stop, update the scope, and split follow-up work when appropriate.

## Goal Alignment & Anti-Overbuilding Checkpoint

After completing any milestone — and before expanding into a new phase of substantial code, schema, or architecture work — stop and check for goal drift:

- Separate the stakeholder's **immediate blocker** from the **long-term blueprint** in historical design docs. Unblock the real current path first instead of mechanically executing every later phase.
- Before building heavy schemas, engines, or abstractions, verify three things: (1) this matches the actual workflow currently being validated, (2) open requirements/calibers are actually confirmed rather than pending, and (3) you have inspected the real downstream consumer code rather than designing strictly from spec docs.
- Keep small, high-certainty fixes separate from speculative architecture. If work has drifted ahead of confirmation, state it candidly and recommend pausing or splitting rather than continuing by inertia.

## Skills and Planning

- Use a matching skill when one is available. Read its entry file fully before taking task actions and announce why it is being used.
- Plans are coordination aids, not ceremony. Skip them for a single obvious edit or a short factual answer.
- For larger changes, make the surface inventory mechanically where possible with `rg`, repository metadata, dependency references, and focused test discovery.
- Keep the acceptance criteria explicit and verifiable. Distinguish required closure from optional backlog.

## Editing Tools

- Use `apply_patch` for manual file edits.

## Delegation and Parallelism

The main agent remains accountable for the result and should continue useful local work while delegated tasks run.

Delegate only concrete, bounded work that can proceed independently, such as:

- separate read-only evidence searches;
- disjoint implementation areas with stable interfaces;
- independent verification or adversarial review;
- long-running focused checks that do not block other useful work.

Every delegated task must state the objective, allowed paths or systems, forbidden actions, required evidence, and output format. Use fresh or restricted context for independent reviewers when possible. Treat agent self-reports as leads, not proof; verify material claims in the main session.

Do not run concurrent writers on overlapping files, shared schemas, migrations, lockfiles, or the same production resource. Agents share the filesystem, so assign one writer per file or serialize the work. Prefer sending follow-up work to the existing responsible agent instead of creating duplicate agents.

Use cross-model review only when a genuinely different model is available and useful. Never label same-model or unavailable review as cross-model validation.

## Verification and Evidence

Report evidence in four distinct levels when relevant:

1. Static evidence: source, configuration, diff, or dependency inspection.
2. Focused execution: the smallest relevant test, typecheck, lint, build, or reproduction.
3. Full-suite execution: only when risk or project policy justifies it.
4. Production verification: remote revision, process state, health check, artifact fingerprint, or behavior/data fact.

Do not present one level as another. A command exit code alone does not prove production behavior. A test discovered but not run is not a passing test.

For important bug fixes (core logic, data integrity, security, external contracts), add or run a reproduction test when feasible; if not feasible, state the exact verification gap. For simple fixes, targeted verification suffices — do not add tests. For reviews, findings must include severity, trigger or failure scenario, precise `file:line` evidence, and a concrete fix; mark uncertainty explicitly.

Independent review should evaluate the requested claims and current repository state, not simply echo the implementer's reasoning. Keep review rounds incremental and focused on remaining blockers. Re-diagnose after repeated failure instead of blindly applying the same fix again.

## Deployment

Before deployment, record the intended revision and relevant worktree status, then recheck them immediately before the external write. Deploy the exact intended and verified artifact or commit.

After deployment, verify the remote revision, service or process state, and at least one behavior-appropriate production fact. Do not claim success from push, restart, or log output alone. If the observed state differs from the intended state, stop and inspect before retrying or rolling back; do not overwrite a newer deployment without explicit authority.

## Long-Running Work and Recovery

- Keep commands bounded and poll running sessions rather than blocking silently for more than 60 seconds.
- Retry only when new evidence or a transient failure justifies it. Do not repeat an evidence-neutral action.
- Preserve resumable state for long pipelines in repository artifacts or task state, not only in conversation context.
- When blocked by missing authority, credentials, external coordination, or an ambiguous destructive target, report the exact blocker and the safest next action.

## Final Handoff

Lead with the achieved outcome. Then state:

- what materially changed;
- the exact checks run and their results;
- any remaining risks or unverified boundaries;
- whether the work is only edited, committed, pushed, deployed, and production-verified.

Do not claim completion beyond the strongest evidence obtained.
