---
name: touchmark
description: "Design skill for mobile app screens that look made, not generated. Covers SwiftUI, UIKit, Jetpack Compose, Android Views (Kotlin or Java), Flutter and React Native / Expo. Use when the user asks to build or design a new mobile screen, flow or app, or names Touchmark to redesign or audit an existing one. Not for websites."
license: MIT
metadata:
  author: krishpranav
  version: "0.1.0"
---

# Touchmark

Makes the mobile screens a coding assistant builds look made, not generated. Navigation and controls stay native to the platform. Personality comes from color, type, imagery, motion and one memorable element. The UI code is held to the same bar as the pixels.

This is an early version: the rules, the tells and the flow. It has no linter and no theme catalog yet, so never claim that either one ran.

## Flow

1. **Read the project first.** Find the framework, minimum OS versions, theme and tokens, navigation, architecture, and any `DESIGN.md`. What exists wins over anything below.
2. **Ask once, in one message:** who uses this screen and what they came to do, what real content it shows, and the tone. If the user says to go ahead, infer the answers and state them in one line. Never infer a fact such as a number, a review or a price.
3. **Plan before code.** Name the screen's one job, its primary action, where it sits in the navigation, its data states, and its signature: the one element a user would remember, made from the app's real content.
4. **Settle the look once per app.** Screens in one app must match. Reuse the project's design system. If there is none, choose colors for light and dark, type roles, spacing, corner radius and motion, then offer to save them in `DESIGN.md` so later screens follow them.
5. **Build** in the project's own framework, architecture and file conventions.
6. **Look at it.** Run the screen and capture it as described in Check. Fix what you see, then report what you checked and what you could not.

**Redesign** keeps every action, field, route, handler and analytics event; list them before you start and confirm them at the end. **Audit** reports findings with file and line, most serious first, and changes nothing.

## The Floor

These bind every screen. None can be waived.

1. **Touch targets** are at least 44 x 44 pt on iOS and 48 x 48 dp on Android. A small icon gets a larger hit area.
2. **Text scales** with the system setting, and the layout survives the largest size: rows grow, labels wrap, side-by-side items stack, and pinned bars never cover content.
3. **Insets are respected:** nothing important sits under the notch, status bar, home indicator, navigation bar or keyboard.
4. **System back works:** the iOS edge swipe and Android back, including predictive back.
5. **Every control has a name** for VoiceOver and TalkBack. Decorative images are hidden from them.
6. **Reduced motion is honored** with a fade or no animation, without losing the feedback.
7. **Colors come from tokens** with light and dark values. Text has 4.5:1 contrast; large text, icons and control edges have 3:1. Color is never the only signal.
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

- **Greeting header:** "Welcome back, John" with a waving hand above everything else. Open on the thing the user came for.
- **Stat tiles:** a 2 x 2 grid of icon, number and label. Show the one figure that matters, with its context.
- **Card soup:** every row in its own white rounded box with a shadow. Use native lists, separators and spacing; save the card for what is truly a separate object.
- **Purple to blue gradients,** glows and frosted panels behind ordinary content.
- **Five tabs and a floating center button.** Use three to five real destinations, and put creation where the platform puts it.
- **The wrong platform's controls:** iOS switches and chevrons on Android, or floating action buttons and ripples on iOS.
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

Capture the screen in light mode, in dark mode, and at the largest text size, on a small phone if one is available. Put the device settings back afterwards.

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
