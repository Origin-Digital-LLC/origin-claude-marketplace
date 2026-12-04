# Playbooks

A playbook is a step-by-step guide for one recurring environment or operation. It is specific to a client or a setup. Examples are a client network layout or a release routine.

The session start hook lists every playbook it finds. Claude reads a playbook only when the task touches its scope.

## Where playbooks are found

1. This directory, `playbooks/` in the plugin. Put only generic playbooks here.
2. The local directory `~/.claude/workflow/playbooks/`. Put client playbooks here. They stay on your machine.

To use a different local directory, set the `WORKFLOW_PLAYBOOKS_DIR` environment variable.

## Rules for files

- Use the `.md` extension.
- The hook skips `README.md` and each file whose name starts with `_`.
- The first line that starts with `# ` is the title in the list. The hook removes a leading `Playbook: `.
- If a file has no title, the list shows the file name.

## Write a new playbook

1. Copy `_template.md` to `~/.claude/workflow/playbooks/<name>.md`.
2. Replace each placeholder with real content.
3. Start a new session. The list shows the new playbook.
