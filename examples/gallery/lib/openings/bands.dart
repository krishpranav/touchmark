import 'package:material_ui/material_ui.dart';

import 'parts.dart';

/// Bands: a short list in which every row is a poster in its own color.
///
/// Good for two to six things people know by sight. Each one leans over the
/// top of its band, so the rows hold together.
class Bands extends StatelessWidget {
  const Bands({required this.onOpen, super.key});

  final ValueChanged<String> onOpen;

  static const _rows = [
    _Bird(
      'House sparrow',
      '3 seen, 08:10',
      'sparrow',
      Color(0xFFFFC629),
      Color(0xFF2B1600),
      .50,
    ),
    _Bird(
      'Rainbow lorikeet',
      '12 seen, 08:42',
      'lorikeet',
      Color(0xFFFF8FB8),
      Color(0xFF3D0620),
      .56,
    ),
    _Bird(
      'Blue macaw',
      '1 seen, 09:15',
      'macaw',
      Color(0xFFB9E26B),
      Color(0xFF13260A),
      .48,
    ),
  ];

  static const _sky = Color(0xFF14305E);
  static const _heading = 176.0;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final top = MediaQuery.paddingOf(context).top;
    return Field(
      top: _sky,
      color: _rows.last.field,
      children: [
        ColoredBox(
          color: _sky,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 72),
            child: Text(
              '16 birds before breakfast',
              textScaler: headlineScaler(context),
              style: _words(44, FontWeight.w800, Colors.white),
            ),
          ),
        ),
        for (final bird in _rows)
          _Band(
            bird,
            height: (size.height - top - _heading) / _rows.length,
            onTap: () => onOpen(bird.name),
          ),
      ],
    );
  }
}

class _Bird {
  const _Bird(
    this.name,
    this.seen,
    this.file,
    this.field,
    this.ink,
    this.width,
  );

  final String name;
  final String seen;
  final String file;
  final Color field;
  final Color ink;

  /// How much of the screen's width the picture takes.
  final double width;
}

class _Band extends StatelessWidget {
  const _Band(this.bird, {required this.height, required this.onTap});

  final _Bird bird;
  final double height;
  final VoidCallback onTap;

  static const _lean = 46.0;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return Material(
      color: bird.field,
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
                  20,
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
                      style: _words(32, FontWeight.w800, bird.ink),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      bird.seen,
                      style: _words(16, FontWeight.w500, bird.ink),
                    ),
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

TextStyle _words(double size, FontWeight weight, Color ink) => TextStyle(
  fontFamily: 'Gabarito',
  fontSize: size,
  fontWeight: weight,
  height: size > 28 ? 1 : 1.35,
  letterSpacing: size > 28 ? -.8 : 0,
  color: ink,
);
