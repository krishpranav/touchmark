# Styles

A style is what a screen is made of: its colors, typefaces, corners, lines and voice. It never says what goes where. The layout comes from [`openings.md`](openings.md), and every layout works in every style.

**The person can name one.** When a request contains one of these words, "a minimalist habit tracker", that is the style. Take it and don't argue. When no style is named, take the one that suits the subject, say so in one line, and name the next best, so they can ask for it instead.

Open [`styles.jpg`](styles.jpg) before you choose. Each has two screens there.

| Say | It is | Takes well to | Not for |
| --- | --- | --- | --- |
| **minimalist** | white or black, one typeface in one weight, one thing photographed | timers, tea and coffee, one-purpose tools, premium goods, habits | screens with many kinds of things |
| **editorial** | colored paper, a tall narrow serif, one photograph as wide as the phone, text set to be read | news, stories, travel, recipes, museums, journals | anything done in a hurry |
| **technical** | the grey-green of a display, near-black ink, exact charts and tables, one orange | energy, money, servers, sensors, transit, training data | children, food, comfort |
| **playful** | bright fields, soft fat letters, photographs cut out like stickers | children, learning, games, pets, parties | money, health, bad news |

Three older looks are worked out in full too, with their own pages: [Daybreak](looks/daybreak.md) (atmospheric, a sky), [Larder](looks/larder.md) (bold, one bright field) and [Homestretch](looks/homestretch.md) (sporty, huge narrow figures).

If the project already has a design system, that is the style.

## In Flutter

The code is in [`flutter/styles/`](flutter/styles/), one file per style, and rests on `look.dart` and `parts.dart` in [`flutter/look/`](flutter/look/). Copy the three files, keep the folders `look/` and `styles/<name>/`, and the whole app is dressed:

```dart
MaterialApp(
  theme: Minimalist.light().theme,
  darkTheme: Minimalist.dark().theme,
  home: const HabitsScreen(),
)
```

That sets Flutter's own buttons, fields, switches, tabs, sheets and rows. In a screen, `Look.of(context)` has the rest: `field`, `ink`, `soft`, `line`, `signal`, and the five sizes of type, `figure`, `headline`, `title`, `body` and `label`. Write no color and no font size in a screen.

| Style | Fonts to fetch with `fonts.dart` | Color sets |
| --- | --- | --- |
| minimalist | `"Host Grotesk" 400,500` | `black`, `blue`, `pine` |
| editorial | `"Libre Caslon Condensed" 500` and `Newsreader 400,600` | `pink`, `sky`, `lime` |
| technical | `B612 400,700` | `lcd`, `steel`, `sand` |
| playful | `"Sour Gummy" 600,800` | five fields: `0` sky, `1` sun, `2` coral, `3` grass, `4` lilac |

The first set of each is the one in the picture, so take another, or write one: two colors at 7:1 or more. The font families in `pubspec.yaml` have to be spelled as in the style's file.

## What makes each one work

**Minimalist** is not a screen with little on it. It is one thing done at full size.
- The names or the figure are 44 pt and up, all in one weight. What is chosen is black, the others are grey: no boxes, no ticks.
- One photograph, cut out, standing on the button or the edge. It is the only color. Behind, Beside and Ground suit it best. In Bands and Pages, leave clear space around every picture, so none touches the next.
- White space lies in one place, between the words and the thing. Not a little everywhere.
- Never: hairline type, grey on grey, a card.

**Editorial** is a page, not a feed.
- A masthead as wide as the phone, standing in the quiet part of the photograph.
- Each story: headline, one sentence, photograph. Parted by a hairline.
- Reading text is 18 pt with 1.48 between lines. A story opens with a drop cap ([`drop_cap.dart`](flutter/styles/editorial/drop_cap.dart)).
- Never: a white card on the paper, a serif for buttons in small type, terracotta on cream.

**Technical** earns its look with exact numbers.
- One reading at 88 to 112 pt with its unit on the same baseline.
- Charts have an axis, a scale and a mark for now. Tables have heads, and figures line up on the right.
- Orange means now, or the one row that stands out. Nothing else is orange.
- Never: a glowing line, a gauge, green on black.

**Playful** is large, round and flat.
- Things are stickers: a white edge of even width, tilted 3 to 10 degrees ([`sticker.dart`](flutter/styles/playful/sticker.dart)).
- One field to a screen, the next screen takes the next one.
- Controls are 68 high, letters 40 and up. Few words, lower case for things to spell.
- Never: shiny buttons with a thick bottom edge, confetti, a mascot.
