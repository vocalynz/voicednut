---
name: legacy-code-reader
description: Read and explain complex, unfamiliar, or legacy code with explicit execution flow, mutation points, hidden contracts, confidence labels, and risk notes. Use when onboarding to modules, tracing regressions, preparing refactors, or explaining layered code without changing it.
---

# Legacy Code Reader

## When To Use

Use this skill when code is difficult to follow because of size, branching, historical layering, provider divergence, or weak boundaries between state and control flow.

## Reading Discipline

Do not summarize files broadly before you understand one concrete path end-to-end.

Start with:

1. the entry point,
2. the next hop,
3. the first mutation or side effect,
4. the termination or handoff point.

Prefer one traced path over a shallow summary of ten files.

When the user asks a broad question, choose the most likely runtime path first and state that scope. Expand only after the first path is accurate.

Use the user's named symptom, file, route, or stack trace as the preferred starting point when available.

Use this confidence hierarchy:

1. `Observed`: directly seen in code on the traced path,
2. `Inferred`: likely from adjacent code but not fully proven on the traced path,
3. `Unknown`: missing evidence or unresolved branch.

## Analysis Workflow

1. Identify the real entry point:
   - route,
   - webhook,
   - command,
   - worker job,
   - event handler.
2. Build the shortest truthful call chain for one representative request or event.
3. Track state mutations:
   - locals that persist across callbacks,
   - Maps/Sets,
   - session objects,
   - DB writes,
   - emitted events,
   - env/feature-flag decisions.
4. Separate:
   - directly observed behavior,
   - inferred behavior,
   - missing or ambiguous behavior.
5. Identify hidden contracts:
   - field names,
   - status transitions,
   - ordering assumptions,
   - provider-specific payload expectations,
   - cleanup requirements.
6. Search for both reads and writes of important fields before explaining ownership.
7. Use helper scripts only as a map; do not treat grep output as proof of behavior.

## Explanation Rules

- Use precise file and function references.
- Name the mutation point, not just the file that contains it.
- Call out where state authority really lives.
- Distinguish hard guarantees from best-effort behavior.
- If the code is inconsistent, say so instead of normalizing it in prose.
- Keep explanation tied to observable code. Mark uncertain paths as `Inferred` or `Unknown`.
- Separate control flow from data flow when both matter; do not blend them into one vague summary.

## Required Output Template

Use this exact structure:

1. `Purpose`
2. `Execution Flow`
3. `State And Data`
4. `Hidden Contracts`
5. `Branching`
6. `Risk Notes`
7. `Safe Refactor Candidates`

Rules for each section:

- `Execution Flow`: ordered steps with function/file references.
- `Execution Flow`: label each step as `Observed`, `Inferred`, or `Unknown` when certainty differs across the traced path.
- `State And Data`: list mutation points and ownership boundaries.
- `State And Data`: do not present inferred ownership as fact; mark inferred ownership boundaries explicitly.
- `Hidden Contracts`: only implicit assumptions the code relies on.
- `Risk Notes`: top 3 risks with trigger and impact.
- `Safe Refactor Candidates`: only low-risk extractions or naming improvements.

## High-Signal Techniques

- Trace one real request or event lifecycle.
- Follow writes before reads when state is confusing.
- Search for all writes to a status/session field before explaining its meaning.
- Use blame-resistant language: explain what the code does, not what it should have done.
- Build a small call-chain map before reading large files end-to-end.
- For callback-heavy code, identify who owns cleanup, retry, and terminal state.

## References

- Use `scripts/map-hotspots.sh` for first-pass hotspot discovery.
