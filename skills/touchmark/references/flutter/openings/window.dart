import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../look/look.dart';
import '../look/parts.dart';

/// Window: a photo of the place from edge to edge, words where it is calm.
///
/// Good for weather, travel, rest: anything about where or when you are. The
/// photo needs a quiet area at the top and at the bottom.
class Window extends StatelessWidget {
  const Window({super.key});

  // The photo sets these, not the look: words have to read on its fog, which
  // is as pale by night as by day.
  static const _ink = Color(0xFF07263F);
  static const _haze = Color(0xFFC4DBEE);

  static const _hours = [
    ('08', '4°'),
    ('09', '4°'),
    ('10', '6°'),
    ('11', '8°'),
    ('12', '9°'),
  ];

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final large = look.headline.copyWith(color: _ink);
    return AnnotatedRegion(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: _haze,
        body: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/places/foggy_bridge.jpg',
              fit: BoxFit.cover,
              alignment: const FractionalOffset(.5, .4),
              semanticLabel: 'Brooklyn Bridge in thick fog',
            ),
            CustomScrollView(
              slivers: [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: SafeArea(
                    minimum: EdgeInsets.fromLTRB(
                      look.margin,
                      0,
                      look.margin,
                      34,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 10),
                        Text(
                          'Fog until 11',
                          textScaler: headlineScaler(context),
                          style: large.copyWith(fontSize: 60),
                        ),
                        const SizedBox(height: 260),
                        const Spacer(),
                        Balanced(
                          'Then sun and 9°. Take the later ferry.',
                          scaler: headlineScaler(context),
                          style: large.copyWith(fontSize: 30),
                        ),
                        const SizedBox(height: 24),
                        Wrap(
                          spacing: 34,
                          runSpacing: 12,
                          children: [
                            for (final (hour, degrees) in _hours)
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    degrees,
                                    style: look.title.copyWith(color: _ink),
                                  ),
                                  Text(
                                    hour,
                                    style: look.label.copyWith(color: _ink),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
