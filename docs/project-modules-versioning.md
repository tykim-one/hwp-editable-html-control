# Project Modules Versioning Policy

## Goal
Anything required for a project to work on another computer must live in the project repo (or this control repo as a versioned template), not only in the global skill directory.

## Must be versioned in git
### Official Codex subagents projects
- `.codex/config.toml`
- `.codex/agents/*.toml`
- `src/hwp_pipeline/extraction/`
- project-local bootstrap docs under `.omx/plans/` when they are part of the intended workflow contract
- `AGENTS.md`
- `README.md`
- any project-local scripts needed to invoke the modular extraction logic

### Why
These files define how Codex discovers project-scoped subagents and how the extraction pipeline evolves over time. If they are not versioned, another machine cannot reproduce the same working behavior.

## Should stay global-only
- `~/.codex/skills/hwp-editable-html-pipeline/` core skill shell
- personal launchers and machine-specific helpers
- global preferences in `~/.codex/config.toml`

## Practical policy
- Global skill = reusable orchestration shell
- Project repo = actual working module/config/contracts
- Control repo = source-of-truth templates and launchers

## Templates in this control repo
- `templates/official-codex-subagents/` holds the versioned project-local subagent/config/module skeleton
- future project scaffolds should be kept aligned with these templates
