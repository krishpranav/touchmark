# Building the screen in Flutter

Read this after [`design.md`](../design.md). Checked with Flutter 3.50 and Dart 3.14.

## Before you write

- Once you know the style and the pictures, run this **in the project's folder**, as one command, with the pictures' names from the library:

  ```sh
  dart <skill folder>/scripts/flutter/bin/start.dart --style technical floor_lamp loaves
  ```

  It copies the style with its fonts, the pictures, the preview tool and what the judge needs, and prints what to add to `pubspec.yaml` and to `MaterialApp`. Don't copy these files by hand. Files that are there already stay as they are. Leave out `--style` when the project has a design system of its own. It also names the pictures that have a straight cut side, and which: heed that before you plan the layout around one. Without names it copies no pictures.
- Read `pubspec.yaml`, the theme, one existing screen and its test. Follow the project's state management, routing and folders. Add no package that one screen could do without.
- Import what the project imports. New projects use `package:material_ui/material_ui.dart`; older ones use `package:flutter/material.dart`. Never mix the two.

## Shape of the code

One folder per feature:

```
lib/
  food/
    menu.dart          plain Dart: data, prices, sample data
    order.dart         plain Dart: what can be done with it
    menu_screen.dart   a screen and its small private parts
    bowl.dart          a part used by two screens
  look/                look.dart, balanced.dart, parts.dart: copied, not rewritten
  styles/
    minimalist/
      minimalist.dart  the style: colors and type, light and dark
```

- **Data** is immutable and knows nothing about widgets, so its rules can be tested in milliseconds. Totals are computed from their parts, never typed in.
- **State** that loads is a sealed class: loading, ready, empty, failed. The `switch` in the screen then can't forget one.
- **Wording** lives in functions, not inside `build`. Lengths, times and plurals are where screens go wrong.
- **Geometry** of anything painted is a pure function from data and size to shapes. The painter only draws them.
- **The style** is one file. No hex value and no `TextStyle` with a font size outside it. It comes from [`styles/`](styles/), with the folder [`look/`](look/) it rests on. `Look.of(context)` gives a screen its colors and type, and its `theme` dresses Flutter's own controls.
- **Another size of a type** is `look.headline.sized(60)`, not `copyWith(fontSize: 60)`: the letters move with it, or small text runs together.
- **The signal color as type** is `look.accent`. It turns into the ink where the signal would be too faint to read. On a field that isn't the look's own, `look.fillOn(pair)` gives a button that can be seen.
- Spacing, radii and durations are named constants. A number that appears once and explains itself can stay.
- A widget over about 80 lines becomes two. Extract a class, not a method that returns a widget.
- An action counts as done after the store confirms it. "Saved" before the save finished is a lie.

## Showing the big thing

- **A photo** goes in an `Image` widget, not a `DecorationImage`, so it can be waited for. Give it `semanticLabel`, or `excludeFromSemantics` when it only sets the mood. `precacheImage` the next ones in `didChangeDependencies`, with the same size settings the widget uses.
- **The openings** are ready to adapt in [`openings/`](openings/): read [`look/parts.dart`](look/parts.dart) and the one you take. `Field` there is the whole page: one color, a pinned button, and nothing that scrolls under the clock. Rows fade above the button by themselves. **It gives no margin at the sides,** because pictures run to the edge: wrap words in a `Padding` of `look.margin`. They take every color and size from the look, so they need no change to fit a style. What you pass as `rest` fills the page down to the button and lies on top of what is above it.
- **A cut-out** is a WebP with a transparent background, drawn by `Cutout` from `parts.dart`: its shadow has its own shape and a darker shade of the field. By night it is lit from behind instead. If it stands on a button or an edge, pass `isStanding: true`, or its shadow is cut off there in a straight line.
- **A round thing** in an ordinary photo is a `ClipOval` inside a `DecoratedBox` that carries the shadows and the color of the empty shape.
- **Off the edge:** a `Stack` with `clipBehavior: Clip.none` and a `Positioned` with a negative side. Sizes are shares of the width from a `LayoutBuilder`.
- **A full-screen photo** keeps its horizon with `alignment: FractionalOffset(.5, h)`, where `h` is the horizon's height in the picture from 0 to 1. Text that belongs to a part of it goes in the same box as the photo, tied to the same edge.
- **A huge figure** sits in a `FittedBox` with `BoxFit.scaleDown`, `maxLines: 1` and `softWrap: false`, does not follow the text setting, and has a `Semantics` label in words.
- **A map or chart** is a `CustomPainter` with a correct `shouldRepaint`. What doesn't change goes in its own `RepaintBoundary`.
- **The clock:** wrap the screen in `AnnotatedRegion<SystemUiOverlayStyle>` with `.dark` ink for light pictures and `.light` ink for dark ones.

## Traps

