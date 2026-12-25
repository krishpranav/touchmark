import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../look/look.dart';

/// What the seven layouts wear in the picture that shows them. It stays in the
/// gallery: a new app gets colors of its own, not these.
abstract final class Dress {
  static final behind = _look(
    field: 0xFFEB3F16,
    ink: 0xFF250802,
    onFill: 0xFFFFFFFF,
    signal: 0xFFFFEDE3,
    figure: _type('BigShoulders', 200, .86, 800, -4),
    words: (size, weight) => _type('RethinkSans', size, 0, weight),
  );

  static final bands = _look(
    field: 0xFF14305E,
    ink: 0xFFFFFFFF,
    fill: 0xFF14305E,
    onFill: 0xFFFFFFFF,
    pairs: const [
      Pair(Color(0xFFFFC629), Color(0xFF2B1600)),
      Pair(Color(0xFFFF8FB8), Color(0xFF3D0620)),
      Pair(Color(0xFFB9E26B), Color(0xFF13260A)),
    ],
    words: (size, weight) => _type('Gabarito', size, 0, weight),
  );

  static final beside = _look(
    field: 0xFF9FE8C9,
    ink: 0xFF04291D,
    onFill: 0xFF9FE8C9,
    figure: _type('FunnelDisplay', 170, .98, 800, -4),
    words: (size, weight) => _type('FunnelDisplay', size, 0, weight),
  );

  static final ground = _look(
    field: 0xFFC7B5FF,
    ink: 0xFF21104F,
    onFill: 0xFFFFFFFF,
    figure: _type('FamiljenGrotesk', 150, 1, 700, -8),
    words: (size, weight) => _type('FamiljenGrotesk', size, 0, weight),
  );

  static final pages = _look(
    field: 0xFF7FD6FF,
    ink: 0xFF05263B,
    onFill: 0xFFFFFFFF,
    pairs: const [
      Pair(Color(0xFF7FD6FF), Color(0xFF05263B)),
      Pair(Color(0xFFFFB3C9), Color(0xFF3A0716)),
    ],
    words: (size, weight) => _type('Unbounded', size * .86, 0, weight),
  );

  static final wall = _look(
    field: 0xFF1C2BD9,
    ink: 0xFFFFE3D6,
    onFill: 0xFF1C2BD9,
    signal: 0xFFFF8A5C,
    figure: _type('LeagueGothic', 200, .78, 400, -2),
    // Beside a figure this large, one bold is enough.
    words: (size, weight) => _type('SofiaSans', size, 0, min(weight, 700)),
  );

  static final window = _look(
    field: 0xFFC4DBEE,
    ink: 0xFF07263F,
    onFill: 0xFFFFFFFF,
    words: (size, weight) => _type('SchibstedGrotesk', size, 0, weight),
  );

  static Look _look({
    required int field,
    required int ink,
    required int onFill,
    required TextStyle Function(double size, int weight) words,
    TextStyle? figure,
    int? fill,
    int? signal,
    List<Pair> pairs = const [],
  }) {
    final (ground, dark) = (Color(field), Color(ink));
    return Look(
      brightness: Brightness.light,
      field: ground,
      ink: dark,
      soft: Color.lerp(ground, dark, .75)!,
      line: Color.lerp(ground, dark, .3)!,
      raised: ground,
      fill: Color(fill ?? ink),
      onFill: Color(onFill),
      signal: Color(signal ?? ink),
      onSignal: ground,
      fault: dark,
      pairs: pairs,
      figure: figure ?? words(150, 800),
      headline: words(44, 800).copyWith(height: 1.05, letterSpacing: -.8),
      title: words(22, 700).copyWith(height: 1.25, letterSpacing: -.2),
      body: words(17, 500).copyWith(height: 1.35),
      label: words(15, 500).copyWith(height: 1.35),
      radius: 18,
      controlHeight: 60,
    );
  }

  static TextStyle _type(
    String family,
    double size,
    double height,
    int weight, [
    double spacing = 0,
  ]) => TextStyle(
    fontFamily: family,
    fontSize: size,
    height: height == 0 ? null : height,
    fontWeight: FontWeight.values[weight ~/ 100 - 1],
    letterSpacing: spacing,
  );
}
