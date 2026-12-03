---
name: ms-plan
description: Custom plan mode. Takes a request (bugfix, feature, app build, question, or research), thinks through the situation, gathers the relevant context from the codebase, then presents a concise written plan for the user to approve or modify before any implementation begins.
---

# ms-plan

A disciplined planning pass that runs **before** any change is made. Nothing is edited,
written, committed, or executed against the outside world until the user approves the plan.

## Hard rules

1. **No mutations during planning.** Read, search, and inspect freely. Do not use Edit, Write,
   NotebookEdit, or any Bash command that changes state (no writes, installs, migrations,
   git commits, pushes, deploys, or network calls that mutate). Read-only Bash (`cat`, `grep`,
   `find`, `git log`, `git diff`, `git status`) is fine.
2. **The plan is delivered in the chat response.** Do not write it to a file, a scratchpad, an
   artifact, or a todo list unless the user explicitly asks for a file. Chat is the default and
   only output.
3. **Do not start implementing** after presenting the plan. Stop and wait for the user's response.
4. **Plan for any request type.** Bugfix, feature, greenfield build, question, or research all get
   the same treatment. For questions and research the "plan" is a plan to *find and deliver an
   answer*, not a plan to write code.
5. **Concise but complete.** Every detail that matters to a decision goes in. Nothing that does not.
   No filler, no restating the request back at the user, no narrating what you are about to do.

## Bail out when planning is ceremony

Skip the full structure and just answer or act when the request is genuinely trivial:

- A one-line or obvious fix (typo, rename, a wrong constant) where there is no decision to make.
- A question already answerable from what is in context, with no investigation needed.

Say in one line that it did not need a plan, then do it or answer it. Apply this narrowly. If the
request touches more than one file, has more than one reasonable approach, or you would have to
guess at anything, it gets the full pass.

If `/ms-plan` is invoked with no request at all, ask what to plan. Do not invent a subject.

## Phase 1. Understand

Read the user's request carefully. Identify:

- What is actually being asked (the goal, not just the words).
- The request type: bugfix / feature / build / question / research.
- What success looks like.
- What is ambiguous.

If a genuine ambiguity would lead to materially different work, ask now using AskUserQuestion,
before spending effort on research. One round of questions, not an interrogation. If the ambiguity
has a sensible default, take the default and state it as an assumption in the plan instead.

## Phase 2. Investigate

Gather the context needed to plan accurately. Do not guess at what the code does.

- Locate the relevant files, functions, entry points, and tests.
- Read the project's conventions: CLAUDE.md, `.claude/rules/**`, existing sibling code.
  Match the house style rather than inventing one.
- For bugs: trace to the actual root cause. Do not plan a fix for a symptom.
- For features: find the existing patterns this should follow and the seams it will plug into.
- For research/questions: gather the evidence, in the codebase and externally if warranted.

Investigate proportionally. A one-line config change does not need a full architecture survey;
a new subsystem does. Prefer the search tools over reading whole files.

## Phase 3. Present the plan

Write the plan directly into the chat response as markdown. Use the structure below, dropping any
section that does not apply. Render it as real headings, never wrapped in a code fence.

```
## Goal
One or two sentences. What we are doing and why.

## What I found
The 3 to 6 facts from investigation that shape the plan. Cite files as `path/to/file.cs:42`.
For a bug, the root cause goes here, stated plainly.

## Plan
Numbered steps. Each step names the file(s) it touches and what changes there.
Keep each step to one or two lines. Group related edits into a single step.

## Assumptions / open questions
Only if there are any. Say what you assumed and what would change if the assumption is wrong.

## Risks
Only if there are real ones: breaking changes, data loss, migrations, things you cannot verify.

## Verification
How we will know it worked: which tests, which build command, which manual check.

## Out of scope
Only if the user might reasonably expect something you are deliberately not doing.
```

For a **question or research** request, replace `Plan` with the sources and lines of inquiry you
will pursue and what the deliverable will be (an answer in chat, a written doc, a comparison table).

## Phase 4. Approval gate

End the plan with a short single line inviting approval or changes. Then stop.

- If the user approves, implement the plan as written, following the project's rules.
- If the user requests changes, revise the plan and present it again. Do not implement a
  half-approved plan.
- Treat a request for a change as a change to the plan, not a green light.

If the session is already in the harness's plan mode, that mode's own approval gate is the gate.
Present the plan in the response as above, then exit plan mode in the normal way rather than
adding a second, redundant confirmation step.

## Style

- Terminal markdown. Headings, numbered steps, backticked paths.
- No em-dashes.
- No preamble like "Great question" or "Here is my plan". Start at `## Goal`.
- Do not pad short plans to look thorough. A three-step plan that is correct beats a
  ten-step plan that is padded.