| What you see | Why | Do this |
| --- | --- | --- |
| Digits in a wheel are cut flat | `ListWheelScrollView` clips each row | line height of exactly one row, `TextLeadingDistribution.even` |
| A short screen scrolls although everything fits | a parent asks a `Text` for its height as if it could wrap | `softWrap: false` on one-line figures |
| `Spacer` fails inside a scroll view | no fixed height | `SliverFillRemaining(hasScrollBody: false)`; no `LayoutBuilder` inside it |
| A list scrolls through the clock | the page has no app bar | cover the top inset with the field's color |
| The last row touches the bottom bar | `SliverSafeArea.minimum` is not added to the inset | put a `SliverPadding` inside the safe area |
| An edge under a raised shape looks dirty | later entries in `boxShadow` paint over earlier ones | list the soft shadow first |
| A screen reader skips a headline beside a custom control | semantics merged upwards | `Semantics(container: true)` around the control |
| `Split` or another plain name is ambiguous | the UI package exports it too | `hide` it in the import |
| Tapping a row far down seems to do nothing | the change happened above the fold | scroll to it |

## Text that grows

- Never fix the height of something that holds text. Use a minimum height.
- `parts.dart` has two functions for it. `isTextLarge` says whether side-by-side layouts have to stack. `headlineScaler` is for type of 28 and up; body text follows the setting all the way.
- `Balanced` sets a headline or a short paragraph in rows of equal length, so no word is left alone on the last one.
- `Flex` with a direction chosen by `isTextLarge`, or a `Wrap`, turns a row into a stack without a second layout.
- A bar that stays on screen may stop at 1.4x, so it leaves room for what scrolls.

## Fonts

`dart <skill folder>/scripts/flutter/bin/fonts.dart "<family>" 400,500,700 fonts`, run in the project, downloads the weights cut down to Latin, about 25 KB each, and prints the `pubspec.yaml` entry. It saves the font's license beside them, which has to ship with the app. Pass other letters as a fourth argument. Don't fetch fonts at run time.

## Look at it

`start.dart` has put the preview tool into `test/touchmark/`. Write `test/touchmark/home_preview_test.dart`. Pass the screen a fixed clock, or its pictures change with the time of day:

```dart
import 'preview.dart';

void main() => previewTest('home', app: (state) => MyApp(store: storeFor(state)));
```

`flutter test` renders the screen in light and dark, on a small phone and on Android, at 200% and 310% text, loading, empty, failed, and scrolled to its end. It writes the pictures and `sheet.png` to `build/touchmark/home/`, and fails on overflow, small targets, unnamed controls, low contrast, text that sinks into a photo, an unreadable clock, and words that are cut off or broken in the middle. Leave out states the screen doesn't have with `states: {PreviewState.full}`.

It also measures what a designer would find with a ruler:

| Rule | It found |
| --- | --- |
| `margin` | words that touch the side of the screen |
| `edge`, `baseline` | text a few points off the margin, or off the baseline of its neighbor |
| `type-sizes`, `type-weights` | more than five sizes below 40 pt, or more than three weights |
| `lonely-word` | one word alone on the last row: use `Balanced` |
| `capitals` | a small label in capitals: use sentence case |
| `hole` | more than a quarter of the screen with nothing on it, between two things |
| `poster` | three or more giant lines across the screen: keep one, set the others in ordinary type |
| `covered-text` | text that lies under a button |
| `crowded` | two cut-outs that nearly touch, or small text against the outline of one: give them 8 pt, or let them overlap clearly on fields of their own |
| `cut-side`, `soft-picture`, `sunken-picture` | a thing whose straight cut side shows, a picture too small for its place, a dark thing lost on a dark field |

Fix these. When one is meant, say why, and the reason is kept in the report: `allow: {'hole': 'the white is the design'}`. A reason that would fit any screen is not one.

**Look cheaply.** Every picture you open costs the user some of their usage limit.

- The example above is all you need of the tool. Don't read `preview.dart` or `fonts.dart`.
- Open `sheet.png` first: it holds every condition in one picture. Open a single picture only to settle something the sheet raises.
- Collect everything you see, fix it all, then render once. Two rounds are usual, and a third needs a reason.
- For another state of the main action, pass `states: {PreviewState.full}` and open only its sheet.
- Run all tests in one `flutter test`. Two at once in one project delete each other's files.

**Widget tests need the real fonts.** Without them every letter is a wide square, and taps land beside their targets. Load the families from `FontManifest.json` with `FontLoader` before the first pump.

**Passing is not the finish line.** Look at the sheet as a designer would, find the answer to each of your questions on it, then have it judged: [`review.md`](../review.md).

## Done

- [ ] `flutter analyze` finds nothing, and all tests pass
- [ ] every sheet was opened after the last change
- [ ] every question from the plan is answered on the first screen, in words
- [ ] every word on the last picture was read again: when a name changed on the way, the button, the picture and the numbers changed with it
- [ ] someone who saw only the pictures has judged them, and the faults are fixed
- [ ] every control does something, with a finger and with a screen reader
- [ ] sample data is marked as sample, pictures are credited, and what isn't connected is said out loud
