# hwp-editable-html-pipeline Skill Usage Guide (2026-03-17)

## Purpose
이 문서는 `hwp-editable-html-pipeline` skill을 실제로 어떻게 사용하는지,
특히 **새 세션 시작**, **현재 상태 판별**, **direct / subagent / team 선택**, **rerun**, **결과 확인**, **skill 업그레이드 루프**까지 포함해 상세히 정리한다.

## Skill Location
- `~/.codex/skills/hwp-editable-html-pipeline/`

## Current Target Workspace
이 가이드의 기준 workspace:
- `/Users/tykim/Documents/docs2html-gpt`

현재 이 workspace에는 이미 다음이 있다.
- source HWP
- normalized artifact
- render HTML/CSS
- payload/mapping artifact
- verification report
- regression summary
- `.omx/plans/` 문서들

즉, 이 skill은 “아무 것도 없는 repo”가 아니라,
**이미 진행 중인 pipeline workspace를 계속 운영하고 발전시키는 용도**로 쓰는 것이 가장 효과적이다.

---

## What the Skill Does
이 skill은 직접 거대한 렌더러 전체를 대신 구현하는 게 아니라,
다음 흐름을 안정적으로 반복 가능하게 만든다.

1. workspace 상태 점검
2. baseline / extract / render / field / verify 상태 판별
3. direct / subagent / team 중 적절한 실행 모드 선택
4. 기존 artifact 재사용
5. 필요한 lane만 rerun
6. PASS / FAIL / BLOCKED 기준으로 최종 판정

즉, 이 skill은 **execution protocol + operating system** 에 가깝다.

---

## When to Use This Skill
다음 상황이면 이 skill을 쓰는 게 맞다.
- HWP를 Editable HTML로 만들고 싶다
- 기존 pipeline 상태를 이어서 계속 작업하고 싶다
- verification report 기준으로 blocker를 해소하고 싶다
- team lane 재실행 범위를 줄이고 싶다
- 새 세션에서도 같은 운영 플로우를 재현하고 싶다

---

## How to Trigger the Skill in a New Session
새 세션에서 prompt로 skill을 불러오는 가장 좋은 방법:

### Example 1
```text
Use the hwp-editable-html-pipeline skill for /Users/tykim/Documents/docs2html-gpt and continue from the latest artifacts.
```

### Example 2
```text
$hwp-editable-html-pipeline continue the docs2html-gpt HWP editable HTML pipeline from the current verification status.
```

### Example 3
```text
Use the hwp-editable-html-pipeline skill and tell me whether this workspace is PASS, FAIL, or BLOCKED.
```

핵심은:
- skill 이름을 명시하고
- workspace 경로를 주고
- “latest artifacts를 이어서” 라고 말하는 것

---

## Shell-first Normal Flow
새 세션에서 가장 먼저 하는 명령은 아래 순서가 표준이다.

```bash
cd /Users/tykim/Documents/docs2html-gpt
python3 ~/.codex/skills/hwp-editable-html-pipeline/scripts/check_workspace.py
python3 ~/.codex/skills/hwp-editable-html-pipeline/scripts/run_verify_sample.py
python3 ~/.codex/skills/hwp-editable-html-pipeline/scripts/run_extract_sample.py
python3 ~/.codex/skills/hwp-editable-html-pipeline/scripts/run_render_sample.py
```

### Why this order?
1. `check_workspace.py`
   - 필수 경로/파일 존재 여부를 먼저 점검
2. `run_verify_sample.py`
   - 지금이 PASS인지 BLOCKED인지 먼저 본다
3. `run_extract_sample.py`
   - normalized artifact 상태 확인
4. `run_render_sample.py`
   - HTML/CSS 및 render manifest 상태 확인

즉 **verify → extract → render** 순서로 보면 “무엇이 부족한지”가 빠르게 드러난다.

---

## How to Read the Current State

### If verify says PASS
의미:
- 현재 pipeline은 최종 기준을 통과함
- rerun 필요 없음
- cleanup 또는 release handoff만 하면 됨

### If verify says FAIL
의미:
- evidence는 존재하지만 threshold를 못 맞춤
- 수정이 필요함
- 특정 lane 재실행 필요

### If verify says BLOCKED
의미:
- prerequisite 또는 승인되지 않은 입력이 부족함
- skill이 억지로 PASS하지 않고 blocker를 유지하는 상태
- 보통 W1/W4/W5 관련 blocker가 많음

---

## Choosing Direct vs SubAgent vs Team

### Use direct mode when
- 리포트 한 개만 읽으면 됨
- artifact 상태만 확인하면 됨
- 아주 작은 수정/문서 보정만 필요함

예:
- verification report 해석
- render output path 확인
- blocker 요약

### Use subagent mode when
- 하나의 lane만 다시 돌리면 됨
- 나머지 pipeline은 이미 안정적임

예:
- W3만 다시 돌려 HTML/CSS 생성
- W4만 다시 돌려 authoritative mapping 확정
- W5만 다시 돌려 verification 재생성

### Use team mode when
- 3개 이상 lane이 얽혀 있음
- baseline / extract / render / field / verify 중 여러 단계가 동시에 바뀌어야 함
- partial artifact는 있지만 blocker가 상호 의존적임

