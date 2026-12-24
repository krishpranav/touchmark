# Touchmark

**A design skill for coding agents that build mobile screens. Made, not generated.**

A touchmark is the maker's mark stamped into pewter. This one is for app screens: native navigation and controls, one clear job per screen, a look that belongs to your app, and UI code you would be happy to maintain.

![Nine screens: a chair shop, a bird log, an energy meter, a parking timer, a cake shop, a weather app, a cinema ticket, a food menu and a running app](skills/touchmark/references/openings.jpg)

Every screen shows one real thing, big, in a layout people already know, in one confident look. All of the above are working Flutter code in [`examples/gallery`](examples/gallery).

> **Early version (0.3).** Flutter has a full guide, working code for seven openings, three looks and a preview tool. The other frameworks have the rules and the design guides. The linter and published test results are still to come.

## Install

```sh
npx skills add krishpranav/touchmark
```

Add `-g` to install it for every project. As a Claude Code plugin:

```
/plugin marketplace add krishpranav/touchmark
/plugin install touchmark@touchmark
```

## Use

Describe the screen you want, or name the skill:

```
Use touchmark to build a workout history screen in SwiftUI
Use touchmark to redesign lib/features/profile
Use touchmark to audit app/src/main/java/com/example/checkout
```

## What it covers

| Framework | Platforms |
| --- | --- |
| SwiftUI, UIKit | iOS |
| Jetpack Compose, Android Views (Kotlin or Java) | Android |
| Flutter | iOS and Android |
| React Native, Expo | iOS and Android |

- **The Floor:** ten rules no screen may break, including touch targets, text that scales, safe areas, system back, screen reader names, dark mode, and loading, empty and error states.
- **The tells:** the defaults that make a screen look generated, each with something better to do.
- **The code:** a standard for the UI layer that follows your project's own architecture.
- **The guides:** how to find a design, layouts for common screens, what people want from each kind of app, and where to get real pictures.
- **The openings:** nine ways to put one real thing on a first screen, with colors and typefaces that work.
- **The library:** 52 things cut out of their photographs and 17 places and skies, all free of conditions (CC0), so a screen has something real on it from the first try.
- **The looks:** Daybreak, Larder and Homestretch, each with a picture, colors, type, parts and voice.
- **The check:** real captures on a small phone, on Android and at the largest text size, then a reviewer that sees only the pictures.

## Planned

- A linter for Swift, Kotlin, Java, Dart and TypeScript
- More looks
- Full guides and a preview for Swift, Kotlin and React Native
- Side-by-side results, with and without the skill

## Credits

Inspired by [Hallmark](https://github.com/Nutlope/hallmark), which does this for the web. Touchmark is an independent project and is not affiliated with it.

Photographs are from Wikimedia Commons and the map is from OpenStreetMap. Their authors and licenses are listed for [the library](skills/touchmark/library/CREDITS.md), for [the looks](skills/touchmark/references/looks/CREDITS.md) and for [the examples](examples/gallery/CREDITS.md).

## License

[MIT](LICENSE) for the code and the text. The photographs, the map and the typefaces keep their own licenses.
