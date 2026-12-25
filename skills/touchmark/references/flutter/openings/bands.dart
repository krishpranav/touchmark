import 'package:material_ui/material_ui.dart';

import '../look/look.dart';
import '../look/parts.dart';

/// Bands: a short list in which every row is a poster in its own color.
///
/// Good for two to six things people know by sight. Where the bands differ in
/// color, each thing leans over the top of its own, so the rows hold together.
/// On one plain ground that would be a pile, so there each keeps to its row.
class Bands extends StatelessWidget {
  const Bands({required this.onOpen, super.key});

  final ValueChanged<String> onOpen;

  static const _rows = [
    _Bird('House sparrow', '3 seen, 08:10', 'sparrow', .50),
    _Bird('Rainbow lorikeet', '12 seen, 08:42', 'lorikeet', .56),
    _Bird('Blue macaw', '1 seen, 09:15', 'macaw', .48, isCut: true),
  ];

  static const _heading = 176.0;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final size = MediaQuery.sizeOf(context);
    final top = MediaQuery.paddingOf(context).top;
    Widget band(int index) => _Band(
      _rows[index],
      pair: look.pairAt(index),
      height: (size.height - top - _heading) / _rows.length,
      onTap: () => onOpen(_rows[index].name),
    );
    final heading = look.fillOn(look.pairAt(0));
    return Field(
      top: heading.field,
      color: look.pairAt(_rows.length - 1).field,
      rest: band(_rows.length - 1),
      children: [
        ColoredBox(
          color: heading.field,
          child: Padding(
            padding: EdgeInsets.fromLTRB(look.margin, 14, look.margin, 72),
            child: Text(
              '16 birds before breakfast',
              textScaler: headlineScaler(context),
              style: look.headline.copyWith(color: heading.ink),
            ),
          ),
        ),
        for (var index = 0; index < _rows.length - 1; index++) band(index),
      ],
    );
  }
}

class _Bird {
  const _Bird(
    this.name,
    this.seen,
    this.file,
    this.width, {
    this.isCut = false,
  });

  final String name;
  final String seen;
  final String file;

  /// How much of the screen's width the picture takes.
  final double width;

  /// Whether the photo ended before the bird did. That side has to stand
  /// against the edge of the screen.
  final bool isCut;
}

class _Band extends StatelessWidget {
  const _Band(
    this.bird, {
    required this.pair,
    required this.height,
    required this.onTap,
  });

  final _Bird bird;
  final Pair pair;
  final double height;
  final VoidCallback onTap;

  static const _lean = 46.0;
  static const _air = 12.0;
  static const _nameSize = .73; // Of a headline: a name has half the width.

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final isPlain = look.pairs.isEmpty;
    final isWhole = isPlain || isTextLarge(context);
    return Material(
      color: pair.field,
      shape: isPlain ? Border(top: look.rule) : null,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: height),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                right: isPlain && !bird.isCut ? look.margin : 0,
                top: isPlain ? _air : -_lean,
                bottom: 0,
                width: width * (isTextLarge(context) ? .36 : bird.width),
                child: FittedBox(
                  alignment: Alignment.bottomRight,
                  fit: isWhole ? BoxFit.contain : BoxFit.fitWidth,
                  clipBehavior: Clip.none,
                  child: Image.asset(
                    'assets/objects/${bird.file}.webp',
                    excludeFromSemantics: true,
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  look.margin,
                  24,
                  width * (isTextLarge(context) ? .3 : bird.width),
                  24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      bird.name,
                      textScaler: headlineScaler(context),
                      style: look.headline
                          .sized(look.headline.fontSize! * _nameSize)
                          .copyWith(color: pair.ink),
                    ),
                    const SizedBox(height: 6),
                    Text(bird.seen, style: look.body.copyWith(color: pair.ink)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