예:
- page-count mismatch + render diff + mapping provisional + final verification이 같이 얽힌 경우

---

## Team Mode: How to Use It
### Print the standard follow-up launch command
```bash
python3 ~/.codex/skills/hwp-editable-html-pipeline/scripts/launch_team.py --follow-up
```

### Actually run it
```bash
python3 ~/.codex/skills/hwp-editable-html-pipeline/scripts/launch_team.py --follow-up --exec
```

### Current launch policy
- worker model: `gpt-5.4`
- worker reasoning: `xhigh`
- mode: `omx team ralph`

### Monitor the team
```bash
omx team status <team-name>
omx team await <team-name> --timeout-ms 30000 --json
```

### If a stale team already exists
```bash
omx team shutdown <team-name> --ralph
# if needed
omx team shutdown <team-name> --force --ralph
```

---

## Rerun Decision Table

### Case A — normalized JSON missing
다음 액션:
- W2 rerun
- extract helper 강화 필요 가능성 있음

### Case B — HTML missing
다음 액션:
- W3 rerun
- render helper 또는 render lane 실행

### Case C — HTML exists but verification is BLOCKED
다음 액션:
- W4 authoritative binding / payload 확정
- W5 verification rerun
- 필요 시 W3 diff tooling 보강

### Case D — HTML exists and verification is PASS
다음 액션:
- pipeline complete
- cleanup / shutdown / release handoff

---

## Canonical Success Check
정상적으로 끝났는지 보려면 아래를 확인한다.

### 1. HTML exists
- `artifacts/render/sample/index.html`
- `artifacts/render/sample/styles.css`

### 2. Verification report exists
- `artifacts/reports/verification-report.sample.json`

### 3. Regression summary exists
- `artifacts/reports/regression-summary.md`

### 4. Final status is explicit
```bash
python3 ~/.codex/skills/hwp-editable-html-pipeline/scripts/run_verify_sample.py --strict
```

해석:
- exit 0 → PASS
- non-zero → 아직 PASS 아님

---

## How to Inspect the Skill Itself
skill을 개선하거나 디버그할 땐 아래를 본다.

### Core files
- `~/.codex/skills/hwp-editable-html-pipeline/SKILL.md`
- `~/.codex/skills/hwp-editable-html-pipeline/references/lane-contracts.md`
- `~/.codex/skills/hwp-editable-html-pipeline/references/verification-gates.md`
- `~/.codex/skills/hwp-editable-html-pipeline/references/rerun-playbook.md`

### Helper scripts
- `check_workspace.py`
- `launch_team.py`
- `summarize_blockers.py`
- `run_extract_sample.py`
- `run_render_sample.py`
- `run_verify_sample.py`

---

## How to Upgrade the Skill Gradually
이 skill은 한 번에 완성되는 게 아니라, 실제 작업을 할수록 업그레이드되는 구조다.

### Good upgrade loop
1. 실제 작업 중 반복되는 문제 발견
2. 먼저 문서/plan으로 원인과 규칙 정리
3. reference에 규칙 추가
4. 반복되는 수작업은 script로 흡수
5. 다음 세션에서 같은 skill로 재사용

### Example
- “verification report를 매번 수동으로 읽는다”
  → `summarize_blockers.py` 추가
- “HTML/CSS 있는지, binding 몇 개인지 매번 눈으로 센다”
  → `run_render_sample.py` 강화
- “PASS/FAIL/BLOCKED를 수동으로 해석한다”
  → `run_verify_sample.py --strict` 강화

즉, skill은 **문서 → stub → non-stub → deterministic helper** 순으로 강해진다.

---

## Best Practice for New Sessions
새 세션에서는 항상 아래 mindset로 시작하는 게 좋다.

1. “새로 만들기”보다 “현재 artifact 재사용”을 먼저 본다.
2. verification report를 먼저 읽는다.
3. 필요한 lane만 다시 돌린다.
4. PASS가 아니면 왜 아닌지 문서/리포트에 남긴다.
5. 반복되는 수작업이 보이면 skill로 흡수할 후보로 본다.

---

## Recommended First 5 Commands in Every Fresh Session
```bash
cd /Users/tykim/Documents/docs2html-gpt
python3 ~/.codex/skills/hwp-editable-html-pipeline/scripts/check_workspace.py
python3 ~/.codex/skills/hwp-editable-html-pipeline/scripts/run_verify_sample.py
python3 ~/.codex/skills/hwp-editable-html-pipeline/scripts/run_extract_sample.py
python3 ~/.codex/skills/hwp-editable-html-pipeline/scripts/run_render_sample.py
```

이 5개만 해도 거의 항상 아래가 드러난다.
- 지금 pipeline이 어디까지 됐는지
- rerun이 필요한지
- 어떤 lane이 다음 책임자인지

---

## Summary
이 skill은 다음을 위한 도구다.
- 새 세션에서도 같은 플로우 재현
- partial artifact 재사용
- 필요한 lane만 rerun
- PASS / FAIL / BLOCKED 명확화
- 작업할수록 skill 자체도 점진적으로 업그레이드

즉, 이 skill을 잘 쓰면 workspace 운영 방식이 세션마다 흔들리지 않고 축적된다.
