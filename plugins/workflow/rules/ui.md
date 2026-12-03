# UI rules

The goal is a UI that is beautiful, has no bugs, and needs no change after the human sees it.

## Source of truth

Use the project design system. Do not invent a style.

- Use the project's design system, tokens, brand rules, and wireframes (see the project `CLAUDE.md` and `.claude/rules/`).
- Start every screen from the closest wireframe.
- Use tokens for colors, spacing, type, and radius. Do not use raw values.
- Terms: use the product nomenclature in the wireframes. Do not rename a concept in one screen.
- Follow the frontend structure and patterns in the project rules.

## Before you write code

1. Read the wireframe and the two closest existing screens.
2. Load the `frontend-design` skill for craft guidance.
3. List every state the screen has: loading, empty, populated, error, forbidden (403), long text, many rows.

## Definition of done

A screen is done only when all of these are true.

- It matches the wireframe. Spacing, type scale, radius, and colors come from tokens, not guesses.
- Each state in the list above is built and tested.
- Text on every background meets WCAG AA (4.5:1). Use the approved color pairs in the project brand rules.
- Keyboard works. Focus is visible. Each control has an accessible name. Forms use labels.
- The layout holds at narrow and wide widths. No clipped text. No horizontal scroll that is not intended.
- Actions give feedback: disabled while pending, a clear error, a clear success.
- No console errors or warnings. No `any`. No unused code.
- Tests cover user-visible behavior (see the project testing rules). The project check command passes.
- The wireframe and spec match the final screen (see Living docs in the workflow rules).

## Verify

- Run lint, typecheck, build, and component tests.
- Do not claim a manual check that you did not do.
- If the app needs a real sign-in that Claude cannot do, say what you did not verify and ask the human.
- Say what you verified and what you did not. If a browser check is needed, ask the human for a session, use the project's browser test suite, or ask the human to look.
