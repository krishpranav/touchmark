import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../look/look.dart';
import 'city_map.dart';

/// Where the map sits on its canvas.
@immutable
class MapPlacement {
  const MapPlacement({
    required this.center,
    required this.scale,
    this.quarterTurns = 0,
  });

  /// Where the middle of the route goes.
  final Offset center;

  /// Screen points per metre.
  final double scale;
  final int quarterTurns;

  Matrix4 matrix(Offset routeCenter) => Matrix4.identity()
    ..translateByDouble(center.dx, center.dy, 0, 1)
    ..rotateZ(quarterTurns * math.pi / 2)
    ..scaleByDouble(scale, scale, 1, 1)
    ..translateByDouble(-routeCenter.dx, -routeCenter.dy, 0, 1);
}

/// The city, and on it the part of the route that has been run.
class MapView extends StatelessWidget {
  const MapView({
    super.key,
    required this.map,
    required this.place,
    this.metresRun,
    this.routeWidth = 6,
  });

  final CityMap map;
  final MapPlacement Function(Size size) place;

  /// How far along the runner is. The whole route counts as run when null.
  final double? metresRun;
  final double routeWidth;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      // The city never changes while the runner moves.
      RepaintBoundary(
        child: CustomPaint(
          painter: _CityPainter(map: map, place: place, look: Look.of(context)),
        ),
      ),
      CustomPaint(
        painter: _RoutePainter(
          map: map,
          place: place,
          metresRun: metresRun,
          width: routeWidth,
          look: Look.of(context),
        ),
      ),
    ],
  );
}

class _CityPainter extends CustomPainter {
  const _CityPainter({
    required this.map,
    required this.place,
    required this.look,
  });

  final CityMap map;
  final MapPlacement Function(Size size) place;
  final Look look;

  /// A little of the ink on the field, for what lies between the streets.
  Color _shade(double share) => Color.lerp(look.field, look.ink, share)!;

  @override
  void paint(Canvas canvas, Size size) {
    final placement = place(size);
    final view = placement.matrix(map.routeBounds.center).storage;
    Paint fill(Color color) => Paint()..color = color;
    Paint line(double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = look.raised;

    canvas
      ..clipRect(Offset.zero & size)
      ..drawColor(look.field, BlendMode.src)
      ..drawPath(map.parks.transform(view), fill(_shade(.06)))
      ..drawPath(map.ponds.transform(view), fill(_shade(.16)))
      ..drawPath(map.lanes.transform(view), line(1))
      ..drawPath(map.streets.transform(view), line(1.8))
      ..drawPath(map.avenues.transform(view), line(3))
      ..drawPath(map.lakes.transform(view), fill(look.fill));
  }

  @override
  bool shouldRepaint(_CityPainter old) => old.map != map || old.look != look;
}

class _RoutePainter extends CustomPainter {
  const _RoutePainter({
    required this.map,
    required this.place,
    required this.metresRun,
    required this.width,
    required this.look,
  });

  final CityMap map;
  final MapPlacement Function(Size size) place;
  final double? metresRun;
  final double width;
  final Look look;

  @override
  void paint(Canvas canvas, Size size) {
    final matrix = place(size).matrix(map.routeBounds.center);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = look.signal;
    final metres = metresRun;
    canvas.clipRect(Offset.zero & size);
    if (metres == null) {
      canvas.drawPath(map.route.transform(matrix.storage), line);
      return;
    }
    final ahead = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width / 3
      ..strokeJoin = StrokeJoin.round
      ..color = look.signal;
    canvas
      ..drawPath(map.routeAfter(metres).transform(matrix.storage), ahead)
      ..drawPath(map.routeUntil(metres).transform(matrix.storage), line);
    final runner = MatrixUtils.transformPoint(matrix, map.pointAt(metres));
    canvas
      ..drawCircle(runner, 13, Paint()..color = look.signal)
      ..drawCircle(runner, 8, Paint()..color = look.fill);
  }

  @override
  bool shouldRepaint(_RoutePainter old) =>
      old.metresRun != metresRun ||
      old.map != map ||
      old.width != width ||
      old.look != look;
}
