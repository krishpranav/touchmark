import 'dart:convert';
import 'dart:ui';

import 'package:flutter/services.dart';

/// A real piece of city in metres, turned so the lakes run up the phone.
///
/// Baked from OpenStreetMap, see CREDITS.md.
class CityMap {
  CityMap._({
    required this.parks,
    required this.lanes,
    required this.streets,
    required this.avenues,
    required this.ponds,
    required this.lakes,
    required this.route,
  });

  factory CityMap.parse(String source) {
    final data = jsonDecode(source) as Map<String, Object?>;
    Path layer(String name, {bool isClosed = false}) {
      final path = Path();
      for (final shape in data[name]! as List<Object?>) {
        path.addPolygon(_points(shape! as List<Object?>), isClosed);
      }
      return path;
    }

    return CityMap._(
      parks: layer('park', isClosed: true),
      lanes: layer('small'),
      streets: layer('mid'),
      avenues: layer('main'),
      ponds: layer('water', isClosed: true),
      lakes: layer('lakes', isClosed: true),
      route: Path()..addPolygon(_points(data['route']! as List<Object?>), true),
    );
  }

  static Future<CityMap> load(AssetBundle bundle) async =>
      CityMap.parse(await bundle.loadString('assets/run/lakes_map.json'));

  final Path parks;
  final Path lanes;
  final Path streets;
  final Path avenues;
  final Path ponds;

  /// The lakes the route goes around.
  final Path lakes;

  /// The loop that was run, starting at its northern end.
  final Path route;

  late final PathMetric _measure = route.computeMetrics().first;
  late final Rect routeBounds = route.getBounds();

  /// The route's length on the ground.
  double get routeMetres => _measure.length;

  /// The first [metres] of the route.
  Path routeUntil(double metres) => _measure.extractPath(0, metres);

  /// What is left after the first [metres].
  Path routeAfter(double metres) => _measure.extractPath(metres, routeMetres);

  /// The point [metres] into the route.
  Offset pointAt(double metres) =>
      _measure.getTangentForOffset(metres.clamp(0, routeMetres))!.position;

  static List<Offset> _points(List<Object?> flat) => [
    for (var i = 0; i + 1 < flat.length; i += 2)
      Offset((flat[i]! as num).toDouble(), (flat[i + 1]! as num).toDouble()),
  ];
}
