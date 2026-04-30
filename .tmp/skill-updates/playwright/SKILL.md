---
name: "playwright"
description: "Use when the task requires automating a real browser for navigation, form filling, snapshots, screenshots, data extraction, or UI-flow debugging. Default to MCP Playwright browser tools in this environment; use CLI scripting only if the user explicitly asks for it or MCP tools are unavailable."
---


# Playwright Skill

Drive a real browser using the available MCP Playwright browser tools in this environment.
Treat this skill as browser-tool-first automation. Do not pivot to repo-local Playwright scripts or `@playwright/test` unless the user explicitly asks for test files or scripts.

## Default Tooling

Default to these tools:

- `browser_navigate`
- `browser_snapshot`
- `browser_click`
- `browser_fill_form`
- `browser_type`
- `browser_select_option`
- `browser_tabs`
- `browser_take_screenshot`
- `browser_console_messages`
- `browser_network_requests`
- `browser_wait_for`

Use shell or CLI-based Playwright only when:

- the user explicitly asks for a reusable script,
- MCP browser tools are unavailable for the needed interaction,
- or the task is specifically about Playwright CLI/test code.

## Core Workflow

1. Navigate to the page.
2. Capture an accessibility snapshot.
3. Interact using snapshot targets.
4. Re-snapshot after navigation or meaningful DOM changes.
5. Capture evidence: screenshot, console messages, or network requests when useful.

Minimal loop:

1. `browser_navigate`
2. `browser_snapshot`
3. `browser_click` or `browser_fill_form`
4. `browser_snapshot`

## When to snapshot again

Snapshot again after:

- navigation
- clicking elements that change the UI substantially
- opening/closing modals or menus
- tab switches

Refs can go stale. When a command fails due to a missing ref, snapshot again.

## Recommended patterns

- For forms, prefer `browser_fill_form` when fields are stable and visible together.
- For dynamic widgets, use `browser_click`, `browser_type`, and `browser_select_option` after a fresh snapshot.
- For async UI issues, pair the interaction with `browser_wait_for`, `browser_console_messages`, and `browser_network_requests`.
- For tab or popup work, use `browser_tabs` and re-snapshot after switching.

## References

Open only what you need:

- CLI command reference: `references/cli.md`
- Practical workflows and troubleshooting: `references/workflows.md`

## Guardrails

- Always snapshot before referencing element ids like `e12`.
- Re-snapshot when refs seem stale.
- Prefer explicit browser tools over `browser_run_code` unless standard actions cannot express the interaction.
- Do not add or restore repo-local Playwright scripts, wrappers, or package.json tasks unless the user explicitly asks for that path.
- When using screenshots or saved artifacts, keep them in tool output locations or a user-approved path; do not introduce new repo-top-level artifact folders by default.
- Use browser-level validation for UI/runtime behavior, not source-only guesses.
- If a reusable Playwright script is requested, state clearly that you are switching from MCP-tool interaction to script generation.
