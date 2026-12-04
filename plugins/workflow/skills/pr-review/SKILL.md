---
name: pr-review
description: Review a pull request in fresh context for database performance, security, code duplication, pattern following, edge cases, AI writing patterns, and best practices. Returns ranked findings. Does not edit or comment.
argument-hint: PR number (optional, detected from current branch if omitted)
---

# PR Review

Review the PR as a skeptical senior engineer who has not seen it before. Run this in a fresh context: as the `reviewer` subagent, or after `/clear`.

## Setup

1. Resolve the PR number from `$ARGUMENTS`, or run `gh pr view --json number -q .number`.
2. Read the description and the diff: `gh pr view <n>` and `gh pr diff <n>`.
3. Read `CLAUDE.md` and each `.claude/rules/` file that matches the changed paths.
4. For every changed file, read enough of the whole file to understand the change. Do not review from the diff alone.
5. Check CI: `gh pr checks <n>`. A failing check is a finding.

## Dimensions

Go through each one. Say "no findings" when a dimension is clean.

**1. Database performance**
- A query in a loop (N+1). Fetch in one query instead.
- A query with no limit or paging on a table that grows.
- A filter or join column with no index. A function on an indexed column in a WHERE clause.
- A long transaction, a lock held across a network call, or a write that does not commit.
- A migration that locks a large table, or that fails on existing data.
- A SQL string built from input. Use bound parameters.

**2. Security**
- A route with no authentication, or with a role check that is missing or too weak.
- A read or write that does not check that the caller owns the record (data from another user or client).
- Input that is not validated. Injection of SQL, paths, or commands.
- A secret, token, or client data in a log, a response, an error message, or the repo.
- A new dependency. Check that it is needed and that the audit of the package manager and the lock check pass.
- Cookie, CORS, or redirect settings that are looser than before.

**3. Code duplication**
- Search the repo (Grep) for an existing helper, component, or query that does the same work. Name it.
- Two new blocks that are near copies of each other.

**4. Pattern following**
- Compare with the sibling files and with `.claude/rules/`. Name each deviation and the rule it breaks.
- A new library, layer, or convention that nobody approved.
- Tests that mock what the rules say to run for real, or that check only the response and not the stored state.

**5. Edge cases**
- Empty, null, missing, and very large input. Non-Latin text. Time zones and dates.
- Two requests at once. A retry. A request that stops half way.
- An external call that is slow, fails, or returns less than was asked for.
- A state that the screen or API cannot show or recover from.

**6. Writing**
- Run `avoid-ai-writing` in detect mode on the PR description, docs, specs, UI copy, and long comments. Report the patterns that remain.
- Prose for the human must follow `${CLAUDE_PLUGIN_ROOT}/rules/writing.md`.

**7. Best practices and living docs**
- Correct types and error handling. No dead code. No TODO for work that belongs in this PR.
- UI changes meet `${CLAUDE_PLUGIN_ROOT}/rules/ui.md` (all states, contrast, keyboard).
- If the project has them, the spec in `plans/` and the wireframe in `wireframes/` match the change. A stale one is a finding.
- The tests would fail if the code were broken.

## Output

Start with the verdict in one line: `Ready`, or `Not ready: <count> blocking findings`.

Then list findings, most severe first. Use this form for each:

```
[blocking|important|nit] <dimension> - path/to/file.ext:LINE
Problem: one sentence.
Trigger: the concrete input or state that causes it.
Fix: one sentence.
```

Blocking: a bug, a security hole, data loss, or a failing check. Important: a real risk or a rule violation. Nit: a minor point. Leave out any finding that you did not verify. End with one line that lists the dimensions that had no findings.
