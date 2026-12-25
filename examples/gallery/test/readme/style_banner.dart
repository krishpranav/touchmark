import 'package:material_ui/material_ui.dart';
import 'package:touchmark_gallery/look/look.dart';

/// The top of the README: a command, the word in it large, and what it gives.
class StyleBanner extends StatelessWidget {
  const StyleBanner(this.style, {required this.screen, super.key});

  final String style;

  /// A picture that the other tests have taken.
  final ImageProvider screen;

  static const size = Size(880, 460);
  static const _phoneWidth = 318.0;
  static const _bezel = 7.0;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Material(
      color: look.field,
      child: Stack(
        children: [
          Positioned(
            left: 52,
            right: _phoneWidth + 108,
            top: 0,
            bottom: 0,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '/touchmark:flutter',
                  style: look.body.sized(21).copyWith(color: look.soft),
                ),
                const SizedBox(height: 6),
                SizedBox(
                  height: 104,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      style,
                      style: look.headline
                          .sized(88)
                          .copyWith(color: look.ink, height: 1.15),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            right: 56,
            top: 44,
            width: _phoneWidth,
            child: _Phone(screen: screen, bezel: _bezel),
          ),
        ],
      ),
    );
  }
}

class _Phone extends StatelessWidget {
  const _Phone({required this.screen, required this.bezel});

  final ImageProvider screen;
  final double bezel;

  static const _corner = 42.0;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Colors.black,
      borderRadius: BorderRadius.circular(_corner + bezel),
    ),
    child: Padding(
      padding: EdgeInsets.all(bezel),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(_corner),
        child: Image(image: screen, filterQuality: FilterQuality.medium),
      ),
    ),
  );
}
