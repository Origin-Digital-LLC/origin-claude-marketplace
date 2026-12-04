#!/usr/bin/env bash
# Print WORKFLOW.md to stdout. Claude Code adds this output to the session context.
# Claude Code does not expand ${CLAUDE_PLUGIN_ROOT} in hook output, so this script does it.
set -euo pipefail

root="${CLAUDE_PLUGIN_ROOT:-}"
if [ -z "$root" ]; then
  root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
fi

printf 'Workflow plugin root: %s. Paths in the workflow files that start with rules/, patterns/, playbooks/, or agents/ are relative to this root.\n\n' "$root"

while IFS= read -r line || [ -n "$line" ]; do
  printf '%s\n' "${line//'${CLAUDE_PLUGIN_ROOT}'/$root}"
done < "$root/WORKFLOW.md"

shopt -s nullglob
local_dir="${WORKFLOW_PLAYBOOKS_DIR:-$HOME/.claude/workflow/playbooks}"
rows=()
for file in "$root"/playbooks/*.md "$local_dir"/*.md; do
  name="$(basename "$file")"
  if [ "$name" = "README.md" ] || [[ "$name" == _* ]]; then
    continue
  fi
  title=""
  while IFS= read -r line || [ -n "$line" ]; do
    if [[ "$line" == "# "* ]]; then
      title="${line#\# }"
      title="${title#Playbook: }"
      break
    fi
  done < "$file"
  rows+=("| ${title:-$name} | $file |")
done

printf '\n## Playbooks\n\n'
if [ "${#rows[@]}" -eq 0 ]; then
  printf 'No playbooks are installed. See %s/playbooks/README.md.\n' "$root"
else
  printf 'Read a playbook only when the task touches its scope.\n\n'
  printf '| Playbook | File |\n| --- | --- |\n'
  printf '%s\n' "${rows[@]}" | sort
fi
