import 'package:material_ui/material_ui.dart';

import 'parts.dart';

/// Behind: a figure as wide as the screen, with the thing standing in front.
///
/// Good for one thing and its one number: a price, a size, days left.
class Behind extends StatelessWidget {
  const Behind({required this.onAdd, super.key});

  final VoidCallback onAdd;

  static const _field = Color(0xFFEB3F16);
  static const _figure = Color(0xFFFFEDE3);
  static const _ink = Color(0xFF250802);
  static const _shadow = Color(0x99861F06);
  static const _stage = .6; // of the screen's height

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final height = size.height * _stage;
    return Field(
      color: _field,
      action: PinnedAction(
        'Put in basket',
        field: _field,
        fill: _ink,
        ink: Colors.white,
        style: _words(19, FontWeight.w800),
        onPressed: onAdd,
      ),
      children: [
        const SizedBox(height: 8),
        SizedBox(
          height: height,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              const Positioned(
                left: 14,
                right: 14,
                top: 0,
                child: Poster(
                  '£340',
                  label: '340 pounds',
                  style: TextStyle(
                    fontFamily: 'BigShoulders',
                    fontWeight: FontWeight.w800,
                    fontSize: 200,
                    height: .86,
                    letterSpacing: -4,
                    color: _figure,
                  ),
                ),
              ),
              Positioned(
                left: size.width * .1,
                right: size.width * .02,
                bottom: 0,
                height: height * .74,
                child: const Cutout(
                  AssetImage('assets/objects/shell_chair.webp'),
                  shadow: _shadow,
                  label: 'Black shell chair with thin legs',
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 26, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Shell chair',
                textScaler: headlineScaler(context),
                style: _words(44, FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Text(
                'Seat 44 cm high, wipes clean. Two left, with you on Friday.',
                style: _words(17, FontWeight.w500),
              ),
            ],
          ),
        ),
      ],
    );
  }

  static TextStyle _words(double size, FontWeight weight) => TextStyle(
    fontFamily: 'RethinkSans',
    fontSize: size,
    fontWeight: weight,
    height: size > 28 ? 1.05 : 1.35,
    letterSpacing: size > 28 ? -.6 : 0,
    color: _ink,
  );
}
