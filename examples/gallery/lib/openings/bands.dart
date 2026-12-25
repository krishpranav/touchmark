import 'package:material_ui/material_ui.dart';

import '../look/look.dart';
import '../look/parts.dart';

/// Bands: a short list in which every row is a poster in its own color.
///
/// Good for two to six things people know by sight. Each one leans over the
/// top of its band, so the rows hold together.
class Bands extends StatelessWidget {
  const Bands({required this.onOpen, super.key});

  final ValueChanged<String> onOpen;

  static const _rows = [
    _Bird('House sparrow', '3 seen, 08:10', 'sparrow', .50),
    _Bird('Rainbow lorikeet', '12 seen, 08:42', 'lorikeet', .56),
    _Bird('Blue macaw', '1 seen, 09:15', 'macaw', .48),
  ];

  static const _heading = 176.0;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final size = MediaQuery.sizeOf(context);
    final top = MediaQuery.paddingOf(context).top;
    return Field(
      top: look.fill,
      color: look.pairAt(_rows.length - 1).field,
      children: [
        ColoredBox(
          color: look.fill,
          child: Padding(
            padding: EdgeInsets.fromLTRB(look.margin, 14, look.margin, 72),
            child: Text(
              '16 birds before breakfast',
              textScaler: headlineScaler(context),
              style: look.headline.copyWith(color: look.onFill),
            ),
          ),
        ),
        for (final (index, bird) in _rows.indexed)
          _Band(
            bird,
            pair: look.pairAt(index),
            height: (size.height - top - _heading) / _rows.length,
            onTap: () => onOpen(bird.name),
          ),
      ],
    );
  }
}

class _Bird {
  const _Bird(this.name, this.seen, this.file, this.width);

  final String name;
  final String seen;
  final String file;

  /// How much of the screen's width the picture takes.
  final double width;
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

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final width = MediaQuery.sizeOf(context).width;
    return Material(
      color: pair.field,
      shape: look.pairs.isEmpty ? Border(top: look.rule) : null,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: height),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                right: 0,
                top: -_lean,
                bottom: 0,
                width: width * (isTextLarge(context) ? .36 : bird.width),
                child: FittedBox(
                  alignment: Alignment.bottomRight,
                  fit: isTextLarge(context) ? BoxFit.contain : BoxFit.cover,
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
                  width * (isTextLarge(context) ? .3 : .46),
                  24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      bird.name,
                      textScaler: headlineScaler(context),
                      style: look.headline.copyWith(
                        fontSize: 32,
                        color: pair.ink,
                      ),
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
