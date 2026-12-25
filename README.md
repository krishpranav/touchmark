<p align="center">
  <picture>
    <source media="(prefers-reduced-motion: reduce)" srcset="docs/images/hero.jpg">
    <img src="docs/images/hero.webp" width="100%" alt="The command /touchmark:flutter, followed by one word after another: retro, minimalist, brutalist, luxury and eight more. With each word, the phone beside it shows a different app in that style.">
  </picture>
</p>

<h1 align="center">Touchmark</h1>

<p align="center">
  <b>Say one word. Get an app people remember.</b><br>
  A design skill for coding agents like Claude Code. Flutter first.
</p>

<p align="center">
  <a href="#pick-a-word">Twelve styles</a> &nbsp;·&nbsp;
  <a href="#try-it">Try it</a> &nbsp;·&nbsp;
  <a href="#the-honest-part">The honest part</a>
</p>

<br>

## You already know this app

Imagine asking an AI for a retro bakery app. Don't scroll yet. Picture it.

Cream background? Boxes with borders? A row of filters, and an emoji where the bread should be?

We asked Claude Haiku, a small model. Then we installed Touchmark and asked the same model for the same thing.

<table align="center">
  <tr>
    <th>Without</th>
    <th>With Touchmark</th>
  </tr>
  <tr>
    <td><img src="docs/images/built/bakery-without.webp" width="300" alt="A bakery app on cream: a striped awning, four filter buttons, bordered cards with small emoji of bread, eight time buttons, a name field and a pale order button"></td>
    <td><img src="docs/images/built/bakery-with.webp" width="300" alt="A bakery app on turquoise: Birthday layers in fat italic letters, a large photo of a cake with sprinkles on a blue stand, its price, and mustard and orange stripes with the next cakes"></td>
  </tr>
</table>

The left one isn't broken. It even asks for your name. You've just seen it a hundred times.

The right one makes you want cake.

## Why they all look alike

Left alone, an agent gives you the average of every app it has seen. Nobody hates the average. Nobody remembers it either.

Touchmark holds it to three rules:

1. **Show the real thing.** If the app is about cake, show cake.
2. **Make it big.** One thing you notice first, not six things of the same size.
3. **Commit.** One look, all the way down to the error message.

That's the whole idea. What's left is choosing how it should feel.

## Pick a word

Each one is a complete style, with its own type, colors and manners. Click any of them to see more of it.

<p align="center">
  <a href="skills/touchmark/references/styles/retro.jpg"><img src="docs/images/styles/retro.webp" width="32.5%" title="Food, bars, cinemas, radio" alt="Retro: a burger, fries and a drink on mustard, orange and tomato stripes"></a>
  <a href="skills/touchmark/references/styles/minimalist.jpg"><img src="docs/images/styles/minimalist.webp" width="32.5%" title="Timers, habits, one-purpose tools" alt="Minimalist: a porcelain teapot on plain white"></a>
  <a href="skills/touchmark/references/styles/brutalist.jpg"><img src="docs/images/styles/brutalist.webp" width="32.5%" title="Second-hand, music, zines" alt="Brutalist: a motorcycle in a cell with a thick black rule"></a>
  <a href="skills/touchmark/references/styles/luxury.jpg"><img src="docs/images/styles/luxury.webp" width="32.5%" title="Jewelry, art, hotels" alt="Luxury: a gold watch with pearls on pale pink stone"></a>
  <a href="skills/touchmark/references/styles/playful.jpg"><img src="docs/images/styles/playful.webp" width="32.5%" title="Children, learning, games" alt="Playful: a birthday cake cut out like a sticker, on green"></a>
  <a href="skills/touchmark/references/styles/swiss.jpg"><img src="docs/images/styles/swiss.webp" width="32.5%" title="Stations, museums, architecture" alt="Swiss: a mountain printed in red and black"></a>
  <a href="skills/touchmark/references/styles/soft.jpg"><img src="docs/images/styles/soft.webp" width="32.5%" title="Pets, care, family" alt="Soft: a grey and white cat lying on apricot"></a>
  <a href="skills/touchmark/references/styles/bold.jpg"><img src="docs/images/styles/bold.webp" width="32.5%" title="Food, shops, markets" alt="Bold: a bowl of bibimbap running off a bright yellow field"></a>
  <a href="skills/touchmark/references/styles/technical.jpg"><img src="docs/images/styles/technical.webp" width="32.5%" title="Energy, money, sensors" alt="Technical: a bar chart of prices on display green"></a>
  <a href="skills/touchmark/references/styles/editorial.jpg"><img src="docs/images/styles/editorial.webp" width="32.5%" title="Stories, travel, recipes" alt="Editorial: tiny skaters on a frozen lake under pink paper"></a>
  <a href="skills/touchmark/references/styles/sporty.jpg"><img src="docs/images/styles/sporty.webp" width="32.5%" title="Running, cycling, live scores" alt="Sporty: a blue sneaker stepping into hot pink"></a>
  <a href="skills/touchmark/references/styles/atmospheric.jpg"><img src="docs/images/styles/atmospheric.webp" width="32.5%" title="Sleep, weather, journals" alt="Atmospheric: a pale morning sky over calm water"></a>
</p>

Can't decide? Leave the word out. Touchmark picks what suits your app and tells you what else would have worked.

