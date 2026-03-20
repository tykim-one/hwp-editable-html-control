# HWP Pipeline Variants (2026-03-18)

이 문서는 현재 준비된 두 가지 버전을 **분리해서 관리**하기 위한 기준 문서다.

## Variant A — Legacy Subagent-first Starter
이 버전은:
- global skill 사용
- project-local `AGENTS.md` 사용
- subagent-first 운영
- 공식 `.codex/agents/*.toml` 커스텀 agent 정의는 사용하지 않음

### Launcher
- canonical: `/Users/tykim/Documents/start_hwp_pipeline_session_legacy.sh`
- compatibility alias: `/Users/tykim/Documents/start_hwp_pipeline_session.sh`

### Global helper
- `~/.codex/skills/hwp-editable-html-pipeline/scripts/new_project_pipeline.py`

### Use when
- 가볍게 시작하고 싶을 때
- skill + 프롬프트 기반 subagent orchestration이면 충분할 때
- 공식 subagent TOML 세팅까지는 필요 없을 때

### Example
```bash
/Users/tykim/Documents/start_hwp_pipeline_session_legacy.sh my-hwp-project --source /path/to/file.hwp
```

---

## Variant B — Official Codex Subagents Starter
이 버전은:
- global skill 사용
- project-scoped official Codex subagents 사용
- `.codex/agents/*.toml` 생성
- `.codex/config.toml` 생성
- extraction logic module scaffold 포함 (`src/hwp_pipeline/extraction/`)

### Launcher
- canonical: `/Users/tykim/Documents/start_hwp_pipeline_session_official_subagents.sh`
- compatibility alias: `/Users/tykim/Documents/start_hwp_codex_subagents_session.sh`

### Global helper
- `~/.codex/skills/hwp-editable-html-pipeline/scripts/new_codex_subagents_pipeline.py`

### Use when
- 공식 Codex subagents 패턴을 프로젝트에 바로 심고 싶을 때
- repo_explorer / w2_extractor / w3_renderer / w4_binding / w5_verifier 를 TOML 기반으로 분리하고 싶을 때
- extraction logic을 장기적으로 모듈화하여 점진적으로 업그레이드하려 할 때

### Example
```bash
/Users/tykim/Documents/start_hwp_pipeline_session_official_subagents.sh my-hwp-subagents-project --source /path/to/file.hwp
```

---

## Separation Policy
앞으로는 아래처럼 관리한다.

### Legacy 쪽에서만 유지할 것
- `start_hwp_pipeline_session_legacy.sh`
- `new_project_pipeline.py`
- AGENTS/plan 중심 subagent bootstrap

### Official subagents 쪽에서만 유지할 것
- `start_hwp_pipeline_session_official_subagents.sh`
- `new_codex_subagents_pipeline.py`
- `.codex/config.toml`
- `.codex/agents/*.toml`
- `src/hwp_pipeline/extraction/`

### Shared between both
- global skill: `~/.codex/skills/hwp-editable-html-pipeline/`
- QA philosophy
- verification model
- source-aware fidelity rules

---

## Recommendation
### 기본 추천
- 앞으로 새 프로젝트는 **Official Codex Subagents Starter** 를 우선 추천

### Legacy를 남겨두는 이유
- 기존 방식과의 호환성
- 더 단순한 bootstrap이 필요한 경우
- 공식 subagents까지는 과한 경우

---

## Quick decision
- 단순/빠른 시작 → **Legacy**
- 공식 subagent 구조 + 장기 모듈화 → **Official Subagents**
