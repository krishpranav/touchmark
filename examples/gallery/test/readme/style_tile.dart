import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:touchmark_gallery/food/bowl.dart';
import 'package:touchmark_gallery/food/menu.dart';
import 'package:touchmark_gallery/look/look.dart';
import 'package:touchmark_gallery/look/parts.dart';
import 'package:touchmark_gallery/styles/playful/sticker.dart';
import 'package:touchmark_gallery/styles/retro/retro.dart';
import 'package:touchmark_gallery/styles/swiss/duotone.dart';
import 'package:touchmark_gallery/styles/technical/price_chart.dart';
import 'package:touchmark_gallery/styles/technical/tariff.dart';

/// One style as a small poster: its name in its own type, and one real thing.
class StyleTile extends StatelessWidget {
  const StyleTile(this.style, {super.key});

  final String style;

  static const size = Size(420, 300);
  static const _wordSize = 50.0;

  /// The gallery shows no sneaker, so it comes straight from the library.
  static final sneaker = FileImage(
    File('../../skills/touchmark/library/objects/sneaker.webp'),
  );

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final name = '${style[0].toUpperCase()}${style.substring(1)}';
    return Material(
      color: look.field,
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          ..._thing(look),
          Positioned(
            left: 26,
            top: 20,
            child: Text(
              name,
              style: look.headline
                  .sized(_wordSize)
                  .copyWith(color: look.ink, height: 1.1),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _thing(Look look) => switch (style) {
    'minimalist' => [
      const Positioned(
        right: 34,
        bottom: 0,
        height: 204,
        child: Cutout(
          AssetImage('assets/objects/teapot.webp'),
          isStanding: true,
        ),
      ),
    ],
    'editorial' => [
      _photo(
        'assets/places/frozen_lake.jpg',
        height: 200,
        at: const Alignment(0, .36),
      ),
    ],
    'swiss' => [
      Positioned.fill(
        child: Duotone(
          shade: const Color(0xFF2B0305),
          paper: look.field,
          contrast: 1.7,
          lift: .16,
          child: Image.asset(
            'assets/places/peak_in_cloud.jpg',
            fit: BoxFit.cover,
            alignment: const Alignment(0, .1),
          ),
        ),
      ),
    ],
    'luxury' => [
      const Positioned(
        right: -26,
        top: 34,
        width: 290,
        child: Cutout(AssetImage('assets/objects/enamel_watch.webp')),
      ),
    ],
    'soft' => [
      const Positioned(
        right: 0,
        bottom: 0,
        width: 330,
        child: Cutout(
          AssetImage('assets/objects/grey_cat.webp'),
          isStanding: true,
        ),
      ),
    ],
    'playful' => [
      const Positioned(
        right: 30,
        bottom: 18,
        height: 210,
        child: Sticker('party_cake', tilt: 6),
      ),
    ],
    'brutalist' => _cell(look),
    'retro' => _counter(look),
    'technical' => [
      Positioned(
        left: 26,
        right: 26,
        top: 86,
        height: 204,
        child: FittedBox(
          child: SizedBox(
            width: 430, // As wide for its height as the space it gets.
            child: PriceChart(
              tariff: Tariff.sample,
              now: 19,
              read: 19,
              cheap: 25,
              cheapLength: 4,
              onRead: (_) {},
            ),
          ),
        ),
      ),
    ],
    'atmospheric' => [_photo('assets/sleep/dawn.jpg')],
    'bold' => [
      Positioned(
        right: -52,
        top: 52,
        child: Bowl(dish: menu.first, diameter: 296),
      ),
    ],
    'sporty' => [
      Positioned(right: 34, top: 0, height: 282, child: Cutout(sneaker)),
    ],
    _ => throw ArgumentError.value(style, 'style', 'has no tile'),
  };

  Widget _photo(
    String file, {
    double? height,
    Alignment at = Alignment.center,
  }) => Positioned(
    left: 0,
    right: 0,
    top: height == null ? 0 : null,
    bottom: 0,
    height: height,
    child: Image.asset(file, fit: BoxFit.cover, alignment: at),
  );

  List<Widget> _cell(Look look) => [
    Positioned(
      left: 0,
      right: 0,
      top: 92,
      bottom: 0,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: look.ink, width: 4)),
        ),
        child: const Padding(
          padding: EdgeInsets.fromLTRB(60, 14, 60, 14),
          child: Image(
            image: AssetImage('assets/objects/motorcycle.webp'),
            filterQuality: FilterQuality.medium,
          ),
        ),
      ),
    ),
  ];

  List<Widget> _counter(Look look) {
    const height = 20.0;
    final stripes = Retro.stripes;
    return [
      for (final (index, stripe) in stripes.indexed)
        Positioned(
          left: 0,
          right: 0,
          bottom: height * (stripes.length - 1 - index),
          height: height + .5,
          child: ColoredBox(color: stripe.field),
        ),
      Positioned(
        right: 26,
        bottom: height * stripes.length - 3,
        height: 178,
        child: const Cutout(
          AssetImage('assets/objects/burger_meal.webp'),
          isStanding: true,
        ),
      ),
    ];
  }
}
