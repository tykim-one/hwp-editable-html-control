# HWP Codex Subagents Session Launcher

## Fixed launcher path
- `/Users/tykim/Documents/start_hwp_codex_subagents_session.sh`

This launcher always creates a new project under:
- `/Users/tykim/Documents/<project-name>`

and uses the official Codex subagents-compatible bootstrap helper:
- `~/.codex/skills/hwp-editable-html-pipeline/scripts/new_codex_subagents_pipeline.py`

## What is different from the basic starter
This variant scaffolds:
- `.codex/config.toml`
- `.codex/agents/*.toml`
- subagent-specific runbook and prompts
- extraction module scaffold under `src/hwp_pipeline/extraction/`

## Default behavior
Default mode is `prompt`.
It prints a structured startup package with:
1. PROJECT READY header
2. Project path
3. Variant name
4. Start Prompt
5. First Commands
6. Subagent Order
7. Hard Rules
8. Escalation Rule

## Example
```bash
/Users/tykim/Documents/start_hwp_codex_subagents_session.sh my-hwp-subagents-project --source /path/to/file.hwp
```

## JSON output (optional)
```bash
/Users/tykim/Documents/start_hwp_codex_subagents_session.sh my-hwp-subagents-project --source /path/to/file.hwp --json
```

## Team command output (optional)
```bash
/Users/tykim/Documents/start_hwp_codex_subagents_session.sh my-hwp-subagents-project --source /path/to/file.hwp --mode team
```
