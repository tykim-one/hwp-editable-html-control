# Repo Management Model

## Repositories and responsibilities
### 1) Control repo
- path: `/Users/tykim/Documents/hwp-editable-html-control`
- purpose: launchers, variant docs, versioned templates, management policy

### 2) Global skill home
- path: `~/.codex/skills/hwp-editable-html-pipeline/`
- purpose: reusable orchestration shell shared across projects on this machine

### 3) Project repos
- purpose: actual per-project work products, configs, agents, and modular extraction logic

## Cross-machine rule
If another computer must run the project, do not rely on only the global skill copy. Commit the project-local pieces (especially `.codex/agents/` and `src/hwp_pipeline/extraction/`) into the project repo.
