---
description: Give a Flutter screen a new look and layout, and keep everything it can do
argument-hint: "<file or folder> [style or what bothers you], such as: lib/cart soft"
disable-model-invocation: true
---

Redesign this Flutter screen with Touchmark: $ARGUMENTS

The skill folder is `${CLAUDE_PLUGIN_ROOT}/skills/touchmark`; every path the skill mentions starts there. Before anything else, open these with the Read tool, the pictures too:

1. `${CLAUDE_PLUGIN_ROOT}/skills/touchmark/SKILL.md`
2. `${CLAUDE_PLUGIN_ROOT}/skills/touchmark/references/redesign.md`, the part "Redesign": the steps to follow
3. `${CLAUDE_PLUGIN_ROOT}/skills/touchmark/references/design.md`
4. `${CLAUDE_PLUGIN_ROOT}/skills/touchmark/references/openings.md` and `openings.jpg` beside it
5. `${CLAUDE_PLUGIN_ROOT}/skills/touchmark/references/styles.md` and `styles.jpg` beside it
6. `${CLAUDE_PLUGIN_ROOT}/skills/touchmark/references/flutter/build.md`
7. `${CLAUDE_PLUGIN_ROOT}/skills/touchmark/library/objects.jpg`

Follow the steps in order. Save what must survive and take the picture before, **both before the first change**. Give it a look and a layout that anyone would call new, unless they asked for less, with the real thing large on the first screen. Finish with the check that nothing is missing, and one picture of before and after. This command asks for the reviewer: start the `touchmark:reviewer` agent for it, as `review.md` says, and don't judge your own work instead.

A folder means the screens in it; with only one screen there, go on without asking. If nothing is named, ask which screen, list the ones you find in the project, and give two examples: "lib/cart", "lib/home_screen.dart only the colors".
