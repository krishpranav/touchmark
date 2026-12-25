---
description: Choose a look for a Flutter app from three real ones, and set it up
argument-hint: "[style] <what the app is for>, such as: a repair shop for old watches"
disable-model-invocation: true
---

Find a look for this Flutter app with Touchmark: $ARGUMENTS

The skill folder is `${CLAUDE_PLUGIN_ROOT}/skills/touchmark`; every path the skill mentions starts there. Before anything else, open these with the Read tool, the pictures too:

1. `${CLAUDE_PLUGIN_ROOT}/skills/touchmark/SKILL.md`
2. `${CLAUDE_PLUGIN_ROOT}/skills/touchmark/references/looks.md`, the steps to follow
3. `${CLAUDE_PLUGIN_ROOT}/skills/touchmark/references/design.md`
4. `${CLAUDE_PLUGIN_ROOT}/skills/touchmark/references/styles.md` and `styles.jpg` beside it
5. `${CLAUDE_PLUGIN_ROOT}/skills/touchmark/references/openings.jpg` and `${CLAUDE_PLUGIN_ROOT}/skills/touchmark/library/objects.jpg`

Follow `looks.md` from start to finish. Show the three looks as one picture, then stop and let the person choose, unless they told you to go ahead. Build one sample screen and no others.

If the request starts with the name of a style, show that style in three of its color sets.

If the request is empty, ask what the app is for and give two examples: "a repair shop for old watches", "retro a bowling club".
