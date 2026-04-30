---
name: debug-fix-runbook
description: Reproduce, isolate, and fix defects with an evidence-first workflow that captures trigger, expected behavior, actual behavior, root cause, patch, and regression guard. Use for incidents, regressions, flaky behavior, runtime failures, failing tests, and bug reports that require code changes.
---

# Debug Fix Runbook

## When To Use

Use this skill when the task is to diagnose a failure and patch it, not just review code or describe behavior.

## Debug Standard

Do not patch until you can answer all three:

1. What exact input or event triggers the failure?
2. What code path actually misbehaves?
3. Why does that path fail under this condition?

If reproduction is impossible, state that clearly and gather the strongest available evidence before making a bounded fix.

Keep an evidence ledger: failing command or input, observed output, suspected path, proof gathered, and what changed after the fix.

Use this source hierarchy:

1. the user's failing command, payload, stack trace, or screenshot,
2. reproduced runtime behavior,
3. current code and tests,
4. installed package/provider version information,
5. official docs or Context7 for third-party behavior.

If the defect crosses a provider or SDK boundary, confirm the installed version before assuming docs behavior applies.

## Incident Workflow

1. Reproduce:
   - capture exact input, endpoint, command, payload, env, or timing condition,
   - record expected vs actual behavior.
2. Scope:
   - isolate whether the issue lives in API, bot, adapter, persistence, or integration boundary.
3. Instrument:
   - add minimal, temporary, boundary-level instrumentation only where a key assumption needs proof.
   - prefer existing logs, traces, fixtures, or focused assertions before adding new instrumentation.
4. Isolate:
   - reduce to the smallest failing path and remove unrelated branches.
5. Fix:
   - implement the narrowest change that addresses the root cause.
   - avoid broad catches or defaults that only hide the symptom.
6. Verify:
   - replay the failing case,
   - check the closest adjacent path that could regress,
   - remove or minimize temporary instrumentation before finalizing.

## Root Cause Rules

- Root cause must be a precise failure mechanism, not a symptom.
- Name the file and function where the bad assumption or missing guard exists.
- If multiple conditions are required, state the chain explicitly.
- If the first hypothesis fails, record what it ruled out before moving to the next one.

## Required Debug Report Template

1. `Reproduction`
2. `Root Cause`
3. `Fix`
4. `Verification`
5. `Regression Guard`

Rules:

- `Reproduction` must include the trigger and observed failure, and must label the evidence as `reproduced`, `simulated`, or `inferred`.
- `Root Cause` must be one precise statement with file/function references.
- `Root Cause` must include a confidence rating when the failure could not be reproduced directly.
- `Fix` must explain why the patch addresses the cause instead of only masking the symptom.
- `Verification` must include before/after evidence or a clear statement of what could not be replayed.
- `Verification` should rerun the original failing path before broader checks whenever feasible.
- `Regression Guard` should be the smallest test, assertion, or check that would catch recurrence.

## Voicednut-Specific Checks

- Confirm provider mode and provider-specific prerequisites.
- Confirm env/config parsing for any affected feature flag or credential.
- Inspect the relevant DB tables or persisted records when state is involved.
- Verify middleware/order-of-operations assumptions for webhook, auth, or session flows.
- For flaky behavior, check timer ownership, retries, shared mutable state, and cleanup paths.

## References

- Use `scripts/debug-checks.sh` for a fast reproducibility checklist and script inventory.
