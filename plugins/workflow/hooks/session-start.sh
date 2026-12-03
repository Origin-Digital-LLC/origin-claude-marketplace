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
