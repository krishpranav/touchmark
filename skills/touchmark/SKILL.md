---
name: touchmark
description: "Design skill for mobile app screens that look made, not generated. Covers SwiftUI, UIKit, Jetpack Compose, Android Views (Kotlin or Java), Flutter and React Native / Expo. Use when the user asks to build or design a new mobile screen, flow or app, or names Touchmark to redesign or audit an existing one. Not for websites."
license: MIT
metadata:
  author: krishpranav
  version: "0.6.0"
---

# Touchmark

Makes the mobile screens a coding assistant builds look made, not generated. Each one shows **one real thing, big, in a layout people already know, in one confident look.** Navigation and controls stay native to the platform, and the UI code is held to the same bar as the pixels.

Paths below start at this skill's folder.

## What people can ask for

| They say | It does | Follow |
| --- | --- | --- |
| `flutter <what for>` | builds a screen | the Build flow below |
| `flutter-design <the app>` | shows three looks, lets the person choose, and sets up the one they take | [`references/looks.md`](references/looks.md) |
| `flutter-redesign <file>` | gives a screen that exists a new look and layout, and keeps everything it can do | [`references/redesign.md`](references/redesign.md) |
| `flutter-audit <file>` | lists what is wrong with a screen, worst first, and changes nothing | the last part of [`references/redesign.md`](references/redesign.md) |
| `flutter-preview <file>` | renders a screen in every condition and shows it | "Look at it" in [`references/flutter/build.md`](references/flutter/build.md) |

As a Claude Code plugin these are commands: `/touchmark:flutter-design`. Everywhere else they are the same words after the skill's name, and plain sentences do too: "redesign the cart with Touchmark". Without a file or a purpose, ask for it and give two examples. If the project uses another framework than the one named, say so in one line and go on with the right one.

## Where to look

| Framework | Guide | Looks at its own screen with |
| --- | --- | --- |
| Flutter | [`references/flutter/build.md`](references/flutter/build.md) | the preview tool in `scripts/flutter/` |
| SwiftUI, UIKit, Compose, Android Views, React Native | the tables in this file | a simulator, emulator or device, see Check |

| Guide | Read it |
| --- | --- |
| [`references/design.md`](references/design.md) | always, before planning a screen |
| [`references/screens.md`](references/screens.md) | the entry for this kind of screen |
| [`references/categories.md`](references/categories.md) | the row for this kind of app |
| [`references/openings.md`](references/openings.md) and its picture | always: how the big thing sits, with fields and typefaces |
| [`references/styles.md`](references/styles.md) and its picture | always, unless the project has a design system: twelve of them, from minimalist to brutalist |
| [`library/objects.jpg`](library/objects.jpg), [`library/places.jpg`](library/places.jpg) | always: real things and places that come with the skill |
| [`references/pictures.md`](references/pictures.md) | when you use a picture, need another one, or need a map |
| [`references/review.md`](references/review.md) | once the screen has been rendered |

For Flutter, `scripts/flutter/` has tools that measure a rendered screen and read its code. For the other frameworks nothing checks itself. Never claim that a check ran when it didn't.

## Build flow

1. **Read the project.** Find the framework, minimum OS versions, theme and tokens, navigation, architecture, and any `DESIGN.md`. What exists wins over anything below.
2. **Settle the facts.** Who uses this screen, what they came to do, what real content it shows. If the request answers that, or says to go ahead, state your reading in one line and continue. Otherwise ask once, in one message. Never infer a fact such as a review, a price or a count of users.
3. **Find the design** with [`references/design.md`](references/design.md). **Open two pictures and look at them:** `references/openings.jpg` is the level to reach, `library/objects.jpg` is what you have to reach it with. Reading about them is not enough. Then write this to the user, before the first line of code:

   > **They want to know:** three to five questions, the most urgent first, each with the exact words that answer it on the first screen
   > **Shown big:** the one real thing, with the name of its picture
   > **Opening:** which one, and what changes in it for this app
   > **Style:** the one that was asked for, or the one that suits, with its color set; and one other that would suit too
   > **Main action:** one verb

