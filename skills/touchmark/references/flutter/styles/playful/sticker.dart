import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../look/look.dart';
import '../../look/parts.dart';

/// A cut-out with a white edge of even width, as if punched from a sheet.
///
/// The edge is the thing's own shape in white, drawn in a ring around it.
class Sticker extends StatelessWidget {
  const Sticker(
    this.file, {
    this.tilt = 0,
    this.edge = 5,
    this.isMissing = false,
    this.label,
    super.key,
  });

  /// The name of a picture in `assets/objects`.
  final String file;

  /// In degrees.
  final double tilt;

  /// The width of the white edge, in points.
  final double edge;

  /// Not earned yet: only its shape, in a darker shade of the field.
  final bool isMissing;
  final String? label;

  static const _around = 24;

  /// All of the shape in [color], with a hard edge: a punched sticker has no
  /// place where it is half there, even where the photo fades.
  static List<double> _flat(Color color) {
    const gain = 5.0;
    const cut = -255.0; // A fifth of the way in counts as the thing.
    return [
      0, 0, 0, 0, color.r * 255, //
      0, 0, 0, 0, color.g * 255, //
      0, 0, 0, 0, color.b * 255, //
      0, 0, 0, gain, cut, //
    ];
  }

  /// [shape] made wider by [edge] all around: copies of it in a ring, then
  /// spread a little, so that the copies of a sharp tip run together.
  Widget _grown(Widget Function() shape) {
    final spread = edge * .3;
    return ImageFiltered(
      imageFilter: ui.ImageFilter.dilate(radiusX: spread, radiusY: spread),
      child: Stack(
        clipBehavior: Clip.none,
        fit: StackFit.passthrough,
        children: [
          for (var i = 0; i < _around; i++)
            Transform.translate(
              offset: Offset.fromDirection(
                i * 2 * math.pi / _around,
                edge - spread,
              ),
              child: shape(),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final image = AssetImage('assets/objects/$file.webp');
    Widget shape(Color color) => ColorFiltered(
      colorFilter: ColorFilter.matrix(_flat(color)),
      child: Image(
        image: image,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
        excludeFromSemantics: true,
      ),
    );
    final shade = Color.lerp(look.field, shadeOf(look.field), .5)!;
    final gone = look.isDark
        ? look.raised
        : Color.lerp(look.field, look.ink, .13)!;
    return RepaintBoundary(
      child: Transform.rotate(
        angle: tilt * math.pi / 180,
        child: Padding(
          padding: EdgeInsets.all(edge),
          child: isMissing
              ? shape(gone)
              : Stack(
                  clipBehavior: Clip.none,
                  fit: StackFit.passthrough,
                  children: [
                    Transform.translate(
                      offset: Offset(0, edge * .9),
                      child: _grown(() => shape(shade)),
                    ),
                    _grown(() => shape(Colors.white)),
                    Image(
                      image: image,
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.medium,
                      semanticLabel: label,
                      excludeFromSemantics: label == null,
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
