import 'package:material_ui/material_ui.dart';

import 'parts.dart';

/// Wall: three or four facts, each set as wide as the screen.
///
/// Good when there is nothing to photograph and the facts are what people came
/// for, to be read while walking.
class Wall extends StatelessWidget {
  const Wall({required this.onShow, super.key});

  final VoidCallback onShow;

  static const _field = Color(0xFF1C2BD9);
  static const _loud = Color(0xFFFFE3D6);
  static const _warm = Color(0xFFFF8A5C);

  @override
  Widget build(BuildContext context) => Field(
    color: _field,
    action: PinnedAction(
      'Show the code at the door',
      field: _field,
      fill: _loud,
      ink: _field,
      style: _words(18, FontWeight.w700, _field),
      onPressed: onShow,
    ),
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Poster('The Third Man', style: _wide),
            const SizedBox(height: 12),
            Poster('20:45', style: _wide.copyWith(color: _warm)),
            const SizedBox(height: 12),
            const Poster('Screen 3', style: _wide),
            const SizedBox(height: 12),
            const Poster('Row F, 12', style: _wide),
            const SizedBox(height: 20),
            Text(
              'Doors open at 20:30. You are 11 minutes away on foot.',
              style: _words(17, FontWeight.w500, _loud),
            ),
          ],
        ),
      ),
    ],
  );

  static const _wide = TextStyle(
    fontFamily: 'LeagueGothic',
    fontSize: 200,
    height: .78,
    letterSpacing: -2,
    color: _loud,
  );

  static TextStyle _words(double size, FontWeight weight, Color ink) =>
      TextStyle(
        fontFamily: 'SofiaSans',
        fontSize: size,
        fontWeight: weight,
        height: 1.35,
        color: ink,
      );
}
