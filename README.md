# Touchmark

**A design skill for coding agents that build mobile screens. Made, not generated.**

A touchmark is the maker's mark stamped into pewter. This one is for app screens: native navigation and controls, one clear job per screen, a look that belongs to your app, and UI code you would be happy to maintain.

> **Early version (0.1).** The rules, the list of AI tells and the build flow work today. The linter, themes and published test results are still to come.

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
- **The check:** real captures in light mode, dark mode and at the largest text size.

## Planned

- A linter for Swift, Kotlin, Java, Dart and TypeScript
- A small catalog of themes with light and dark palettes, type and motion
- Deeper guides for each framework and screen type
- Side-by-side results, with and without the skill

## Credits

Inspired by [Hallmark](https://github.com/Nutlope/hallmark), which does this for the web. Touchmark is an independent project and is not affiliated with it.

## License

[MIT](LICENSE)
