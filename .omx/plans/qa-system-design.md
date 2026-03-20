# HWP Editable HTML QA System Design (2026-03-18)

## Goal
원본 HWP와 생성된 Editable HTML 사이의 싱크를 높이기 위해,
사용자가 매번 직접 스크린샷을 보고 지적하지 않아도 되는 **자동 QA + source-aware QA 체계**를 정의한다.

이 QA 체계의 목적은 다음 두 가지다.
1. 원본에 없는 UI 이상 현상을 자동 탐지
2. 템플릿별 원본 UI 규칙을 반영하여 fidelity를 높임

## Current Repo-grounded Context
현재 `/Users/tykim/Documents/docs2html-gpt` 에는 이미 아래가 존재한다.
- source HWP: `260121 일일 주요경제지표 (1).hwp`
- normalized artifact: `artifacts/normalized/sample.normalized.json`
- rendered HTML/CSS:
  - `artifacts/render/sample/index.html`
  - `artifacts/render/sample/index.injected.html`
  - `artifacts/render/sample/styles.css`
- payload/mapping artifacts:
  - `artifacts/payload/sample.mapping.json`
  - `artifacts/payload/sample.html-binding.json`
  - `artifacts/payload/sample.backend-payload.example.json`
- verification artifacts:
  - `artifacts/reports/verification-report.sample.json`
  - `artifacts/reports/regression-summary.md`

현재 관찰된 주요 문제는 다음과 같다.
- 원본에 없는 `line-through` 취소선이 렌더 CSS에 남아 있음
- 수정 가능한 HTML 영역을 감싸는 wrapper / editable root가 과도함
- 테이블 폭과 노란 타이틀 영역 폭이 source-aware 규칙으로 정렬되지 않음
- 최종 fidelity gate는 아직 visual/key-region/geometry 기준으로 닫히지 않음

## QA Philosophy
이 프로젝트의 QA는 “모든 템플릿이 같은 UI 규칙을 따라야 한다”가 아니라,
**각 템플릿이 원본의 UI를 최대한 유지하는지**를 보는 방식이어야 한다.

따라서 QA는 아래 두 축으로 나뉜다.
1. **Global hard rules** — 어떤 템플릿에서도 허용하면 안 되는 이상 현상
2. **Template-specific rules** — 특정 템플릿의 원본 UI에만 적용되는 정렬/폭/구조 규칙

## QA Architecture

### Layer A — Structural QA (DOM/CSS static inspection)
HTML/CSS만 보고 자동 탐지하는 규칙.

목적:
- source에 없는 decoration 제거
- wrapper 과다 여부 감지
- editable 범위 과도 여부 감지

대표 규칙:
- `text-decoration: line-through` 존재 시 FAIL
- `.Page[contenteditable="true"]` 같은 문서 루트 editable 시 FAIL
- source 미승인 `.doc-field` wrapper가 layout box를 새로 만들면 FAIL
- data-field 수 / row-array 수 / contenteditable 수가 기대치와 크게 다르면 WARN/FAIL

추천 스크립트:
- `~/.codex/skills/hwp-editable-html-pipeline/scripts/run_structural_qa.py`

출력 파일:
- `artifacts/reports/structural-qa.sample.json`
- optional `artifacts/reports/structural-qa.sample.md`

### Layer B — Template-aware Layout QA
원본 템플릿 메타데이터를 기반으로 특정 영역의 폭/정렬/구조를 검사한다.

목적:
- “노란 타이틀 바와 표 폭이 같아야 한다” 같은 규칙 반영
- 섹션별 정렬 일관성 강제

대표 규칙:
- `section.stock.header.width == section.stock.table.width`
- `section.fx.header.width == section.fx.table.width`
- `section.rates.header.width == section.rates.table.width`
- `appendix.title.width == appendix.table.width`
- baseline page count와 render page count 일치

추천 스크립트:
- `~/.codex/skills/hwp-editable-html-pipeline/scripts/run_layout_qa.py`

출력 파일:
- `artifacts/reports/layout-qa.sample.json`

### Layer C — Visual QA
스크린샷/이미지 비교 기반 QA.

목적:
- 사람 눈에 띄는 mismatch를 자동/반자동 탐지
- hotspot 중심의 diff 기준 제공

대표 규칙:
- 전체 visual diff
- key-region diff
- geometry drift hotspot
- strike-through / wrapper / border anomaly 시각 확인

추천 스크립트:
- `~/.codex/skills/hwp-editable-html-pipeline/scripts/run_visual_qa.py`

출력 파일:
- `artifacts/reports/visual-qa.sample.json`
- optional `artifacts/diff/` screenshot artifacts

### Layer D — Injection QA
payload injection 후 레이아웃과 binding의 안정성을 점검한다.