## Now watch what the word does

Here is one reminder form, four times. **Not one line of the screen's code is different.** The first wears Flutter's default theme. The others wear Swiss, Soft and Retro.

<p align="center"><img src="docs/images/same-form.webp" width="100%" alt="The same reminder form four times: in Flutter's pale purple default, then white on red, then dark plum on apricot with round corners, then dark brown on turquoise with fat italic letters"></p>

In your app, that comes down to two lines:

```dart
MaterialApp(
  theme: Retro.light().theme,
  darkTheme: Retro.dark().theme,
  home: const ReminderScreen(),
)
```

Buttons, text fields, switches, tabs and sheets all follow. If you change your mind next week, change the word.

## It checks its own work

Touchmark draws every screen before you see it: light and dark, on a small phone, on Android, and with very large text. Then it gets out the ruler.

It even caught us. This macaw sat in our own examples, and we hadn't noticed that its left side was cut off dead straight:

<p align="center"><img src="docs/images/caught.webp" width="100%" alt="The same row of a bird app, twice. On the left, a red bar marks where the macaw's body ends in a straight line. On the right, the macaw is mirrored, so that side meets the edge of the screen."></p>

> **cut-side:** a cut-out has a straight left side in the open; let it run off the screen there, stand it on an edge, or take another

So we turned the bird around.

It also finds text three points off the margin, a lonely word on the last line, a price hidden under a button, and a black chair lost on a black screen. You can point it at any screen of your own:

```dart
import 'preview.dart';

void main() => previewTest('reminders', app: (_) => const MyApp());
```

## Try it

In Claude Code:

```
/plugin marketplace add krishpranav/touchmark
/plugin install touchmark@touchmark
```

Then say what you want:

```
/touchmark:flutter retro burger menu
```

That's the one you'll use most. Four more, for other moments:

| Type this | When |
| --- | --- |
| `/touchmark:flutter-design watch repair` | You don't know yet how it should feel. See your app in three looks, then pick one. |
| `/touchmark:flutter-redesign lib/cart` | You're tired of a screen. It gets a new look, and every button, field and route stays. |
| `/touchmark:flutter-audit lib/cart` | You want to know what's wrong with it, worst first. Nothing gets changed. |
| `/touchmark:flutter-preview lib/cart` | You want to see it everywhere at once: light, dark, small phone, huge text. |

<details>
<summary><b>I use another agent</b></summary>

<br>

```sh
npx skills add krishpranav/touchmark
```

There are no slash commands then, so ask in a sentence: "Use touchmark to build a retro burger menu in Flutter", or "Use touchmark to redesign lib/cart."

</details>

<details>
<summary><b>I want to write screens myself, in the same style</b></summary>

<br>

Ask the look for what you need instead of typing colors and font sizes. Then your screen fits all twelve styles:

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

Every style has other colors ready too, such as `Minimalist.light(Minimalist.pine)`. They're all listed in [`styles.md`](skills/touchmark/references/styles.md).

</details>

## The honest part

Here are two more screens by the same small model. Nobody touched them up. The second one has a mistake in it. Can you find it?

<table align="center">
  <tr>
    <th>"swiss bike rental"</th>
    <th>"minimalist habit tracker"</th>
  </tr>
  <tr>
    <td><img src="docs/images/built/bike.webp" width="300" alt="A bike rental app: 12 min in huge white letters on red, the cost so far, a bicycle standing where red meets white, and a red button, End ride and lock bike"></td>
    <td><img src="docs/images/built/habits.webp" width="300" alt="A habit tracker in black and white: a huge 11, days in a row, two iron dumbbells, a habit called Strength, three more habits, and a white button that says Mark walk done"></td>
  </tr>
</table>

<details>
<summary><b>Show me the mistake</b></summary>

<br>

The habit is called Strength, but the button says "Mark walk done". The agent renamed one and forgot the other. The skill now tells it to read every word again at the end.

</details>

So, before you install it:

- **Expect to go a round or two.** The first try isn't always the best one. On our first bakery, the bread had a cut-off edge. That's how we found a gap in our check, and the cake above is from the run after we fixed it.
- **Give it a few minutes.** The bakery took about five, against two without Touchmark. Checking its own work takes time.
- **Flutter is ready, the rest isn't.** Flutter has twelve styles, seven layouts and the checks, all as code. SwiftUI, UIKit, Compose, Android Views and React Native only get the design guide so far.
- **The screens in the banner are ours.** We made them for this repo, to show your agent what good looks like.
- **No physical phones yet.** Every picture here comes from Flutter's own renderer.

## Your turn

You've read this far, so you probably have an app in mind.

What's the word for it?

<br>

---

<sub>Inspired by <a href="https://github.com/Nutlope/hallmark">Hallmark</a>, which does this for websites. Touchmark is a separate project and isn't affiliated with it. Code and text are under the <a href="LICENSE">MIT license</a>. The photos come from Wikimedia Commons and the Cleveland Museum of Art, the map data from <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors. They and the typefaces keep their own licenses. Everyone is named in the credits for <a href="skills/touchmark/library/CREDITS.md">the library</a>, <a href="skills/touchmark/references/CREDITS.md">the styles</a>, <a href="examples/gallery/CREDITS.md">the examples</a> and <a href="docs/images/CREDITS.md">this page</a>.</sub>
