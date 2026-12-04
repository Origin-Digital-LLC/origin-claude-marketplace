# workflow

A global harness for Claude Code. When you install this plugin, every session in every project loads the workflow rules. You do not run an install script. You do not edit the project `CLAUDE.md`.

This plugin replaces the old brainstorm, build, feature, implement, fix, and workflow-run pipeline.

## Install

```bash
/plugin install workflow@origin-claude-marketplace
```

## What loads automatically

A `SessionStart` hook runs `hooks/session-start.sh`. The script prints `WORKFLOW.md` into the session context. It runs on `startup`, `resume`, `clear`, and `compact`. The script replaces `${CLAUDE_PLUGIN_ROOT}` in the text with the real plugin path. The script also lists the available playbooks, with their paths. The orchestrator can then read the rules, patterns, and playbooks on demand.

Project facts (commands, stack, layout) stay in the project `CLAUDE.md` and `.claude/rules/`.

## The loop

One ticket is one branch is one PR.

1. Pick up the ticket.
2. Branch.
3. Plan with `/workflow:ms-plan`. The human approves the plan.
4. Ask the human only when a wrong guess costs real rework.
5. Implement with `workflow:developer` subagents.
6. Test with the project check command.
7. Fix the root cause of each failure.
8. Review yourself with `/simplify`. Update the living docs.
9. Create the PR.
10. Fix CI.
11. Start a fresh review with `workflow:reviewer` and `/workflow:pr-review`.
12. Hand off to the human.
13. Work the human feedback with `/workflow:fetch-pr-review`.

The human merges. The orchestrator never merges.

## Contents

| Type | Name | Purpose |
| --- | --- | --- |
| Agent | `workflow:developer` | Implements, debugs, and tests code from a brief. Runs on Sonnet. |
| Agent | `workflow:devops` | Starts and stops the app locally. Checks ports first. Reads CI state. Never deploys. Runs on Sonnet. |
| Agent | `workflow:reviewer` | Reviews a PR in a fresh context. Runs on Opus. |
| Skill | `/workflow:ms-plan` | Presents a plan in chat for approval before any change. |
| Skill | `/workflow:pr-review` | Reviews a PR in seven dimensions and returns ranked findings. |
| Skill | `/workflow:fetch-pr-review` | Fetches unresolved review threads on your PR and works through them. |
| Rule | `rules/writing.md` | STE for replies. No AI writing patterns elsewhere. |
| Rule | `rules/ui.md` | UI quality, states, and definition of done. |
| Pattern | `patterns/auth-msal-entra.md` | Sign-in with MSAL and Entra ID. |
| Pattern | `patterns/github-vars-iac.md` | GitHub variables, secrets, deploys, and Bicep. |
| Playbooks | `playbooks/` | A template and a README for playbooks. Put local playbooks in `~/.claude/workflow/playbooks/`. |

## Playbooks

A playbook is a step-by-step guide for one recurring environment or operation that is specific to a client or setup. Keep client playbooks outside the plugin, in `~/.claude/workflow/playbooks/`. The session start hook lists them with the playbooks in the plugin.

To use a different directory, set the `WORKFLOW_PLAYBOOKS_DIR` environment variable.

```bash
mkdir -p ~/.claude/workflow/playbooks && cp my-playbook.md ~/.claude/workflow/playbooks/
```

To start a new playbook, copy `playbooks/_template.md`. See `playbooks/README.md` for the file rules.

## Dependencies

Both plugins install automatically with `workflow`:

- `avoid-ai-writing`. This marketplace lists it from `conorbronsdon/avoid-ai-writing` (MIT license). It is pinned to one commit. To update it, change the `sha` in `.claude-plugin/marketplace.json`.
- `frontend-design` from the `claude-plugins-official` marketplace. Claude Code adds that marketplace by default. If it is missing, run this command once:

```bash
/plugin marketplace add anthropics/claude-plugins-official
```

## Recommended model

The orchestrator must run on the latest Opus. A plugin cannot set the session model. Run `/model opus`, or set `"model": "opus"` in your settings.

## Requirements

- `gh` CLI, authenticated.
