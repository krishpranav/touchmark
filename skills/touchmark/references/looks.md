# Choosing a look together

For an app that has no look yet, or needs a new one. It ends with a look the person chose, set up in their project, and written down so that every later screen matches. It builds one sample screen and no more.

## 1. Know the app

Read the project: framework, theme, an existing screen, a logo, brand colors, `DESIGN.md`. If there is a design system already, say so and ask whether it is to be replaced. Settle in one line who uses the app and when. Ask only for what you can't find out.

## 2. One sample screen

Take the screen people open most. Plan it as [`design.md`](design.md) says: the questions with their answers, the big thing, the opening. Start from the code of that opening and put this app's words and picture into it; a sample written from nothing makes every look seem poor. **Every look shows this same screen with the same words,** or people compare the contents and not the looks.

## 3. Three looks

Choose three of the twelve in [`styles.md`](styles.md), from the world of the app:

- **the closest one:** what the people of this world hold in their hands
- **the calm one:** what they could look at every day for a year
- **the bold one:** fits just as well, and nobody would have asked for it

They have to differ at a glance: three light, quiet looks are one look. If the person named a style, show that style in three of its color sets instead. If they said to go ahead without them, still make the three, take the best, and say why.

## 4. Show them, then stop

Render all three into one picture, by day and by night. Look at it, and fix what is broken before anyone else sees it: words that touch the edge, a question left open, an empty half. Never show a look with the remark that something still has to be fixed. Then show it, with one line for each: its name, where it comes from, and what it is less good at. Say which one you would take.

**Ask which one they want, and wait.** This is their decision. "The colors of the first with the type of the third" is a good answer: a look is one file, and both parts are in it.

## 5. Set it up

Put the chosen look into the project, remove the trials, make it the app's theme, and render the sample once more. Then write `DESIGN.md` in the project's folder. It is short, and later screens are built from it:

```markdown
# <App>: the look

**Who and when:** <one line>
**Look:** <style and color set>, because <where it comes from>
**File:** <path of the look>

| | Day | Night |
| --- | --- | --- |
| Field | | |
| Ink | | |
| Signal, and what it is for | | |

**Type:** <families and weights, and which does what>
**Big thing:** <what is shown large in this app, and where its pictures come from>
**Voice:** <two sentences the app would say, one of them an error>
**Never here:** <two or three things that would break it>
```

Report what was set up, what the sample shows that isn't real yet, and which command builds the next screen.

## In Flutter

```sh
dart <skill folder>/scripts/flutter/bin/start.dart --try swiss,soft,retro pocket_watch
```

This puts the three styles, the openings and the tools into `test/touchmark/`, their fonts into `build/`, and the pictures into `assets/`. Nothing in `lib/` changes. Write the sample as one widget in `test/touchmark/looks/sample.dart`. It takes all its colors and type from `Look.of(context)` and starts from one of the copied openings. Then `test/touchmark/looks/looks_preview_test.dart`:

```dart
import 'package:material_ui/material_ui.dart';

import '../preview.dart';
import 'look/look.dart';
import 'sample.dart';
import 'styles/retro/retro.dart';
import 'styles/soft/soft.dart';
import 'styles/swiss/swiss.dart';

void main() {
  final looks = <String, (Look, Look)>{
    'Swiss': (Swiss.light(), Swiss.dark()),
    'Soft': (Soft.light(), Soft.dark()),
    'Retro': (Retro.light(), Retro.dark()),
  };
  for (final MapEntry(key: name, value: (day, night)) in looks.entries) {
    previewTest(
      'look-$name',
      states: {PreviewState.full},
      app: (_) => MaterialApp(
        theme: day.theme,
        darkTheme: night.theme,
        home: const Sample(),
      ),
    );
  }
  compareTest('looks', {for (final name in looks.keys) name: 'look-$name'});
}
```

`flutter test test/touchmark/looks` writes `build/touchmark/looks.png`: that is the picture to show. Another color set goes in the brackets, for the day and for the night: `Swiss.light(Swiss.blue)`, `Swiss.dark(Swiss.blue)`. [`styles.md`](styles.md) has their names.

Once they have chosen, run `start.dart --style <name>`, which puts the look into `lib/` and its fonts into the project, and prints what to add to `pubspec.yaml` and `MaterialApp`. Delete `test/touchmark/looks/`, which this command made. Keep the sample only if the person wants it.
