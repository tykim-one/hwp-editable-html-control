#!/usr/bin/env zsh
set -euo pipefail
cat <<'EOF'
HWP Editable HTML Control

Legacy starter:
  ./scripts/start_legacy.sh <project-name> --source /path/to/file.hwp

Official Codex subagents starter:
  ./scripts/start_official_subagents.sh <project-name> --source /path/to/file.hwp

Main docs:
  ./docs/variants.md
  ./docs/session-usage-legacy.md
  ./docs/session-usage-official-subagents.md
EOF
