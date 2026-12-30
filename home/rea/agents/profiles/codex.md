## Proportional Workflow

Choose the lightest flow matching real risk; never bundle unrelated config and logic changes:

- **Low-risk config** (literal values, copy, thresholds, toggles with no security, billing, capacity, or data-integrity impact): edit directly in main session + targeted check.
- **Presentation-only & ordinary low-risk logic:** implement locally + targeted render/lint/check; skip review rounds and regression sweeps.
- **High-risk logic** (auth, secrets, persistence/migrations, billing, concurrency, public APIs, shared schemas, production safety): inventory surface mechanically (`rg`, metadata), implement narrowly, run focused tests, use independent review when warranted, and verify production facts after deploy.

## Editing, Delegation & Parallelism

- Use `apply_patch` for manual file edits.
- Delegate only concrete, bounded, independent slices (read-only searches, disjoint implementations, independent reviews, long focused checks). Specify objective, allowed paths, forbidden actions, required evidence, and output format; reuse existing agents for follow-ups.
- Never run concurrent writers on overlapping files, schemas, migrations, lockfiles, or shared production resources. Use fresh context for independent review; never label same-model review as cross-model.

## Verification, Deployment & Handoff

- Never equate exit codes or discovered tests with verified behavior. Add or run a repro test for important bug fixes (or state the exact gap); review findings need severity, failure trigger, `file:line`, and concrete fix.
- Before deploy, record intended revision and worktree status and recheck before writing; after deploy, verify remote revision, service state, and one production behavior fact.
- Keep commands bounded, preserve resumable state on disk for long pipelines, and retry only on new evidence or transient errors.
- Handoff concisely: outcome first, material changes, exact checks run, remaining risks/gaps, and exact state (edited / committed / pushed / deployed / prod-verified).