목적:
- data-field binding 실제 사용성 검증
- injection 후 layout break 방지

대표 규칙:
- field completeness
- payload binding success
- overflow / clipping / wrap policy 위반
- row-array hydration success
- post-injection layout stability

추천 스크립트:
- `~/.codex/skills/hwp-editable-html-pipeline/scripts/run_injection_qa.py`

출력 파일:
- `artifacts/reports/injection-qa.sample.json`
- `artifacts/reports/sample-payload-injection-report.json` (existing reuse 가능)

## Global Hard Rules (all templates)
다음은 모든 템플릿에서 기본적으로 금지.

### FAIL rules
1. `text-decoration: line-through` or equivalent strike-through present without explicit source approval
2. document root (`body`, `.Page`, page wrapper) marked `contenteditable="true"`
3. render output missing but pipeline claims editable HTML ready
4. verification report claims PASS without actual render or diff evidence
5. injected layout break beyond allowed overflow policy

### WARN rules
1. `doc-field` wrappers too numerous or visually intrusive
2. nested inline wrapper depth exceeds expected threshold
3. baseline/source page-count mismatch persists
4. excessive inline widths that prevent source-aware normalization

## Template-specific Rule Schema
추천 파일:
- `artifacts/qa/template-rules.sample.json`

예시:
```json
{
  "templateId": "daily-economic-indicators-sample",
  "globalRules": {
    "forbidLineThrough": true,
    "forbidRootContentEditable": true,
    "maxVisibleWrapperDepth": 1
  },
  "layoutRules": [
    {
      "id": "stock-header-table-width-match",
      "type": "width_match",
      "targetA": "section.stock.header",
      "targetB": "section.stock.table",
      "tolerancePx": 2
    },
    {
      "id": "fx-header-table-width-match",
      "type": "width_match",
      "targetA": "section.fx.header",
      "targetB": "section.fx.table",
      "tolerancePx": 2
    },
    {
      "id": "rates-header-table-width-match",
      "type": "width_match",
      "targetA": "section.rates.header",
      "targetB": "section.rates.table",
      "tolerancePx": 2
    }
  ],
  "visualRegions": [
    {
      "id": "stock-summary-band",
      "page": 1,
      "x": 20,
      "y": 110,
      "width": 760,
      "height": 70
    }
  ]
}
```

## Integration with Existing Skill
기존 skill `~/.codex/skills/hwp-editable-html-pipeline/` 에 아래를 추가하는 방향을 권장한다.

### references/
- `references/qa-rules.md`
- `references/template-rule-schema.md`

### scripts/
- `run_structural_qa.py`
- `run_layout_qa.py`
- `run_visual_qa.py`
- `run_injection_qa.py`

### verify integration
`run_verify_sample.py` 가 최종적으로 아래 입력을 읽어 PASS/FAIL/BLOCKED를 계산한다.
- structural QA report
- layout QA report
- visual QA report
- injection QA report
- existing extraction/render artifacts

## Initial Rule Set for the Current Sample
이 샘플에 당장 적용해야 할 규칙:

### Structural
- `line-through` 금지
- root contenteditable 금지
- visible wrapper 최소화

### Layout
- stock title band width == stock main table width
- fx title band width == fx main table width
- rates title band width == rates main table width
- commodities title band width == commodities main table width
- appendix title band width == appendix first appendix table width

### Injection
- payload injection 후 `index.injected.html` 생성
- field completeness 100%
- no layout break in key sections

## Final Status Policy
### PASS
- structural hard-fail 0
- template-specific layout rule fail 0
- visual/key-region/geometry thresholds all pass
- payload injection stable

### FAIL
- evidence exists and measured output misses agreed thresholds

### BLOCKED
- missing baseline approval
- missing diff artifacts
- missing authoritative payload/binding
- missing font whitelist/log

## Recommended Build Order
1. `template-rules.sample.json` 정의
2. `run_structural_qa.py`
3. `run_layout_qa.py`
4. `run_injection_qa.py`
5. `run_visual_qa.py`
6. `run_verify_sample.py` 에 QA reports 통합

## Acceptance Criteria
- 사용자가 직접 지적하지 않아도 strike-through, root editable, width mismatch 같은 문제를 먼저 탐지할 수 있어야 함
- 템플릿별 source-aware 규칙이 artifact 기반으로 저장되어야 함
- 최종 verification 이 QA 레이어들을 읽어 PASS/FAIL/BLOCKED 를 계산할 수 있어야 함

## Definition of Done
- 이 QA 체계가 문서로 고정되고
- current sample에 필요한 규칙이 정의되며
- follow-up pipeline run에서 structural/layout/visual/injection QA를 생성하는 lane이 명확해지고
- 이후 사용자는 “최종 품질 감리” 역할로만 개입하면 되는 상태.
