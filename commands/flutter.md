---
description: Build a Flutter screen that looks made, not generated
argument-hint: "[minimalist | editorial | technical | playful] <what the screen is for>"
disable-model-invocation: true
---

Build this in Flutter with Touchmark: $ARGUMENTS

The skill folder is `${CLAUDE_PLUGIN_ROOT}/skills/touchmark`; every path the skill mentions starts there. Before anything else, open these with the Read tool, the pictures too:

1. `${CLAUDE_PLUGIN_ROOT}/skills/touchmark/SKILL.md`
2. `${CLAUDE_PLUGIN_ROOT}/skills/touchmark/references/openings.jpg`, the level to reach
3. `${CLAUDE_PLUGIN_ROOT}/skills/touchmark/library/objects.jpg`, what you have to reach it with
4. `${CLAUDE_PLUGIN_ROOT}/skills/touchmark/references/styles.md` and `styles.jpg` beside it

If the request names a style from `styles.md`, that is the style. If it names none, choose one, and tell the user which other would suit.

Then follow the skill's Build flow from start to finish.

If the request above is empty, ask which screen to build and who it is for.
