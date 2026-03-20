# HWP Editable HTML Control

This folder is the **control-plane home** for the HWP → Editable HTML workflow.
It exists so the system is managed from one clearly named place instead of the older `docs2html/` repo.

## What lives here
- launcher wrappers for the two supported variants
- one-command pipeline starter scripts
- bootstrap / variant / usage documents
- links back to the global skill at `~/.codex/skills/hwp-editable-html-pipeline/`

## Recommended default
Use the **official Codex subagents** starter unless you explicitly want the lighter legacy flow.

## Simplest way to start
```bash
cd /Users/tykim/Documents/hwp-editable-html-control
./scripts/run_pipeline.sh
```

or equivalently:
```bash
cd /Users/tykim/Documents/hwp-editable-html-control
./scripts/파이프라인-실행해.sh
```

## What happens now
- a new project is created under `/Users/tykim/Documents/`
- a source HWP is auto-detected unless you pass `--source`
- the official Codex subagents starter is used by default
- a structured startup package is printed
- the Start Prompt is copied to the clipboard when possible
- the standard first-check commands are automatically run in the new project
- the current session can then continue subagent-first from the generated project

## Explicit project/source example
```bash
./scripts/run_pipeline.sh my-hwp-project --source "/full/path/to/file.hwp"
```

## Bootstrap-only option
If you only want scaffold creation without the immediate post-checks:
```bash
./scripts/run_pipeline.sh my-hwp-project --source "/full/path/to/file.hwp" --no-post-checks
```

## Other launchers
### Official Codex subagents direct wrapper
```bash
./scripts/start_official_subagents.sh my-hwp-project --source "/full/path/to/file.hwp"
```

### Legacy starter direct wrapper
```bash
./scripts/start_legacy.sh my-hwp-project --source "/full/path/to/file.hwp"
```
