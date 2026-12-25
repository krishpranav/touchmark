# Touchmark

**A design skill for coding agents that build mobile screens.**

Ask an AI for an app screen and you tend to get the same one every time. A pale background, a grid of rounded cards, a purple button, "Welcome back, John". It works, and nobody remembers it.

Touchmark gives your agent better habits. It shows one real thing, big. It keeps the layout familiar, so people know where to tap. It commits to one look and carries it all the way through, down to the error message and the switch in the settings.

![Eight Flutter screens in four styles: a tea timer in black and white, a travel magazine on pink paper, an energy meter in display green, and a spelling game with stickers](skills/touchmark/references/styles.jpg)

These are real Flutter screens, rendered by Flutter itself. The code is in [`examples/gallery`](examples/gallery).

## Pick a style by saying its name

In Claude Code, put the word in front of what you want:

```
/touchmark:flutter minimalist habit tracker
```

If you don't name one, Touchmark picks what suits the app and tells you what else would have worked.

### Minimalist

Black, white and one photograph. Good for timers, single-purpose tools and anything that should feel calm.

![A tea timer: a list of teas in large type and a glass teapot, in light and dark](docs/images/minimalist.jpg)

### Editorial

Colored paper, a tall narrow serif, and photos as wide as the phone. Good for stories, travel, recipes and journals.

![A travel magazine: a front page with skaters on a frozen lake, and a story with a drop cap, in light and dark](docs/images/editorial.jpg)

### Technical

The grey-green of an old display and numbers you can trust. Good for energy, money, sensors and training data.

![An energy app: the price of electricity through the day as bars, and a table of circuits, in light and dark](docs/images/technical.jpg)

### Playful

Bright colors, soft fat letters, and photos cut out like stickers. Good for kids, learning, games and pets.

![A spelling game: a cake with a missing letter, and a book of stickers, in light and dark](docs/images/playful.jpg)

## See the difference

### The same form, five ways

The first one is Flutter's default theme. The other four are Touchmark's styles. **The screen's code is identical in all five.** Only the theme changed.

![The same reminder form five times: in Flutter's default purple theme, then in Minimalist, Editorial, Technical and Playful](docs/images/same-form.jpg)

### The same layout, four styles

A style never decides where things go, so any layout works in any style. The top row is a chair shop by day, the bottom row an electricity bill by night.

![A chair shop in four styles in light mode, and an electricity screen in four styles in dark mode](docs/images/same-layout.jpg)

There are nine layouts to start from, seven of them with code you can copy. Here they are, each in colors of its own. They're described in [`openings.md`](skills/touchmark/references/openings.md).

![Nine layouts: a chair shop, a bird log, an energy meter, a parking timer, a cake shop, a weather app, a cinema ticket, a food menu and a running app](skills/touchmark/references/openings.jpg)

### The same prompt, with and without

The pictures above are our own examples, so here is what an agent makes. We gave Claude Haiku, a small and cheap model at its low effort setting, the same short request each time: a minimalist habit tracker, the home screen, with sample data. The left one is without Touchmark. The other two are two separate tries with it. Nothing was touched up.

![Three habit trackers: a plain list with circles, then a huge 12 with a lamp beside four habits, then four large habits with a bicycle, dumbbells, a pineapple and a teapot](docs/images/same-prompt.jpg)

They aren't perfect. In the middle one, the lamp crowds a label and its shadow stops short above the button. That shadow was a bug of ours, and it's fixed now. The right one packs its pictures too tightly, and our own check still flagged one of them on a small phone. The plain one is tidy, but it has no dark mode and some of its grey text is too faint to read comfortably.

This is three builds, not a study. A bigger test comes later.

## Try it in Flutter

**1. Install it.** As a Claude Code plugin, which gives you the `/touchmark:flutter` command:

```
/plugin marketplace add krishpranav/touchmark
/plugin install touchmark@touchmark
```

Or as a skill, for Claude Code and other agents:

```sh
npx skills add krishpranav/touchmark
```

**2. Ask for a screen.** Some to start with:

```
/touchmark:flutter minimalist tea timer
/touchmark:flutter editorial front page for a hiking magazine
/touchmark:flutter technical dashboard for my solar panels
/touchmark:flutter playful spelling game for a six-year-old
```

If you installed it as a skill, say it in a sentence: "Use touchmark to build a playful spelling game in Flutter."

**3. Dress the rest of the app.** Each style is one Dart file that rests on a small shared folder. Your agent copies them into your project, and then your whole app wears it:

```dart
MaterialApp(
  theme: Minimalist.light().theme,
  darkTheme: Minimalist.dark().theme,
  home: const TeaScreen(),
)
```

Not a fan of black? Every style has other colors ready:

```dart
theme: Minimalist.light(Minimalist.pine).theme,
```

Buttons, text fields, switches, tabs and sheets all follow. In your own screens, ask the look for what you need instead of typing colors and font sizes:

```dart
class TeaScreen extends StatelessWidget {
  const TeaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Field(
      action: PinnedAction('Steep Sencha', onPressed: () {}),
      children: [
        Padding(
          padding: EdgeInsets.all(look.margin),
          child: Text(
            'Sencha',
            style: look.headline.copyWith(color: look.ink),
          ),
        ),
      ],
    );
  }
}
```

**4. Let it check itself.** One short test renders your screen in light and dark, on a small phone, on Android and with very large text:

```dart
import 'preview.dart';

void main() => previewTest('tea', app: (_) => const MyApp());
```

It fails on the usual things, like text that overflows or can't be read. It also fails on what a designer would spot: text three points off the margin, one word alone on the last line, a price hidden under a button, a black chair lost on a black screen.

## What works today

Touchmark is young, and Flutter comes first.

| | Flutter | SwiftUI, UIKit, Compose, Android Views, React Native |
| --- | --- | --- |
| Design rules and guides | yes | yes |
| Library of free photos (52 things, 17 places) | yes | yes |
| Four styles as code | yes | not yet |
| Seven layouts as code | yes | not yet |
| Preview and checks | yes | not yet |

A few honest notes:

- Apart from the three habit trackers, the screens on this page were made for this repo, to show the agent what good looks like. What you get depends on your prompt and your model, so expect to go a round or two.
- We've tested in Flutter's own renderer, not on physical phones yet.
- Next up: eight more styles (Swiss, Luxury, Soft, Brutalist, Retro, Atmospheric, Bold and Sporty), then Swift, Kotlin and React Native.

## Credits

Inspired by [Hallmark](https://github.com/Nutlope/hallmark), which does this for websites. Touchmark is a separate project and isn't affiliated with it.

The photos come from Wikimedia Commons and the map data from OpenStreetMap. Everyone is named in the credits for [the library](skills/touchmark/library/CREDITS.md), [the older looks](skills/touchmark/references/looks/CREDITS.md) and [the examples](examples/gallery/CREDITS.md).

## License

[MIT](LICENSE) for the code and the text. The photos, the map data and the typefaces keep their own licenses.