4. **Get the real thing first.** Copy the pictures into the project's assets, or fetch and cut out your own, before the layout is written. An app about things you can photograph shows them: a count, an icon or a letter in a circle is not a stand-in. If nothing can be had, take the Wall.
5. **Settle the style once per app.** Reuse the project's design system. If there is none, take the style the person named, or choose one from [`references/styles.md`](references/styles.md). Screens in one app must match.
6. **Build** with the framework's guide, in the project's own architecture and file conventions.
7. **Look at it.** Render the screen, look, write down everything that is wrong, fix it all, and render again. The first render is never the one to ship.
8. **Have it judged** by someone who sees only the pictures, as [`references/review.md`](references/review.md) describes. Fix what comes back, render once more and look at it. This step is part of the work, also when every check passes.
9. **Report** what you built, what you checked, what you could not check, what is sample data, and which pictures need a credit or are placeholders.

## The Floor

These bind every screen. None can be waived.

1. **Touch targets** are at least 44 x 44 pt on iOS and 48 x 48 dp on Android. A small icon gets a larger hit area.
2. **Text scales** with the system setting, and the layout survives the largest size: rows grow, labels wrap, side-by-side items stack, no word breaks in the middle, and pinned bars never cover content. Only type that is already 28 pt or more may grow less.
3. **Insets are respected:** nothing important sits under the notch, status bar, home indicator, navigation bar or keyboard.
4. **System back works:** the iOS edge swipe and Android back, including predictive back.
5. **Every control has a name** for VoiceOver and TalkBack. Decorative images are hidden from them.
6. **Reduced motion is honored** with a fade or no animation, without losing the feedback.
7. **Colors come from tokens** with light and dark values. Text has 4.5:1 contrast; large text, icons and control edges have 3:1. That includes text on photos, and the clock. Color is never the only signal.
8. **Every region that loads data** has loading, empty, error and loaded states. The error says what happened and offers a way forward.
9. **Nothing is invented:** no made-up ratings, testimonials, user counts or statistics. Sample data lives in previews and is reported as sample data.
10. **Nothing is faked or hidden:** no success message without a real result. A paywall shows the price, the period, the renewal and a visible way out, with no plan chosen for the user.

### Where the Floor breaks, by framework

| Framework | Text that scales | Insets and keyboard | Back | Names and motion |
| --- | --- | --- | --- | --- |
| SwiftUI | text styles, or `.custom(_:size:relativeTo:)`; `@ScaledMetric` for sizes tied to text | safe areas by default; `safeAreaInset` for pinned bars | `NavigationStack`; do not hide the system back button to draw your own | `accessibilityLabel`; `accessibilityReduceMotion` |
| UIKit | `preferredFont(forTextStyle:)` or `UIFontMetrics`, with `adjustsFontForContentSizeCategory` | `safeAreaLayoutGuide`, `keyboardLayoutGuide` | `UINavigationController` and its swipe gesture | `accessibilityLabel`; `UIAccessibility.isReduceMotionEnabled` |
| Jetpack Compose | `sp` through `MaterialTheme.typography` | `enableEdgeToEdge()`, `Scaffold` padding, `imePadding()` | `BackHandler` only when the screen needs it | `contentDescription`, `semantics` |
| Android Views | `sp` in text appearances, never `dp` | `WindowInsetsCompat` | `OnBackPressedDispatcher`, not `onBackPressed()` | `contentDescription`, `labelFor` |
| Flutter | `Theme.of(context).textTheme`; never turn text scaling off | `SafeArea`; `Scaffold` resizes for the keyboard | `PopScope`, not the deprecated `WillPopScope` | `Semantics`, `tooltip`; `MediaQuery.disableAnimationsOf` |
| React Native | never `allowFontScaling={false}`; no fixed heights around text | `react-native-safe-area-context`; keyboard avoidance on every form | a native stack; handle Android hardware back in custom overlays | `accessibilityLabel`, `accessibilityRole`; Reanimated `useReducedMotion` |

APIs change. When the project's version is unclear, check its lockfile or build file and the official documentation instead of trusting this table.

## The tells

These are the defaults that make a screen read as generated. Use one only for a reason specific to this app, and tell the user the reason.

