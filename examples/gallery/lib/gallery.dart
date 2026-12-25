import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'food/food_app.dart';
import 'look/look.dart';
import 'look/parts.dart' show headlineScaler;
import 'run/run_app.dart';
import 'sleep/sleep_app.dart';
import 'styles/atmospheric/atmospheric.dart';
import 'styles/bold/bold.dart';
import 'styles/brutalist/brutalist.dart';
import 'styles/brutalist/lots.dart';
import 'styles/brutalist/wall_screen.dart';
import 'styles/editorial/editorial.dart';
import 'styles/editorial/front_screen.dart';
import 'styles/luxury/luxury.dart';
import 'styles/luxury/treasure.dart';
import 'styles/luxury/treasure_screen.dart';
import 'styles/minimalist/minimalist.dart';
import 'styles/minimalist/shelf_screen.dart';
import 'styles/playful/book_screen.dart';
import 'styles/playful/playful.dart';
import 'styles/retro/diner_screen.dart';
import 'styles/retro/retro.dart';
import 'styles/soft/cat_screen.dart';
import 'styles/soft/soft.dart';
import 'styles/sporty/sporty.dart';
import 'styles/style_app.dart';
import 'styles/swiss/mountain_pass.dart';
import 'styles/swiss/passes_screen.dart';
import 'styles/swiss/swiss.dart';
import 'styles/technical/house_screen.dart';
import 'styles/technical/technical.dart';

typedef _Style = ({String name, Look light, Look dark, Widget screen});

/// Twelve styles, each row dressed in its own. Tap one to open its screen.
class Gallery extends StatelessWidget {
  const Gallery({super.key});

  static final _styles = <_Style>[
    (
      name: 'Minimalist',
      light: Minimalist.light(),
      dark: Minimalist.dark(),
      screen: ShelfScreen(onSteep: (_) {}),
    ),
    (
      name: 'Editorial',
      light: Editorial.light(),
      dark: Editorial.dark(),
      screen: FrontScreen(onRead: (_) {}),
    ),
    (
      name: 'Swiss',
      light: Swiss.light(),
      dark: Swiss.dark(),
      screen: PassesScreen(
        passes: MountainPass.all,
        onOpen: (_) {},
        onWarn: () {},
      ),
    ),
    (
      name: 'Luxury',
      light: Luxury.light(),
      dark: Luxury.dark(),
      screen: TreasureScreen(treasure: Treasure.watch, onKeep: () {}),
    ),
    (
      name: 'Soft',
      light: Soft.light(),
      dark: Soft.dark(),
      screen: CatScreen(onFeed: () {}),
    ),
    (
      name: 'Playful',
      light: Playful.light(),
      dark: Playful.dark(),
      screen: BookScreen(onNext: () {}),
    ),
    (
      name: 'Brutalist',
      light: Brutalist.light(),
      dark: Brutalist.dark(),
      screen: WallScreen(onOpen: (Lot _) {}, onSell: () {}),
    ),
    (
      name: 'Retro',
      light: Retro.light(),
      dark: Retro.dark(),
      screen: DinerScreen(onOrder: (_) {}),
    ),
    (
      name: 'Technical',
      light: Technical.light(),
      dark: Technical.dark(),
      screen: const HouseScreen(),
    ),
    (
      name: 'Atmospheric',
      light: Atmospheric.light(),
      dark: Atmospheric.dark(),
      screen: const SleepApp(),
    ),
    (
      name: 'Bold',
      light: Bold.light(),
      dark: Bold.dark(),
      screen: const FoodApp(),
    ),
    (
      name: 'Sporty',
      light: Sporty.light(),
      dark: Sporty.dark(),
      screen: const RunApp(),
    ),
  ];

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Touchmark',
    debugShowCheckedModeBanner: false,
    home: AnnotatedRegion(
      value: MediaQuery.platformBrightnessOf(context) == Brightness.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: ListView(
          padding: EdgeInsets.zero,
          children: [
            for (final (index, style) in _styles.indexed)
              _Row(style, isFirst: index == 0),
          ],
        ),
      ),
    ),
  );
}

class _Row extends StatelessWidget {
  const _Row(this.style, {required this.isFirst});

  final _Style style;

  /// It makes room for the clock.
  final bool isFirst;

  static const _size = 40.0; // Of every name, whatever its style.

  @override
  Widget build(BuildContext context) {
    final isDark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    final look = isDark ? style.dark : style.light;
    final top = isFirst ? MediaQuery.paddingOf(context).top : 0;
    return Material(
      color: look.field,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => Dressed(
              light: style.light,
              dark: style.dark,
              child: style.screen,
            ),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, 11.0 + top, 20, 11),
          child: Text(
            style.name,
            textScaler: headlineScaler(context),
            style: look.headline
                .sized(_size)
                .copyWith(color: look.ink, height: 1.1),
          ),
        ),
      ),
    );
  }
}
