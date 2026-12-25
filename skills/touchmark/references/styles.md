# Styles

A style is what a screen is made of: its colors, typefaces, corners, lines and voice. It never says what goes where. The layout comes from [`openings.md`](openings.md), and every layout works in every style.

**The person can name one.** When a request contains one of these words, "a retro burger menu", that is the style. Take it and don't argue. The word means the style even when it could mean something else: a "swiss bike rental" is set in the Swiss style, wherever it rents its bikes. When no style is named, take the one that suits the subject, say so in one line, and name the next best, so they can ask for it instead.

**Choose by the world, not by the kind of data.** What do these people hold in their hands? A singer holds a score, a gardener a seed packet, a sailor a chart, a cyclist a race number. Take the style that lies closest to that, and let it show in the words and the big thing too. Times and places alone don't make an app Swiss: a choir's rehearsal is not a departure, and a bowling night isn't either.

Open [`styles.jpg`](styles.jpg) before you choose. Then open the picture of the one you take, `styles/<name>.jpg`: two of its screens by day and by night, at the level yours should reach.

| Say | It is | Takes well to | Not for |
| --- | --- | --- | --- |
| **minimalist** | white or black, one typeface in one weight, one thing photographed | timers, one-purpose tools, premium goods, habits | screens with many kinds of things |
| **editorial** | colored paper, a tall narrow serif, one photograph as wide as the phone, text set to be read | news, stories, travel, recipes, journals | anything done in a hurry |
| **swiss** | one flat red, white grotesque type, a strict grid, photographs printed in the field's color | stations, museums, architecture, status boards | comfort, children, clubs and hobbies that happen to have a schedule |
| **luxury** | pale stone and its darkest shade, light Roman letters in the middle, one precious thing larger than the phone | jewelry, watches, art, hotels, perfume, private service | bargains, long lists |
| **soft** | a warm field, round letters, one large rounded sheet | pets, care, sleep, family, gentle habits | alarms, trading, sport |
| **playful** | bright fields, soft fat letters, photographs cut out like stickers | children, learning, games, parties | money, health, bad news |
| **brutalist** | concrete grey, black rules, type too big for the page, one signal color | second-hand, skate, music, zines, tools for people who hate fuss | care, medicine, anyone in distress |
| **retro** | a 1974 diner: turquoise, four hot stripes, fat italic letters | food, bars, cinemas, radio, bowling | banking, medicine |
| **technical** | the grey-green of a display, near-black ink, exact charts and tables, one orange | energy, money, servers, sensors, transit, training data | children, food, comfort |
| **atmospheric** | the sky at the hour the app is opened, large quiet figures on it | sleep, weather, breathing, journals, slow travel | tables, shopping, hurry |
| **bold** | one bright field, dark ink, things as large as they are good | food, groceries, shops, markets, plants | products without good photographs |
| **sporty** | loud color, figures as tall as the phone allows | running, cycling, live scores, timers | rest, medicine, long reading |

If the project already has a design system, that is the style.

Two words at once: the second one names the color set or the mood, not a second style. "Dark brutalist" is Brutalist by night. "Playful luxury" is a contradiction: ask which one leads.

## In Flutter

The code is in [`flutter/styles/`](flutter/styles/), one file per style, and rests on `look.dart` and `parts.dart` in [`flutter/look/`](flutter/look/). One command copies the style, that folder and the pictures into the project, and fetches the fonts:

```sh
dart <skill folder>/scripts/flutter/bin/start.dart --style minimalist floor_lamp
```

Then the whole app is dressed:

```dart
MaterialApp(
  theme: Minimalist.light().theme,
  darkTheme: Minimalist.dark().theme,
  home: const HabitsScreen(),
)
```

That sets Flutter's own buttons, fields, switches, tabs, sheets and rows. In a screen, `Look.of(context)` has the rest: `field`, `ink`, `soft`, `line`, `signal`, and the five sizes of type, `figure`, `headline`, `title`, `body` and `label`. Write no color and no font size in a screen.

| Style | Fonts it brings | Color sets |
| --- | --- | --- |
| minimalist | `"Host Grotesk" 400,500` | `black`, `blue`, `pine` |
| editorial | `"Libre Caslon Condensed" 500` and `Newsreader 400,600` | `pink`, `sky`, `lime` |
| swiss | `Archivo 500,700` | `red`, `yellow`, `blue` |
| luxury | `Bellefair 400` and `"Hanken Grotesk" 400` | `blush`, `sage`, `ice` |
| soft | `"Zen Maru Gothic" 500,700` | `apricot`, `butter`, `sky` |
| playful | `"Sour Gummy" 600,800` | five fields: `0` sky, `1` sun, `2` coral, `3` grass, `4` lilac |
| brutalist | `"Dela Gothic One" 400` and `"Martian Mono" 400` | `concrete`, `white`; signal `green`, `orange`, `cyan` |
| retro | `Shrikhand 400` and `Jost 500` | `turquoise`, `avocado` |
| technical | `B612 400,700` | `lcd`, `steel`, `sand` |
| atmospheric | `"Instrument Sans" 400,500,600` | `morning`, `fog`; your photograph decides |
| bold | `Parkinsans 500,800` | `yolk`, `leaf`, `sky` |
| sporty | `"Sofia Sans Extra Condensed" 900` and `"Sofia Sans" 500,700` | `pink`, `ice`, `lilac` |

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

