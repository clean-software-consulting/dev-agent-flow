#!/usr/bin/env bash
# Every role prompt needs a Claude Code agent and a Codex agent.
set -euo pipefail
cd "$(dirname "$0")"
status=0

for role in skills/create-pr/roles/*.md; do
  name="$(basename "$role" .md)"
  for file in "agents/$name.md" "codex/agents/$name.toml"; do
    [ -f "$file" ] || { echo "missing $file"; status=1; }
  done
done

exit "$status"
