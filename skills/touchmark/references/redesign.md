# Working on a screen that exists

A folder means the screens in it. If there is only one, go on with it and don't ask.

People already use this screen. They know where its button is, and the business counts what they tap. A redesign changes how it looks and how well it answers, not what it can do.

## Redesign

### 1. Make it safe to undo

Look at `git status`. If the files you will change have changes nobody has committed, say so and ask to commit them first. Without version control, say that there is no way back but a copy, and make one outside the project.

### 2. Write down what must survive

Read the screen, what it opens and what opens it. List every action, field, route, analytics event, test key and state, and the questions it answers today. Save the list before the first change. In Flutter a tool does it:

```sh
dart <skill folder>/scripts/flutter/bin/keep.dart save lib/cart
```

Read what it prints, and add what a tool can't see: a rule, a permission, a price that comes from somewhere. Keep the names of callbacks when you split the screen, or the check calls them missing. Names of classes, their constructors and the way in stay as they are, so nothing else in the project has to change.

### 3. Take the picture before

Render the screen as it is, by day and by night. Look at the pictures and write one line each: what works and stays, what people came for and don't find, what looks generated.

In Flutter, run `start.dart` for the tools, then give this first render **a name of its own**, or the new one overwrites it:

```dart
void main() => previewTest('cart-before', states: {PreviewState.full}, app: (_) => const MyApp());
```

It may fail: these are the faults of the old screen, and the pictures are there all the same. After the redesign the same test renders `cart`, with the same data and the same clock.

### 4. Decide how deep

| They said | Change |
| --- | --- |
| "redesign", or nothing about it | **all of it:** a new layout, a new look, a real picture where one belongs, the words where they don't answer |
| "only the look", "restyle", "colors" | the look; everything stays in its place |
| "polish", "clean up" | spacing, type, contrast and words; nobody should notice a new design |

**A redesign is seen at first glance.** Whoever looks at before and after must not take them for two versions of one screen. If you only moved the boxes, tidied the spacing and fixed faults, you have polished it, and that isn't what was asked for.

What stays of the old look: a `DESIGN.md`, a logo, a color the brand is known by, and a theme that other finished screens share. A theme that only this screen wears goes with it. Then take a style from [`styles.md`](styles.md), and say so if other screens don't match yet. Emoji, icons and drawings that stand in for the real thing go too: [`library/objects.jpg`](../library/objects.jpg) has photographs. Plan the first screen as if the app were new, from [`screens.md`](screens.md): a shop opens on what it sells, as large as it is good, and not on filters, times and forms.

Then plan it as [`design.md`](design.md) says and show the plan before you write code, with one line more:

> **Stays:** what they can still do, and where to find it if it moves

### 5. Build it in place

Change the files that are there. In Flutter `start.dart --style <name> <pictures>` brings the look, its fonts and the pictures. The logic, the state and the services stay. If a bug is in the way, say so, and fix it only when it was asked for or the screen can't work without it.

### 6. Prove it

1. `dart <skill folder>/scripts/flutter/bin/keep.dart check lib/cart` finds nothing missing. When something is gone on purpose, say which and why. The person decides, not you.
2. The project's own tests pass. A test that looked for an old word may be changed. A test that checked what the screen does may not.
3. The new screen goes through every step that [`review.md`](review.md) asks for.
4. Before and after stand in one picture, and you have looked at it. If the old one answers something the new one doesn't, you aren't done.

In Flutter this makes that picture, `build/touchmark/cart-change.png`:

```dart
void main() {
  previewTest('cart', app: (_) => const MyApp());
  compareTest('cart-change', {'Before': 'cart-before', 'After': 'cart'});
}
```

It is finished when the preview finds nothing, the list is whole and the picture has been looked at. If you have to stop earlier, say at the top of your report that it isn't finished, and what is missing.

### 7. Report

Show the picture. Then: what people get now that they didn't have, what moved and where to, what is gone and why, what wasn't checked.

## Audit

Finds what is wrong and **changes nothing**, not even a file in the project. `git status` says the same before and after.

1. **Read the code.** In Flutter:

   ```sh
   dart <skill folder>/scripts/flutter/bin/audit.dart lib/cart
   ```

   Then read the screen yourself and walk through the Floor in `SKILL.md`. A tool can't see an error that is reported to nobody, or a button that does nothing. It also finds things that are meant: leave those out, or say why they aren't a fault.
2. **Look at it.** `start.dart --aside` puts the preview tool into `build/touchmark/`, which isn't part of the project. Write the preview test there too, `build/touchmark/cart_preview_test.dart`, and run it with `flutter test build/touchmark/cart_preview_test.dart`. If the screen can't be rendered, say what is missing.
3. **Have it judged** as [`review.md`](review.md) describes, with the questions people open this screen with.
4. **Report** at most ten findings, worst first, and say how many smaller ones there are:

   | | Where | What a person notices | The smallest fix |
   | --- | --- | --- | --- |
   | 1 | `lib/cart/cart_screen.dart:84` | With large text the total is cut off | let the row wrap |

   This is the order: someone can't use it, a question stays open, it looks generated, the code is hard to change. Each finding has a place and something that can be done. "Improve the spacing" is neither.
5. **End with one line:** the fix that is worth the most for the least work. Don't start on it. Offer the redesign only when the faults lie in the layout itself, not in the details.
