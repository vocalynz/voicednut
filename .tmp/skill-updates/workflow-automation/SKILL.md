---
name: workflow-automation
description: Execute repetitive engineering workflows reliably with reproducible steps, explicit stop conditions, command ordering, and narrow-first verification. Use for refactors, testing, migrations, setup, release checks, dependency-free script loops, and repeatable repo operations.
---

# Workflow Automation

## When To Use

Use this skill when the task is procedural, repeatable, or benefits from a fixed execution sequence more than open-ended reasoning.

## Workflow Principles

- Prefer deterministic commands over manual repetition.
- Run narrow checks before broad checks.
- Stop at the first high-signal failure unless the user explicitly wants a full sweep.
- Record exact commands and outcomes so the workflow is reproducible.
- When a workflow changes files, verify immediately after the change that caused it.
- State explicit stop conditions and the pass condition before running the loop.
- Reuse repository scripts before writing one-off command sequences.
- Keep workflow automation reversible: avoid destructive cleanup unless the user explicitly approves it.
- Parallelize independent discovery or read-only checks when the outputs do not depend on each other.
- After each file-changing step, checkpoint the worktree or verification signal before expanding the loop.

## Supported Workflow Shapes

### Refactor Workflow

1. Define the intended mechanical change.
2. Map the affected files and the minimal verification surface.
3. Apply the smallest reviewable diff set.
4. Run focused checks on touched paths first.
5. Expand to broader validation only after the narrow checks pass.

### Testing Workflow

1. Identify the smallest test or script that exercises the target behavior.
2. Run package-level tests only if focused checks are insufficient.
3. Capture the first failure with its exact command and output summary.
4. After a fix, rerun the originally failing check before broader checks.

### Migration Workflow

1. Confirm the migration command and prerequisites.
2. Run the migration once.
3. Verify resulting schema/data expectations.
4. Confirm backward compatibility or rollback expectations if relevant.

### Setup Workflow

1. Verify required env files and package scripts.
2. Run setup commands in dependency order.
3. Confirm startup or preflight checks.

### Migration Or Refactor Loop

1. List affected files or packages.
2. Apply one mechanical step.
3. Run the closest static check or test.
4. Continue only when the step passes or the failure is understood.
5. Keep a rollback note for any schema, data, or generated-file change.

## Required Workflow Report

1. `Objective`
2. `Stop Conditions`
3. `Pass Condition`
4. `Steps Run`
5. `Results`
6. `Fixes Applied`
7. `Next Action`

Rules:

- `Stop Conditions` must state when the workflow halts immediately instead of continuing.
- `Pass Condition` must say what counts as a completed loop.
- `Steps Run` must list commands in execution order.
- `Results` must say pass/fail/blocked for each step.
- `Fixes Applied` is optional when no file changes were made.
- `Next Action` should be one concrete unblocker if the workflow ends blocked.

## Workflow Construction Rules

Before listing commands:

1. Reuse existing repo commands and helpers before inventing a new script or alias.
2. Order steps from cheapest signal to most expensive signal.
3. Mark each step as one of:
   - `gate`: must pass before continuing,
   - `optional`: useful only if prior signal is insufficient,
   - `follow-up`: run only after a fix.
4. Keep browser or runtime-heavy validation out of the default loop unless the task explicitly requires it.
5. Separate read-only discovery from mutating steps so each mutation has a clear verification point.

## Workflow Order

1. Discovery:
   - inspect scripts and env prerequisites.
   - batch independent reads/searches in parallel when useful.
2. Narrow verification:
   - run the smallest relevant test, migration, or preflight.
3. Broader verification:
   - package-level test or runtime smoke check if still needed.
4. Runtime checks:
   - only when static or narrow checks are insufficient.

## References

- Use `scripts/voicednut-workflow.sh` for common JavaScript/monorepo workflow discovery and this repository's known commands.
