import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'parts.dart';

/// Window: a photo of the place from edge to edge, words where it is calm.
///
/// Good for weather, travel, rest: anything about where or when you are. The
/// photo needs a quiet area at the top and at the bottom.
class Window extends StatelessWidget {
  const Window({super.key});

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
  Widget build(BuildContext context) => AnnotatedRegion(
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
                  minimum: const EdgeInsets.fromLTRB(20, 0, 20, 34),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 10),
                      Text(
                        'Fog until 11',
                        textScaler: headlineScaler(context),
                        style: _words(62, FontWeight.w800),
                      ),
                      const SizedBox(height: 260),
                      const Spacer(),
                      Text(
                        'Then sun and 9°. Take the later ferry.',
                        textScaler: headlineScaler(context),
                        style: _words(30, FontWeight.w800),
                      ),
                      const SizedBox(height: 24),
                      Wrap(
                        spacing: 34,
                        runSpacing: 12,
                        children: [
                          for (final (hour, degrees) in _hours)
                            Column(
                              children: [
                                Text(
                                  degrees,
                                  style: _words(22, FontWeight.w800),
                                ),
                                Text(hour, style: _words(15, FontWeight.w500)),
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

  static TextStyle _words(double size, FontWeight weight) => TextStyle(
    fontFamily: 'SchibstedGrotesk',
    fontSize: size,
    fontWeight: weight,
    height: size > 28 ? 1.02 : 1.35,
    letterSpacing: size > 28 ? size * -.03 : 0,
    color: _ink,
  );
}
