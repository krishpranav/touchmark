---
description: Show a Flutter screen in light, dark, large text, small phone and more
argument-hint: "<file or folder>, such as: lib/profile_screen.dart"
disable-model-invocation: true
---

Show this Flutter screen in every condition with Touchmark: $ARGUMENTS

The skill folder is `${CLAUDE_PLUGIN_ROOT}/skills/touchmark`. Open this with the Read tool: `${CLAUDE_PLUGIN_ROOT}/skills/touchmark/references/flutter/build.md`, the part "Look at it".

1. In the project's folder, run `dart ${CLAUDE_PLUGIN_ROOT}/skills/touchmark/scripts/flutter/bin/start.dart`. It adds the preview tool to `test/touchmark/`.
2. Write `test/touchmark/<screen>_preview_test.dart`. Use the app's own theme, and data the project already has for tests. Give it the states the screen really has: loading, empty, failed.
3. Run it, then open `build/touchmark/<screen>/sheet.png` and look at it.
4. Show the person where that picture is. List what is broken, each with the condition it breaks in, and what you see yourself that no check found. If nothing is, say so in one line.

Don't change the screen. The test you wrote stays, so they can run it again.

A folder means the screens in it; with only one screen there, go on without asking. If nothing is named, ask which screen, list the ones you find in the project, and give two examples: "lib/profile_screen.dart", "lib/cart".