**Swiss** is a grid you can feel.
- Everything starts on the left. Small facts stand in the first of four columns, large ones run through the other three, on one baseline.
- The photograph is printed in two colors, the field and near-black ([`duotone.dart`](flutter/styles/swiss/duotone.dart)), and its sky fades into the field, so the picture has no edge.
- What differs is turned over: a closed pass is a white bar across the red page.
- Never: a second color, centered text, a round corner, a shadow.

**Luxury** is one thing and silence around it.
- The thing is wider than the phone and runs off both sides. The photograph has to be flawless: museums give away the best ones ([`pictures.md`](pictures.md)).
- Words stand in the middle, few, in light Roman letters. Small text is a plain sans.
- The words are dry facts: the year, the maker, the material, the real height in centimeters.
- Never: gold letters, black and gold, "exquisite", "exclusive", a price in red.

**Soft** has a real color and nearly black ink. Pale is not soft.
- One sheet with corners of 30 rises from the bottom, and the animal or the person lies on its edge.
- Charts are made of the same shape: thick bars with round ends, the chosen one dark.
- It talks like a friend who knows the facts: "Miso is full until six."
- Never: a glow, a blurred blob, a pressed-in button, lavender with mint.

**Playful** is large, round and flat.
- Things are stickers: a white edge of even width, tilted 3 to 10 degrees ([`sticker.dart`](flutter/styles/playful/sticker.dart)).
- One field to a screen, the next screen takes the next one.
- Controls are 68 high, letters 40 and up. Few words, lower case for things to spell.
- Never: shiny buttons with a thick bottom edge, confetti, a mascot.

**Brutalist** is honest, not broken.
- The name runs from edge to edge. Below it, cells of unequal size with black rules of 3 pt, one raw thing in each, the price as large as a headline.
- The button is a slab across the whole foot of the screen ([`slab.dart`](flutter/styles/brutalist/slab.dart)). It holds the only signal color.
- A pale thing stands on black, a black thing on concrete or white. By night the cells stay lit.
- Never: text over text, a blinking thing, a control that doesn't look like one.

**Retro** makes the decoration do the work.
- The stripes are rows you can tap, mustard, orange, tomato, brown, in that order, and lunch stands on the top one.
- Shrikhand for names and prices on buttons, Jost for everything one has to read.
- Never: fake grain, a sunburst, a worn edge, neon on black. That is another decade.

**Technical** earns its look with exact numbers.
- One reading at 88 to 112 pt with its unit on the same baseline.
- Charts have an axis, a scale and a mark for now. Tables have heads, and figures line up on the right.
- Orange means now, or the one row that stands out. Nothing else is orange.
- Never: a glowing line, a gauge, green on black.

**Atmospheric** looks the way the window does.
- One photograph of the sky, edge to edge, with nothing laid over it: no tint, no blur, no panel. Its calm part lies where the text goes, and its horizon stays at one height on every phone.
- The hour chooses between light and dark, not the setting: a morning screen is light, an evening screen dark, each with its own photograph.
- Figures of 110 to 152 at weight 400, their units small on the same baseline. Charts stand straight on the photograph.
- Never: a drawn moon, stars, frosted glass, two photographs on a screen.

**Bold** lets the things bring every color.
- They are photographed from straight above and cut out along their own edge. The first is as wide as the phone and runs off its right side, on its own screen half as wide again.
- The first name is as wide as the screen. No cards: things stand on the field, words beside them.
- One filled button per view, the others outlined. A choice shows its full price, an extra shows the difference.
- Never: a photo in a rounded rectangle with a caption, a second bright color, badges, stars.

**Sporty** is read out of breath.
- The main figure is 200 to 260 pt, the next 100, three in a row 56. Its name stands under it in lower case: "per kilometre".
- A real map in shades of the field, or a plain field. Figures and map share the screen side by side, without a panel.
- Buttons are 68 high and full width: they are pressed with a wet thumb. When it is over, field and ink change places.
- Never: orange or acid green, rings, gauges, thin type.
