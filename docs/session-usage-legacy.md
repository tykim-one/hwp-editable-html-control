# HWP Pipeline Session Launcher

## Fixed launcher path
- `/Users/tykim/Documents/start_hwp_pipeline_session.sh`

This launcher always creates a new project under:
- `/Users/tykim/Documents/<project-name>`

and delegates to the global skill bootstrap helper:
- `~/.codex/skills/hwp-editable-html-pipeline/scripts/new_project_pipeline.py`

## Default behavior
The default mode is `prompt`.
That means the launcher will:
1. scaffold the new project
2. copy the sample HWP if `--source` is provided
3. print the best new-session start prompt
4. copy the prompt to the clipboard when `pbcopy` is available

## Usage
```bash
/Users/tykim/Documents/start_hwp_pipeline_session.sh <project-name> [--source /path/to/sample.hwp] [--mode prompt|team|team-exec] [--no-force]
```

## Examples
### 1) Create a new project and get the best new-session prompt
```bash
/Users/tykim/Documents/start_hwp_pipeline_session.sh my-hwp-project --source /path/to/file.hwp
```

### 2) Create a new project and print a ready-to-run team command
```bash
/Users/tykim/Documents/start_hwp_pipeline_session.sh my-hwp-project --source /path/to/file.hwp --mode team
```

### 3) Create a new project and immediately launch a team
```bash
/Users/tykim/Documents/start_hwp_pipeline_session.sh my-hwp-project --source /path/to/file.hwp --mode team-exec
```

## Recommended way to start a fresh subagent-first session
Run:
```bash
/Users/tykim/Documents/start_hwp_pipeline_session.sh my-hwp-project --source /path/to/file.hwp
```
Then paste the printed prompt into the new session.

## Notes
- `--no-force` prevents reuse of a non-empty project directory.
- `mode=team-exec` is available, but subagent-first is usually the better default.
- The scaffolded project includes:
  - `AGENTS.md`
  - `README.md`
  - `.omx/plans/` bootstrap docs
  - canonical `artifacts/` directories
  - `input/hwp/sample.hwp`
  - `tests/fixtures/hwp/sample.hwp`
