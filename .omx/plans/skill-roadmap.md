# hwp-editable-html-pipeline Skill Roadmap (2026-03-17)

## Purpose
이 문서는 `~/.codex/skills/hwp-editable-html-pipeline/` skill을
문서형 운영 wrapper에서 시작해, 실제 HWP → Editable HTML 파이프라인을 점진적으로 자동화하는 reusable system으로 키우기 위한 버전 로드맵이다.

## Current State (as of 2026-03-17)
현재 skill에는 아래가 있다.
- `SKILL.md`
- references/
- `check_workspace.py`
- `launch_team.py`
- `summarize_blockers.py`
- stub helper 3종:
  - `run_extract_sample.py`
  - `run_render_sample.py`
  - `run_verify_sample.py`

현재 docs2html-gpt workspace에는 아래 artifact가 이미 존재한다.
- normalized JSON
- render HTML/CSS
- mapping/payload 샘플
- verification report / regression summary
- specs/
- `.omx/plans/`

즉, skill은 이미 **운영 wrapper + partial helper** 단계에 도달해 있다.

---

## Version Roadmap

### v0.1 — Wrapper Skill
**목표**
- 운영 플로우를 고정한다.

**포함 범위**
- `SKILL.md`
- lane contract references
- output path references
- rerun playbook
- `check_workspace.py`
- `launch_team.py`
- `summarize_blockers.py`

**완료 기준**
- 새 세션에서 같은 플로우를 재현할 수 있음
- team follow-up task를 일관되게 생성 가능
- direct / subagent / team 라우팅 기준이 문서화됨

---

### v0.2 — Non-stub Core Helpers
**목표**
- stub helper 3개를 실사용 가능한 CLI로 승격한다.

**포함 범위**
- `run_extract_sample.py`
- `run_render_sample.py`
- `run_verify_sample.py`
- optional shared helpers:
  - `common_paths.py`
  - `common_status.py`

**핵심 기능**
- extraction artifact 생성/갱신
- render manifest 생성/갱신
- verification report 생성/갱신
- `PASS / FAIL / BLOCKED` 상태 및 exit code 표준화

**완료 기준**
- `/Users/tykim/Documents/docs2html-gpt` 에서 세 스크립트가 의미 있는 결과를 냄
- verify script가 report를 재생성 가능
- fake PASS 없이 blocker를 드러냄

---

### v0.3 — Verification Hardening
**목표**
- 검증 단계를 실제 gate system으로 강화한다.

**포함 범위**
- visual diff adapter
- key-region diff adapter
- geometry drift metric adapter
- payload injection evidence handling
- font coverage / font log / whitelist evidence

**핵심 기능**
- render output 존재 여부가 아니라 실제 diff metric으로 PASS/FAIL 판정
- injection stability를 report에 반영
- font fallback 로그를 verification gate에 연결

**완료 기준**
- verification report가 측정값 기반으로 갱신됨
- `run_verify_sample.py --strict` 가 release gate처럼 동작

---

### v0.4 — Lane Automation
**목표**
- rerun 시 전체 team을 다시 돌리지 않고 필요한 lane만 다시 돌리게 한다.

**포함 범위**
- lane별 rerun helper
- blocker → owner/lane 자동 추천
- partial artifact reuse 강화
- follow-up task generator 개선

**핵심 기능**
- “HTML 없음 → W3”, “mapping provisional → W4”, “verification only → W5” 식으로 자동 추천
- stale team 상태 정리와 후속 rerun 명령 자동 생성

**완료 기준**
- partial failure 시 rerun scope가 자동으로 좁아짐
- 운영자가 manual reasoning 없이 다음 lane을 고를 수 있음

---

### v0.5 — Repo Integration
**목표**
- skill이 구현 repo와 자연스럽게 결합되도록 한다.

**포함 범위**
- repo scaffold 기준 정착
- `src/`, `tests/`, `fixtures/`, `artifacts/` 연결
- README / runbook / skill references sync
- git-aware flow optional support

**핵심 기능**
- skill이 단순 조율기가 아니라 repo-native pipeline helper가 됨
- tests/fixtures 를 canonical 입력으로 사용

**완료 기준**
- skill helper가 implementation repo와 직접 연결됨
- new-session bootstrap이 더 짧아짐

---

### v0.6 — Multi-format Expansion
**목표**
- HWP-first skill을 multi-format pipeline으로 확장한다.

**확장 대상**
- PDF
- DOC/DOCX

**핵심 방식**
- common normalized schema 재사용
- format-specific adapters 추가
- references/ 와 scripts/ 를 format별로 분리 확장

**완료 기준**
- HWP 외 문서도 같은 verify flow로 진입 가능
- lane model은 유지되고 adapter만 달라짐

---

### v1.0 — Stable Production-grade Skill
**목표**
- 새 세션/새 샘플/새 팀에서도 일관되게 재사용 가능한 stable skill로 만든다.

**포함 범위**
- deterministic extract/render/verify helpers
- hardened lane contracts
- standardized team/subagent routing
- stable PASS/FAIL/BLOCKED gate system
- new-session bootstrap documentation complete

**완료 기준**
- 새 세션에서 skill 호출만으로 현재 상태 파악 가능
- 필요한 lane만 rerun 가능
- verification output이 release-quality 판단 근거가 됨

---

## Recommended Immediate Priority
현재는 아래 순서가 가장 좋다.
1. **v0.2** — non-stub core helpers
2. **v0.3** — verification hardening
3. **v0.4** — lane automation

이유:
- helper가 먼저 강해져야
- verification이 강해지고
- 그 다음에 rerun automation이 의미를 가짐

---

## Upgrade Policy
각 버전 업 때마다 남겨야 할 것:
- changed files
- 새 capability
- 여전히 남은 blocker
- 다음 버전 목표
- docs2html-gpt 기준 검증 결과

즉, skill 업그레이드는 코드 변경만이 아니라 **운영 증거까지 포함한 버전업** 으로 관리한다.

---

## Short Summary
이 skill은 아래 순서로 자라야 한다.
- wrapper
- non-stub helper
- hardened verification
- lane automation
- repo integration
- multi-format

이 구조를 따르면, 현재의 문서 중심 team workflow가 장기적으로는 reusable productized skill system으로 발전한다.
