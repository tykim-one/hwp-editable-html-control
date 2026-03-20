# One-command Runbook (2026-03-20)

## Goal
From `/Users/tykim/Documents/hwp-editable-html-control`, start a new official Codex-subagents HWP pipeline project with one command and continue immediately into the first inspection steps.

## Main command
```bash
./scripts/run_pipeline.sh
```

Behavior:
- auto-generates a project name like `hwp-pipeline-YYYYMMDD-HHMMSS`
- auto-detects a suitable `.hwp` file under `/Users/tykim/Documents`
- uses the official Codex subagents starter
- prints a structured startup package
- copies the Start Prompt to the clipboard when possible
- automatically runs the standard first-check commands inside the new project

## Optional explicit project name
```bash
./scripts/run_pipeline.sh my-hwp-project
```

## Optional explicit source path
```bash
./scripts/run_pipeline.sh my-hwp-project --source /full/path/to/file.hwp
```

## Bootstrap-only mode
```bash
./scripts/run_pipeline.sh my-hwp-project --source /full/path/to/file.hwp --no-post-checks
```

## Korean alias script
```bash
./scripts/파이프라인-실행해.sh
```

## New-session phrase behavior
When a future Codex session is started inside `/Users/tykim/Documents/hwp-editable-html-control`, the phrase:
- `파이프라인 실행해`
means:
1. run `./scripts/run_pipeline.sh`
2. scaffold the new project with the official Codex subagents starter
3. immediately run the standard first-check commands in the new project
4. continue subagent-first from the printed Start Prompt / First Commands package
