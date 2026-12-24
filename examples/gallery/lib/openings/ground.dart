import 'package:material_ui/material_ui.dart';

import 'parts.dart';

/// Ground: two fields that meet, and the thing stands where they do.
///
/// Good for something in use right now: what it is above, what to do below.
class Ground extends StatelessWidget {
  const Ground({required this.onAdd, super.key});

  final VoidCallback onAdd;

  static const _air = Color(0xFFC7B5FF);
  static const _floor = Color(0xFF21104F);
  static const _shadow = Color(0xAA150838);
  static const _horizon = .66; // of the screen's height
  static const _sink = 30.0; // how far the wheels stand below the horizon

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final top = MediaQuery.paddingOf(context).top;
    return Field(
      top: _air,
      color: _floor,
      action: PinnedAction(
        'Add an hour for £3.20',
        field: _floor,
        fill: _air,
        ink: _floor,
        style: _words(19, FontWeight.w700, _floor),
        onPressed: onAdd,
      ),
      children: [
        SizedBox(
          height: size.height * _horizon - top,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              const Positioned.fill(child: ColoredBox(color: _air)),
              Positioned(
                left: 16,
                right: 20,
                top: 6,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: size.height * .185,
                      child: Poster(
                        '1 h 20',
                        label: '1 hour 20 minutes',
                        style: _words(
                          150,
                          FontWeight.w700,
                          _floor,
                        ).copyWith(height: 1, letterSpacing: -8),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 4),
                      child: Text(
                        'of parking left, until 11:15',
                        textScaler: headlineScaler(context),
                        style: _words(22, FontWeight.w700, _floor),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                left: size.width * .06,
                width: size.width * 1.16,
                bottom: -_sink,
                child: const Cutout(
                  AssetImage('assets/objects/yellow_car.webp'),
                  shadow: _shadow,
                  fall: 8,
                  blur: 12,
                  label: 'Yellow car from the fifties',
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, _sink + 26, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Mill Street, bay 14',
                style: _words(22, FontWeight.w700, Colors.white),
              ),
              const SizedBox(height: 4),
              Text(
                'Six minutes on foot from where you are.',
                style: _words(17, FontWeight.w500, _air),
              ),
            ],
          ),
        ),
      ],
    );
  }

  static TextStyle _words(double size, FontWeight weight, Color ink) =>
      TextStyle(
        fontFamily: 'FamiljenGrotesk',
        fontSize: size,
        fontWeight: weight,
        height: 1.3,
        letterSpacing: size > 20 ? -.4 : 0,
        color: ink,
      );
}
