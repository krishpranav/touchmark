---
description: Build a Flutter screen that looks made, not generated
argument-hint: "[style] <what the screen is for>, such as: retro burger menu"
disable-model-invocation: true
---

Build this in Flutter with Touchmark: $ARGUMENTS

The skill folder is `${CLAUDE_PLUGIN_ROOT}/skills/touchmark`; every path the skill mentions starts there. Before anything else, open these with the Read tool, the pictures too:

1. `${CLAUDE_PLUGIN_ROOT}/skills/touchmark/SKILL.md`
2. `${CLAUDE_PLUGIN_ROOT}/skills/touchmark/references/design.md`, how to find the design
3. `${CLAUDE_PLUGIN_ROOT}/skills/touchmark/references/openings.md` and `openings.jpg` beside it, the level to reach
4. `${CLAUDE_PLUGIN_ROOT}/skills/touchmark/library/objects.jpg`, what you have to reach it with
5. `${CLAUDE_PLUGIN_ROOT}/skills/touchmark/references/styles.md` and `styles.jpg` beside it, then `styles/<name>.jpg` for the one you take
6. `${CLAUDE_PLUGIN_ROOT}/skills/touchmark/references/flutter/build.md`

The styles are minimalist, editorial, swiss, luxury, soft, playful, brutalist, retro, technical, atmospheric, bold and sporty. When the request starts with one of these words, that word is the style and nothing else: "swiss bike rental" is a bike rental in the Swiss style, not a rental in Switzerland, and "bold bakery" is not a bakery called Bold. The same when it says "in the retro style". If it names none, choose one, and tell the user which other would suit.

Then follow the skill's Build flow from start to finish. Write the plan first, with the questions people come with and the words that answer them. This command asks for the reviewer: start the `touchmark:reviewer` agent for it, as `review.md` says, and don't judge your own work instead.

If the request above is empty, ask which screen to build and who it is for, and give two examples: "a plant watering reminder", "retro burger menu".
