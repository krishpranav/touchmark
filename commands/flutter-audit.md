---
description: List what is wrong with a Flutter screen, worst first, and change nothing
argument-hint: "<file or folder>, such as: lib/checkout"
disable-model-invocation: true
---

Audit this Flutter screen with Touchmark: $ARGUMENTS

The skill folder is `${CLAUDE_PLUGIN_ROOT}/skills/touchmark`; every path the skill mentions starts there. Before anything else, open these with the Read tool:

1. `${CLAUDE_PLUGIN_ROOT}/skills/touchmark/SKILL.md`
2. `${CLAUDE_PLUGIN_ROOT}/skills/touchmark/references/redesign.md`, the part "Audit": the steps to follow
3. `${CLAUDE_PLUGIN_ROOT}/skills/touchmark/references/review.md`

**Change nothing in the project.** What you have to write goes into `build/touchmark/`. Read the code and look at the rendered screen; one without the other is half an audit. This command asks for the reviewer: start the `touchmark:reviewer` agent for it, as `review.md` says, and don't judge your own work instead.

Answer with the table that guide shows, worst first, and end with the one fix that is worth the most for the least work.

A folder means the screens in it; with only one screen there, go on without asking. If nothing is named, ask which screen, list the ones you find in the project, and give two examples: "lib/checkout", "lib/home_screen.dart".
