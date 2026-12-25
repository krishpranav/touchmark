import 'package:material_ui/material_ui.dart';

import '../look/look.dart';
import '../look/parts.dart';

/// Ground: two fields that meet, and the thing stands where they do.
///
/// Good for something in use right now: what it is above, what to do below.
/// The ground is the look's own ink, so it needs no color of its own.
class Ground extends StatelessWidget {
  const Ground({required this.onAdd, super.key});

  final VoidCallback onAdd;

  static const _horizon = .66; // of the screen's height
  static const _sink = 30.0; // how far the wheels stand below the horizon

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final (air, floor) = (look.field, look.fill);
    final size = MediaQuery.sizeOf(context);
    final top = MediaQuery.paddingOf(context).top;
    return Field(
      top: air,
      color: floor,
      action: PinnedAction(
        'Add an hour for £3.20',
        field: floor,
        fill: air,
        ink: look.ink,
        onPressed: onAdd,
      ),
      children: [
        SizedBox(
          height: size.height * _horizon - top,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(child: ColoredBox(color: air)),
              Positioned(
                left: size.width * .06,
                width: size.width * 1.16,
                bottom: -_sink,
                child: Cutout(
                  const AssetImage('assets/objects/yellow_car.webp'),
                  shadow: shadeOf(floor),
                  fall: 8,
                  blur: 12,
                  label: 'Yellow car from the fifties',
                ),
              ),
              Positioned(
                left: look.margin,
                right: look.margin,
                top: 6,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ConstrainedBox(
                      constraints: BoxConstraints.tightFor(
                        width: double.infinity,
                      ).copyWith(maxHeight: size.height * .185),
                      child: const Poster('1 h 20', label: '1 hour 20 minutes'),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'of parking left, until 11:15',
                      textScaler: headlineScaler(context),
                      style: look.title.copyWith(color: look.ink),
                    ),
                    if (!isTextLarge(context)) ...[
                      const SizedBox(height: 12),
                      Balanced(
                        'Parked at 09:55, £4.20 so far. '
                        'Three hours are the most here.',
                        style: look.body.copyWith(color: look.ink),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            look.margin,
            _sink + 26,
            look.margin,
            16,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Mill Street, bay 14',
                style: look.title.copyWith(color: look.onFill),
              ),
              const SizedBox(height: 4),
              Balanced(
                'Six minutes on foot from where you are.',
                style: look.body.copyWith(color: look.onFill),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
