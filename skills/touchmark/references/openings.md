# Openings

An opening is how the big thing sits on the first screen. **Open [`openings.jpg`](openings.jpg) with your eyes, not this table,** and take the one that suits what you have to show. They are the level to reach in looks. They say little, so that you see how the thing sits: your screen answers every question people come with, as [`design.md`](design.md) asks. Each wears a field, an ink and a typeface of its own there, and works in every one of the [styles](styles.md) too.

| Opening | What it does | Takes well to | Needs |
| --- | --- | --- | --- |
| **Behind** | a figure as wide as the screen, the thing standing in front of it | one thing with one number: a price, days left, a size | a cut-out with a clear outline |
| **Bands** | each row is a poster in its own color, its thing leaning over the row above | two to six things people know by sight: pets, plants, dishes, birds, places | one cut-out per row, all of one kind, none cut off at the left or the top |
| **Beside** | an amount, what it is made of, and a tall thing standing next to the list | money, energy, doses, time that adds up; what the amount is for is the thing | a tall cut-out; three to five short rows |
| **Ground** | two fields meet, and the thing stands where they do | something in use now: parked, rented, growing, playing | a cut-out that can stand |
| **Pages** | one thing to a page, the next one in sight | choosing one of a few by looking | two or more cut-outs |
| **Window** | a photograph of the place from edge to edge, words where it is calm | weather, travel, rest, a time of day | a photograph with a quiet part |
| **Wall** | one fact as wide as the screen, the others around it in ordinary type | times, seats, scores, words: nothing to photograph | one short fact that comes first, and three or more that help to act on it |
| **Counter** | the thing larger than the screen, running off its side, names beside it | food, shops, anything sold by its looks | a cut-out seen from above |
| **Route** | a map fills the screen, the figures stand on it | runs, rides, deliveries, journeys | real map data |

In Flutter, each has working code to start from: `behind.dart`, `bands.dart`, `beside.dart`, `ground.dart`, `pages.dart`, `window.dart` and `wall.dart` in [`flutter/openings/`](flutter/openings/). They take all colors and type from the look, so they fit any style as they are. The cut-out, the big line of type and the pinned button are in [`parts.dart`](flutter/look/parts.dart). Read the one you take and `parts.dart`, not all of them. Counter and Route have no file. They are described below.

**Make it yours.** Keep the arrangement and the sizes. If you took a style, it brings the colors and the type, and you can skip the rest of this page but "What goes wrong". If you write your own look, the typeface and the first field are already taken by the example, so every app that copies them looks like every other:

| Opening | Taken: choose another |
| --- | --- |
| Behind | vermilion, Big Shoulders with Rethink Sans |
| Bands | a navy heading, then marigold; Gabarito |
| Beside | mint, Funnel Display |
| Ground | lilac on violet, Familjen Grotesk |
| Pages | sky, then rose; Unbounded |
| Window | pale blue, Schibsted Grotesk |
| Wall | ultramarine, League Gothic |

**What goes wrong with each:**

- **Behind:** the thing may hide a tenth of a figure, never a part that tells one letter from another. A word with g, j, p, q or y in it stands clear above the thing. The figure has its full color, not a faded one.
- **Bands:** the thing takes about half the width and reaches into the row above; smaller, and it is a list with stickers. A row says the name and one fact. What to do about it, and everything else, waits on the next screen.
- **Beside:** the thing is as tall as the list or taller, and stands on something: the button, a line, the edge.
- **Ground:** the thing really stands: its feet or wheels are a little below the line.
- **Pages:** the next one shows at the edge, or nobody knows there is one.
- **Window:** words only where the photograph is calm. If there is no such place, take another photograph, not a dark veil.
- **Wall:** one line at that size, never two, or it is a poster. Above it what it is, below it the facts with their names, then rows of what happens when, each with a detail that helps.
- **All:** what scrolls stops below the clock.

**Counter, in measures.** The first thing is as wide as the phone and starts at 15% of the width, so it runs off the right side; its name stands above it from margin to margin. The others are two thirds as wide with a quarter off the side, words on the left. On its own screen the thing is 1.4 times the width and leaves by three sides. Two shadows, both a dark shade of the field: one wide and soft, one tight. Bold is made for it.

**Route, in measures.** Real streets in two shades of the field, without names, the main water in ink. Turn the map so the route runs along the long side of its space. What is done is a line of 5 to 6, what lies ahead 2, and the person a dot of 26. Figures stand beside the route, on the field, not in a panel. Sporty is made for it.

**One opening per screen.** The rest of the screen is quiet: text on the field, hairlines, one filled button. The next screen in the same app takes another opening with the same type and colors.

## The field

One strong color from edge to edge. Take it from the thing: its opposite on the color wheel makes it jump, its own second color makes it belong. A yellow car on lilac, a black chair on vermilion.

These pairs read at the contrast given. Ink is for text, and for the filled button with the field as its label:

| Field | Ink | |
| --- | --- | --- |
| vermilion `#EB3F16` | `#250802` | 4.7 |
| marigold `#FFC629` | `#2B1600` | 11 |
| leaf `#B9E26B` | `#13260A` | 11 |
| mint `#9FE8C9` | `#04291D` | 11 |
| sky `#7FD6FF` | `#05263B` | 9 |
| lilac `#C7B5FF` | `#21104F` | 9 |
| hot pink `#FF8FB8` | `#3D0620` | 7 |
| rose `#FFB3C9` | `#3A0716` | 9 |
| ultramarine `#1C2BD9` | `#FFE3D6` | 7 |
| navy `#14305E` | `#FFFFFF` | 13 |
| bottle `#0F4A34` | `#D8F5C8` | 9 |
| oxblood `#5A0F1E` | `#FFD9C2` | 10 |

**Dark mode** swaps the two: the ink becomes the field and the field becomes the ink. The thing stays as it is and is lit from behind instead of throwing a shadow, or a black chair is lost on a black field. A Window gets a second photograph, taken at night, or the same one 45% darker with light words.

## The typeface

One family with a voice, in two weights, plus a narrow one when a figure has to be tall.

| Voice | Families |
| --- | --- |
| tall and loud, for figures | Big Shoulders 800, League Gothic, Alumni Sans 800, Sofia Sans Extra Condensed 900 |
| round and friendly | Gabarito, Parkinsans, Reddit Sans |
| cheerful, for headlines only | Winky Sans 800, Bagel Fat One |
| wide and festive | Unbounded, Funnel Display, Zalando Sans Expanded |
| plain, with character | Familjen Grotesk, Rethink Sans, Radio Canada Big, Host Grotesk, Darker Grotesque 900 |
| solid, like a newspaper | Schibsted Grotesk, Chivo 900 |
| quiet at large sizes | Instrument Sans |

Look further when none fits. These are on every generated screen already: Inter, Poppins, DM Sans, Space Grotesk, Playfair Display, Fraunces, Bricolage Grotesque.
