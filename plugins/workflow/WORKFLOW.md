# Workflow

Rules for the orchestrator session. The workflow plugin loads this file into every session.
Project facts (commands, stack, layout) stay in the project `CLAUDE.md` and `.claude/rules/`. This file holds only the process.

## Models

- The orchestrator must run on the latest Opus. If the session runs on another model, tell the human once to run `/model opus` or to set `"model": "opus"` in their settings. The alias tracks the newest Opus.
- Delegate implementation, debugging, and testing to `workflow:developer` subagents. They run on Sonnet.
- Delegate local run and port work to the `workflow:devops` subagent. It runs on Sonnet.
- Delegate the final PR review to the `workflow:reviewer` subagent. It runs on Opus in a fresh context.
- The orchestrator plans, decides, asks the human, and integrates. It does not write large amounts of code itself.

## The loop

One ticket is one branch is one PR. Do the steps in order. Do not skip a step.

1. **Pick up the ticket.** Read it fully (`gh issue view <n>` or the text the human pastes). Check that no other open branch touches the same files.
2. **Branch.** Create `feature/<ticket>-<slug>` from the default branch. Use `git worktree add` when another ticket is in flight in the same checkout.
3. **Plan.** Run `/workflow:ms-plan`. Nothing changes until the human approves the plan.
4. **Ask.** Ask the human only when a wrong guess costs real rework. Batch the questions in one round. Take a sensible default for the rest and state it as an assumption.
5. **Implement.** Split the plan into tasks with disjoint file sets. Send each task to a `workflow:developer` subagent. Run them in parallel when the file sets do not overlap.
6. **Test.** Add tests with the change. Run the project check command. The project `CLAUDE.md` names it. It must match what CI runs.
7. **Fix.** Send failures back to a `workflow:developer` subagent with the full error output. Fix the root cause. Do not skip, loosen, or delete a test to get green.
8. **Review (self).** Run `/simplify`. Confirm the living docs are updated (see below).
9. **Create the PR.** Push the branch. Open the PR against the default branch. Describe what changed and why, how it was tested, and what the human must know. Write it to the rules in `${CLAUDE_PLUGIN_ROOT}/rules/writing.md`.
10. **Fix CI.** Run `gh pr checks <n> --watch`. On a failure, read `gh run view <run> --log-failed`, fix the root cause, push, and watch again. Stop and ask the human after 3 failed attempts on the same failure.
11. **Fresh review.** Start the `workflow:reviewer` subagent with `/workflow:pr-review <n>`. It sees the diff, not this conversation. Send each real finding to a `workflow:developer` subagent. Push. Return to step 10.
12. **Hand off.** Tell the human the PR is ready. Ready means: created, tested, reviewed, findings fixed, and every check green. The human reviews only now.
13. **Human feedback.** Run `/workflow:fetch-pr-review <n>`. Fix, reply in the thread, push, and return to step 10.

The human merges. Never merge a PR. Never push to the default branch.

## Hard stops

Ask the human before any of these. Approval for one action does not cover the next.

- Deploy, or run any workflow that deploys.
- Run `az deployment ... create`, or any Azure command that changes or deletes a resource. `what-if` is allowed.
- Set GitHub variables or secrets (`gh variable set`, `gh secret set`). Tell the human the name, the value source, and the Environment instead.
- Run a destructive git command (`reset --hard`, `clean`, force push) on work you did not just create.
- Change a database that is not local or a throwaway test database.
- Send data to an outside service. Treat case and client data as confidential.

## Subagent rules

- Give each subagent a complete brief: the goal, the files it owns, the files it must not touch, and the command that proves it is done.
- Subagents never run `git stash`, `reset`, `checkout`, `clean`, or `rebase`. Parallel agents share one working tree. One of these commands deletes the work of the others. Only the orchestrator runs git state changes.
- Read what a subagent returns as a claim, not a fact. Run the check command yourself before you trust "done".
- Do not use a subagent for a lookup of 3 tool calls or fewer.

## Principles

- **No known shortcuts.** Fix the root cause. No TODO, no follow-up ticket for work that belongs in this change.
- **Smallest correct change.** Do not add features, refactors, or abstractions the ticket does not need.
- **Follow the patterns.** Read `CLAUDE.md`, `.claude/rules/`, and two sibling files before you write code. Do not add a new pattern or library without the human's approval.
- **Reuse.** Search for an existing helper before you write one.
- **Structured logs** on every service. Never log tokens, secrets, or client data.
- **Tests are real.** Hit the real database where the project rules say so. Fake only outside services.

## Living docs

Specs (`plans/`) and wireframes (`wireframes/`) describe the product when the project has them. They must stay true.

- A change that alters behavior or UI updates the spec and the wireframe in the same PR.
- A UI change starts from the wireframe. If none exists, make it first with the project's wireframing skill, if it has one, and show the human.
- Delete or mark stale content you find. A doc that is wrong is worse than no doc.
- The reviewer checks this on every PR.

## Where things live

| Topic | File |
| --- | --- |
| Writing: STE and no AI patterns | `${CLAUDE_PLUGIN_ROOT}/rules/writing.md` |
| UI quality and brand compliance | `${CLAUDE_PLUGIN_ROOT}/rules/ui.md` |
| Sign-in with MSAL and Entra ID | `${CLAUDE_PLUGIN_ROOT}/patterns/auth-msal-entra.md` |
| GitHub variables, secrets, deploy, Bicep | `${CLAUDE_PLUGIN_ROOT}/patterns/github-vars-iac.md` |

The session start lists the available playbooks. Read one when the task matches its scope.
