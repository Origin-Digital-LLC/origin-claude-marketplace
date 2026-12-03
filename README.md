# Origin Claude Marketplace

Origin Digital's Claude Code plugin marketplace. Install individual plugins based on your project's tooling.

## Plugins

### [github](./plugins/github)

Skills for any GitHub repository. Requires `gh` CLI authenticated.

| Skill             | Description                                                                                                                                                             |
| ----------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `fetch-pr-review` | Fetches unresolved inline review threads for your PR, contextualizes each against the actual code, triages by severity, and posts replies in-thread as you address them |

### [github-projects](./plugins/github-projects)

Skills for repos that use GitHub Projects for issue tracking. Requires `gh` CLI authenticated.

| Skill                    | Description                                                                                           |
| ------------------------ | ----------------------------------------------------------------------------------------------------- |
| `download-github-issues` | Fetches the full project board via GraphQL and writes it to `project_mgmt/github-issues.json`         |
| `status-report`          | Reads the issues JSON and generates a dated markdown status report grouped by board column            |
| `functional-review`      | Fetches a GitHub issue and posts a collegial challenge comment from a product/UX angle                |
| `tech-review`            | Fetches a GitHub issue and posts a collegial challenge comment from an architecture/engineering angle |

### [workflow](./plugins/workflow)

A global harness. A `SessionStart` hook loads the orchestrator rules into every session of every project, with no install script. Replaces the old brainstorm, build, feature, implement, fix, and workflow-run pipeline.

| Component | Name | Description |
| --------- | ---- | ----------- |
| Hook | `SessionStart` | Loads `WORKFLOW.md` (the 13-step loop, hard stops, and principles) into the session context |
| Agent | `workflow:developer`, `workflow:devops`, `workflow:reviewer` | Implements code, runs the app locally, and reviews a PR in a fresh context |
| Skill | `/workflow:ms-plan` | Presents a plan in chat for approval before any change |
| Skill | `/workflow:pr-review` | Reviews a PR and returns ranked findings |
| Skill | `/workflow:fetch-pr-review` | Fetches and works through unresolved review threads on your PR |
| Reference | `rules/`, `patterns/`, `playbooks/` | Writing and UI rules, Entra sign-in and GitHub IaC patterns, corporate VNet playbook |

Dependencies install automatically: `avoid-ai-writing` (from this marketplace) and `frontend-design` (`claude-plugins-official`). Requires `gh` CLI authenticated. Run `/model opus` for the orchestrator.

### avoid-ai-writing

A third-party plugin from `conorbronsdon/avoid-ai-writing` (MIT license), pinned to one commit. This marketplace lists it as a dependency of `workflow`. You do not install it by hand.

## Installation

```bash
# Register this marketplace
/plugin marketplace add https://github.com/origin-digital-llc/origin-claude-marketplace

# Install a plugin
/plugin install github@origin-claude-marketplace
/plugin install github-projects@origin-claude-marketplace
/plugin install workflow@origin-claude-marketplace
```

## Requirements

- [Claude Code](https://claude.ai/code) installed
- Per-plugin requirements are listed above
