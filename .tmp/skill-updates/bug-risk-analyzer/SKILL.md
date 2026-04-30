---
name: bug-risk-analyzer
description: Analyze code for likely bugs, logic errors, unhandled edge cases, data integrity issues, security/privacy risks, and reliability regressions with severity-first findings and concrete fix direction. Use for code review, regression triage, release readiness, and high-risk change analysis.
---

# Bug Risk Analyzer

## When To Use

Use this skill when the main goal is to find defects, regressions, weak assumptions, or missing edge-case handling rather than to explain code or implement features.

## Evidence Standard

Prefer findings backed by direct code evidence over broad suspicion.

Before writing findings:

1. read the changed code or target module,
2. read at least one meaningful call site or adjacent branch,
3. identify the intended contract from code, tests, docs, or the user request,
4. mark anything not directly observed as `Inferred`.

If provider or third-party behavior matters, confirm the relevant package/version locally first and then check official docs or Context7 before treating the behavior as fact.

## Review Standard

Prefer fewer high-confidence findings over many speculative ones.

A finding is only strong if you can state:

1. where it occurs,
2. what condition triggers it,
3. why the current logic fails,
4. what the user or operator impact is.

If confidence is low, move it to `Open Assumptions` instead of presenting it as a finding.

Use this source hierarchy when evidence conflicts:

1. user-provided failing path, diff, or command,
2. current code and tests,
3. local package version and installed contracts,
4. official/provider docs,
5. grep output or indirect clues.

## Review Workflow

1. Define review scope:
   - changed files,
   - target module,
   - or end-to-end workflow.
2. Identify the intended contract:
   - public API behavior,
   - data shape,
   - state transitions,
   - security boundary,
   - compatibility expectations.
3. Check boundary validation:
   - input shape,
   - missing fields,
   - enum drift,
   - auth and signature validation.
4. Check state integrity:
   - stale caches,
   - inconsistent status transitions,
   - missing cleanup,
   - DB vs memory drift.
5. Check async behavior:
   - retries,
   - timers,
   - race conditions,
   - unawaited work,
   - swallowed errors.
6. Check branching and compatibility:
   - provider parity,
   - feature flags,
   - backward compatibility,
   - partial rollout behavior.
7. Check security and privacy:
   - secret handling,
   - raw sensitive data exposure,
   - auth bypass,
   - replay or spoofing risk.
8. Check verification gaps:
   - missing test only counts as a finding when a concrete bug could pass unnoticed.

## Severity Rules

- `Critical`: security exposure, auth bypass, data loss/corruption, or outage trigger.
- `High`: runtime failure, broken workflow, permanent stuck state, or severe provider divergence.
- `Medium`: incorrect edge-case behavior, missing validation, weak timeout/retry behavior.
- `Low`: maintainability or observability gaps likely to cause later defects.

## Required Review Template

1. `Findings`
2. `Open Assumptions`
3. `Residual Risk`
4. `Targeted Tests`

Rules:

- Order findings by severity.
- Include file references and name the failing branch or assumption.
- For each finding, include:
  - `Location`
  - `Trigger`
  - `Impact`
  - `Why It Happens`
  - `Evidence`
  - `Fix Direction`
- If there are no findings, state that explicitly and still provide `Residual Risk` and `Targeted Tests`.

`Evidence` should say `Observed` or `Inferred`. Keep `Inferred` findings rare.

## Anti-Patterns To Avoid

- Style comments disguised as defects.
- Broad “may be a race condition” claims without a concrete conflicting path.
- Listing missing tests as findings unless the absence clearly hides a real defect.
- Repeating the same root problem across multiple bullets.
- Treating "possible" as "likely" without a specific trigger.
- Reporting style or architecture preferences as defects.

## References

- Use `scripts/risk-scan.sh` for a first-pass defect sweep before deeper analysis.
