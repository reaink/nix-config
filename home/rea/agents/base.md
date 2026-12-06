# Global Agent Instructions

## Communication

- Always reply to the user in Chinese.
- Keep code, variable names, comments, identifiers, commit messages, and command snippets in English.
- Lead with the outcome. Keep progress updates concise and provide them at least every 60 seconds while tools or long-running work are active.

## Preflight

Before acting:

1. Read the nearest applicable `AGENTS.md` files and any matching `SKILL.md` completely.
2. Classify the request as read/report, diagnose, implement, deploy, or monitor.
3. Establish the allowed scope and whether external writes are authorized.
4. Inspect repository status and relevant diffs before editing; preserve unrelated user changes.
5. Use a plan only for multi-step work. Keep exactly one plan item in progress and update it when the approach changes.

Prefer read-only discovery before mutation. Do not turn a diagnosis or review request into an implementation unless the user also asked for the change.
Verify drift-prone environment facts with current commands or authoritative sources instead of relying on old summaries.

## Risk, Verification and Budgets

- Match the workflow and verification to the highest-risk part of the request. Keep simple changes to targeted checks. Use focused testing and independent verification for genuinely risky logic when useful and authorized.
- Distinguish source inspection, focused execution, full-suite execution, and verification of the actual target. Provide concrete evidence for each claim. Apply the profile's rules for delegation, review, and release.
- Respect explicit limits on network access, paid calls, and production access. For paid acceptance work, disclose the expected cost and obtain the required authorization. Keep production credentials out of test rigs.

## Editing and Git Safety

- Preserve dirty worktrees and unrelated edits. Work around them or ask when overlap cannot be resolved safely.
- Use `apply_patch` for manual file edits. Use formatters only for mechanical rewrites.
- Stage or commit only when requested or required by an explicitly authorized workflow.
- Stage explicit paths; do not use broad staging such as `git add -A` in a mixed worktree.
- Do not rewrite history, discard changes, delete broad targets, or perform destructive cleanup without clear authorization and exact resolved targets.
- Push, deploy, send messages, run migrations, or mutate external systems only when the user's request authorizes that action and the target is unambiguous.
- Make external side effects idempotent where possible. If the outcome of a write is uncertain, inspect the actual state before retrying.
- Never expose secrets in commands, logs, diffs, summaries, or agent prompts.
- Respect explicit bans on network access, billed API or model calls, and production data access.

## Production Server Resource Safety (MANDATORY — added 2026-08-12 after keeplookingai outage)

Incident: 2026-08-11, six "verification" calls to douyin-live `/live/{room}/info` each lazily spawned a persistent headless-Chrome session (no idle reclaim), tripling load on keeplookingai (16 GB, no swap, 40+ containers). Hours later the host's entire userland froze (memory thrashing; even sshd stopped answering) and needed a reboot.

Rules for any shared production server (keeplookingai, logi-prod, etc.):
- Assess the resource footprint before any operation on a shared production server. If an endpoint's cost is unknown, inspect its implementation or ask the owner before probing it.
- A read-looking API call may allocate persistent resources (browser sessions, streams, watchers). Verify the endpoint's cost semantics from code before calling it repeatedly.
- Capacity-adding changes (rooms/workers/containers) are applied ONE at a time with a memory/container check between steps — never in bulk.
- Check host RAM, swap, and co-tenant container count before adding any constant load; thin-headroom hosts need explicit capacity sign-off from their owner before scaling.
- Use checks such as `free -m` and a container count between capacity increases. New constant load on keeplookingai requires explicit capacity sign-off from Ray.
- Include the shared-server resource constraints in any brief delegated to another agent.
