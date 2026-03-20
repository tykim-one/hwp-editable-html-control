#!/usr/bin/env zsh
set -euo pipefail

BASE_DIR="/Users/tykim/Documents"
OFFICIAL_LAUNCHER="/Users/tykim/Documents/hwp-editable-html-control/scripts/start_official_subagents.sh"
SKILL_HOME="$HOME/.codex/skills/hwp-editable-html-pipeline/scripts"
PROJECT_NAME=""
SOURCE=""
MODE="prompt"
POST_CHECKS="1"

usage() {
  cat <<'USAGE'
Usage:
  ./scripts/run_pipeline.sh [project-name] [--source /path/to/file.hwp] [--mode prompt|team|team-exec] [--no-post-checks]

Behavior:
  - If project-name is omitted, a timestamped one is generated automatically.
  - If --source is omitted, the script tries to auto-detect a suitable HWP under /Users/tykim/Documents.
  - Uses the official Codex subagents starter by default.
  - In prompt mode, after scaffolding it also runs the standard first-check commands unless --no-post-checks is used.
USAGE
}

choose_source() {
  if [[ -n "$SOURCE" ]]; then
    printf '%s\n' "$SOURCE"
    return 0
  fi

  local candidates=()
  [[ -f "/Users/tykim/Documents/docs2html-gpt/260121 일일 주요경제지표 (1).hwp" ]] && candidates+=("/Users/tykim/Documents/docs2html-gpt/260121 일일 주요경제지표 (1).hwp")
  [[ -f "/Users/tykim/Documents/docs2html/260121 일일 주요경제지표 (1).hwp" ]] && candidates+=("/Users/tykim/Documents/docs2html/260121 일일 주요경제지표 (1).hwp")

  if [[ ${#candidates[@]} -eq 0 ]]; then
    local found
    found=$(find "$BASE_DIR" -maxdepth 2 -type f -name '*.hwp' | sort | head -n 1)
    if [[ -n "$found" ]]; then
      candidates+=("$found")
    fi
  fi

  if [[ ${#candidates[@]} -eq 0 ]]; then
    echo ""
    return 1
  fi

  printf '%s\n' "${candidates[1]}"
}

run_post_checks() {
  local project_path="$1"
  echo
  echo "[POST-BOOTSTRAP CHECKS]"
  echo "Project: $project_path"
  cd "$project_path"

  echo
  echo "--- check_workspace.py ---"
  python3 "$SKILL_HOME/check_workspace.py" || true

  echo
  echo "--- run_verify_sample.py ---"
  python3 "$SKILL_HOME/run_verify_sample.py" || true

  echo
  echo "--- run_extract_sample.py ---"
  python3 "$SKILL_HOME/run_extract_sample.py" || true

  echo
  echo "--- run_render_sample.py ---"
  python3 "$SKILL_HOME/run_render_sample.py" || true

  echo
  echo "[NEXT]"
  echo "- Start Prompt has already been printed above."
  echo "- In a Codex session, continue subagent-first from this project using repo_explorer -> w2_extractor -> w3_renderer -> w4_binding -> w5_verifier."
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --help|-h)
      usage
      exit 0
      ;;
    --source)
      SOURCE="$2"
      shift 2
      ;;
    --mode)
      MODE="$2"
      shift 2
      ;;
    --no-post-checks)
      POST_CHECKS="0"
      shift
      ;;
    --*)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 1
      ;;
    *)
      if [[ -z "$PROJECT_NAME" ]]; then
        PROJECT_NAME="$1"
      else
        echo "Unexpected argument: $1" >&2
        usage >&2
        exit 1
      fi
      shift
      ;;
  esac
done

if [[ -z "$PROJECT_NAME" ]]; then
  PROJECT_NAME="hwp-pipeline-$(date +%Y%m%d-%H%M%S)"
fi

AUTO_SOURCE="$(choose_source || true)"
if [[ -z "$AUTO_SOURCE" ]]; then
  echo "No HWP source file could be auto-detected under $BASE_DIR. Pass --source explicitly." >&2
  exit 1
fi

if [[ ! -f "$OFFICIAL_LAUNCHER" ]]; then
  echo "Missing launcher: $OFFICIAL_LAUNCHER" >&2
  exit 1
fi

PROJECT_PATH="$BASE_DIR/$PROJECT_NAME"

echo "Using source: $AUTO_SOURCE" >&2
echo "Project name: $PROJECT_NAME" >&2
OUTPUT="$($OFFICIAL_LAUNCHER "$PROJECT_NAME" --source "$AUTO_SOURCE" --mode "$MODE")"
printf '%s\n' "$OUTPUT"

if [[ "$MODE" == "prompt" && "$POST_CHECKS" == "1" ]]; then
  run_post_checks "$PROJECT_PATH"
fi
