# HWP Editable HTML Control Repository

This directory manages the control-plane for the HWP editable HTML system.

## Intent
- Keep launcher entrypoints and management docs in one well-named place.
- Prefer the official Codex subagents variant for new projects.
- Keep the legacy variant available for compatibility only.

## Rules
- Treat this folder as the source of truth for launchers and usage docs.
- Do not mix sample render artifacts here; those belong in per-project workspaces.
- The global reusable skill remains at `~/.codex/skills/hwp-editable-html-pipeline/`.

## One-command behavior
If the user starts a session in this folder and says `파이프라인 실행해`, interpret that as the control-plane shortcut for:
1. run `./scripts/run_pipeline.sh`
2. allow it to scaffold a new project with the official Codex subagents starter
3. after bootstrap, immediately inspect the new project using the standard first-check commands
4. continue subagent-first from that new project using the printed Start Prompt and the project-scoped official subagents

If no explicit project name is provided, use the launcher’s timestamp-based default.
If no explicit source path is provided, use the launcher’s auto-detected HWP source.
Do not stop at scaffold creation alone unless the user explicitly asks for bootstrap-only behavior.