- **The poster with nothing on it:** a flat color, a large number, thin lines, one wide button. It is tidy and forgettable. Show the thing.
- **The front page:** several lines of giant type and no more facts than fit in them. It looks bold and answers nothing.
- **Nothing real on the screen:** a gradient, a drawing or an abstract shape where a photo, a map or a number belongs.
- **Data as sculpture:** a chart nobody has seen before, carved, melted or bent into an object. Use the chart people know.
- **Fake materials:** clay, bevels, paper grain, glass panels, inner shadows.
- **Everything pale:** soft grey, one teal, thin borders. Choose a field with a color and commit to it.
- **Greeting header:** "Welcome back, John" with a waving hand above everything else. Open on the thing the user came for.
- **Stat tiles:** a 2 x 2 grid of icon, number and label. Show the one figure that matters, with its context.
- **Card soup:** every row in its own white rounded box with a shadow. Use native lists, separators and spacing; save the card for what is truly a separate object.
- **Purple to blue gradients,** glows and frosted panels behind ordinary content.
- **Five tabs and a floating center button.** Use three to five real destinations, and put creation where the platform puts it.
- **The wrong platform's controls:** iOS switches and chevrons on Android, or floating action buttons and ripples on iOS.
- **Small capitals with wide spacing** above headings, words strung together with dots, arrows stuck to labels, a pill around every word, an icon in a tinted circle in front of every row.
- **Hand-drawn system parts:** custom back buttons, sheets, pickers and tab bars where a native one exists.
- **Emoji as icons,** or two icon sets on one screen. Use SF Symbols, Material Symbols or the project's own set.
- **Three swipeable onboarding slides** that explain the app. Let people do the first useful thing.
- **Everything the same size:** six similar font sizes and even spacing. Use few sizes with clear jumps, and group by distance.
- **Filler copy:** "Unlock your potential", "Get started", "Something went wrong". Name the action and the actual problem.
- **Motion on everything.** Animate a change of state or place, make it interruptible, and use haptics only to confirm something real.

**Mirror test:** if you swapped in another app's name, would the screen still fit? If so, change the part that is generic.

## The code

UI layer only. Follow the project's architecture, do not add a new one, and run its own formatter, linter and type checker.

- No raw colors, font sizes or spacing in a screen. They come from the theme.
- A screen reads as an outline of named parts. Split it when one part has its own job, not to reach a line count.
- Views show state and send events. Networking, storage and business rules live elsewhere.
- Model the screen's states as one type, so loading and error cannot both be true.
- Give each state a preview where the framework supports previews.
- Long lists are lazy, with stable keys from the data and never the index.
- Release what you start: controllers, listeners, timers and tasks.
- Never swallow an error or force a value that can be missing.
- Add no dependency for something the platform already does.

| Framework | Watch for |
| --- | --- |
| SwiftUI | `ForEach` over indices; `AnyView`; loading in `onAppear` where `.task` would cancel itself; `GeometryReader` where a stack or grid would do |
| UIKit | layout constants scattered through the controller; strong `self` captured in stored closures; cells that load images without cancelling on reuse |
| Jetpack Compose | no `modifier` parameter; state held too low to preview; `collectAsState` where `collectAsStateWithLifecycle` fits; lazy items without a `key` |
| Android Views | lists without `ListAdapter` and `DiffUtil`; styles repeated in layouts instead of the theme; a view binding kept after `onDestroyView` |
| Flutter | `_buildSection()` helpers where a widget class belongs; missing `const`; `context` used after an `await` without checking `mounted`; controllers never disposed |
| React Native | `ScrollView` with `map` for long lists; style objects created inline on every render; `any` in props; effects without cleanup |

## Check

**Flutter:** use the preview tool; the guide says how. It runs inside `flutter test`, so it works without a device and when the app itself can't be started.

**Everything else:** capture the screen in light mode, in dark mode, and at the largest text size, on a small phone if one is available. Put the device settings back afterwards.

**iOS Simulator**

```sh
xcrun simctl ui booted appearance dark
xcrun simctl ui booted content_size accessibility-extra-extra-extra-large
xcrun simctl io booted screenshot screen.png
```

**Android emulator or device**

```sh
adb shell cmd uimode night yes
adb shell settings put system font_scale 2.0
adb exec-out screencap -p > screen.png
```

Look at each image and answer: is the primary action obvious at a glance, is anything clipped, covered or too faint, and does it feel native to this platform? Then walk the Floor once more.

If the app cannot be run, say so plainly and list what still needs checking on a device. Never report a check that did not happen.
