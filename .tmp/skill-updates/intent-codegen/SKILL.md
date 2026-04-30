---
name: intent-codegen
description: Generate or modify code that matches the user's intent, existing project structure, public contracts, and local conventions. Use for feature implementation, refactors, route or adapter updates, test additions, and any scoped code generation task where correctness depends on fitting the current repository instead of inventing a new shape.
---

# Intent Codegen

## When To Use

Use this skill for implementation work where Codex must adapt to the current repository instead of inventing a new structure, abstraction, or workflow.

## Intake Contract

Before editing, restate the request in four parts:

1. `Goal`: what the user wants added, changed, or fixed.
2. `Context`: the owning files, layer, or runtime surface.
3. `Constraints`: behavior, API, style, provider, or safety limits that must stay intact.
4. `Done When`: the narrow acceptance condition for this task.

If the request is ambiguous, prefer the narrowest safe interpretation that preserves public behavior. Only ask a question when the ambiguity changes externally visible behavior, safety, or a required contract.

Treat user-selected text, named files, failing commands, and pasted errors as the highest-priority intent signals. If those signals conflict with broader wording, call out the conflict before editing.

Use this evidence order when designing the change:

1. user-provided paths, errors, and selected text,
2. current code and adjacent call sites,
3. existing tests and examples,
4. installed package versions and lockfiles,
5. official docs and Context7 when third-party behavior matters.

## Convention Fingerprint

Collect a local fingerprint before writing code:

1. Read the entry point and at least one adjacent module in the same layer.
2. Read one analogous implementation elsewhere in the repo if it exists.
3. Confirm the owning layer:
   - `api/routes/*`: HTTP/webhook boundary and payload validation.
   - `api/services/*`: orchestration and business rules.
   - `api/adapters/*`: provider-specific behavior.
   - `bot/commands/*`: command flow and user interaction.
   - `bot/utils/*`: shared helpers and formatting support.
4. Capture one `local analog` and one `counterexample boundary`:
   - `local analog`: the closest existing implementation worth matching.
   - `counterexample boundary`: nearby code that looks similar but should not be copied because it solves a different problem.
5. Identify local conventions for:
   - naming,
   - error shape,
   - config access,
   - helper placement,
   - test location,
   - logging style.
6. Check `git status --short` when working in a repository and avoid overwriting unrelated user changes.
7. If the change touches a provider, SDK, or platform API:
   - identify the installed package name and version from `package.json` and lockfiles first,
   - use docs-first validation before changing payload, auth, webhook, or lifecycle behavior.

Do not introduce new abstractions if nearby code already solves the same problem with an existing pattern.

## Change Design Workflow

1. Map a narrow `write set` before editing.
2. Search for call sites of any function, route, schema, or env key you will touch.
3. List the `affected surfaces` that could drift if the change is incomplete:
   - provider branches,
   - bot/API handoff,
   - config validation,
   - persistence shape,
   - operator-facing status text.
4. Capture any ordering or data-shape assumption the change depends on.
5. Define `acceptance checks` before editing:
   - the narrowest runtime or source check that proves the change,
   - any doc/config/example file that must stay aligned,
   - what should remain unchanged.
6. Prefer the smallest structural change that satisfies the intent.
7. Identify `negative space`: nearby behavior that must not change.
8. If the write set expands beyond the original narrow scope, stop and restate why before continuing.

If a feature is provider-sensitive, either preserve parity or make the asymmetry explicit and guarded.

## Implementation Rules

- Match the current module shape before you write new code. Blend into the file you are editing.
- Match existing module style. In this repo that is usually CommonJS for `api/` and `bot/`.
- Reuse existing helpers before adding a new helper with similar behavior.
- Reuse local naming, branching, and response-shape patterns from the closest analog.
- Validate inputs at boundaries and keep internal helpers narrow.
- Keep errors actionable. Mention the missing prerequisite, provider, flag, or payload field.
- Preserve backward compatibility unless the user explicitly asks for a behavior change.
- Do not add dependencies without approval.
- Avoid speculative cleanup unrelated to the task.
- Do not create new files, layers, or abstractions unless the existing structure clearly cannot carry the change.
- When changing a function signature, import, or config key, verify every touched call site before finalizing.
- Prefer explicit validation and clear errors over permissive defaults.
- Keep generated tests focused on the behavior changed; avoid broad snapshots that mostly freeze incidental output.
- Do not treat unverified third-party behavior as local truth; check the installed version and primary docs first when behavior is time-sensitive.

## Quality Gate Before Finalizing

1. Re-read all changed functions end-to-end.
2. Re-check call sites and imports/exports.
3. Verify the final code still matches the chosen local analog more than it resembles a newly invented pattern.
4. Verify provider-sensitive branches are still coherent.
5. Verify docs/examples that mention the changed surface are updated, or explicitly state why no doc update is needed.
6. Verify env/config changes are reflected in validation or examples when required.
7. Run the narrowest useful check first, then expand only if signal is still missing.

## Failure Modes To Guard Against

- New helper in the wrong layer.
- Route logic leaking provider-specific details that belong in an adapter.
- Generic codegen that ignores the repository's existing response, validation, or branching style.
- Silent config drift from new env keys without validation.
- Breaking existing operator or webhook payload shape.
- Fixing one provider path while leaving another stale.
- Reporting success without checking the actual touched surface.
- Implementing the literal words while missing the user's selected file/path/error context.
- Letting a refactor change runtime ordering, persistence shape, or external response fields without naming it.

## Required Output Template

Use this structure for implementation tasks:

1. `Intent`
2. `Context`
3. `Constraints`
4. `Assumptions`
5. `Write Set`
6. `Docs`
7. `Changes`
8. `Verification`
9. `Risks`

Keep `Assumptions` brief and omit it when there are none worth noting.
Use `Docs` to say what changed in docs/examples, or state explicitly that no doc update was needed.
In `Verification`, include the exact command or source-based check used and whether it passed, failed, or could not run.

## Prompting Notes

This skill works best when the user or calling prompt includes:

- the target file, endpoint, command, or feature surface,
- one or two non-goals,
- any contract that must remain unchanged,
- whether docs/examples should stay unchanged or be updated,
- the smallest acceptable verification signal.

Short, path-aware prompts are better than broad design prompts.

## Verification Commands (Voicednut)

- API migrate: `npm run db:migrate --prefix api`
- API tests: `npm test --prefix api`
- API dev: `npm run dev --prefix api`
- Bot dev: `npm run dev --prefix bot`
- Provider preflight: `npm run preflight:provider --prefix api`

## References

- Read `references/project-map.md` for module ownership, convention fingerprinting, and common edit patterns.
