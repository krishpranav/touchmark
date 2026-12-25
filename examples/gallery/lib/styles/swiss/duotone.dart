import 'package:material_ui/material_ui.dart';

/// Prints a photograph in two colors: its shadows in [shade], its light in
/// [paper]. A bright sky becomes the page itself, so the picture has no edge.
class Duotone extends StatelessWidget {
  const Duotone({
    required this.shade,
    required this.paper,
    required this.child,
    this.contrast = 1.5,
    this.lift = 0,
    super.key,
  });

  final Color shade;
  final Color paper;
  final Widget child;

  /// How hard the print is. Fog and distant hills want more.
  final double contrast;

  /// Added to every tone, from -1 to 1, until the sky is as bright as [paper].
  final double lift;

  static const _red = .2126;
  static const _green = .7152;
  static const _blue = .0722;
  static const _white = 255.0;

  @override
  Widget build(BuildContext context) => ColorFiltered(
    colorFilter: ColorFilter.matrix([
      ..._row(shade.r, paper.r),
      ..._row(shade.g, paper.g),
      ..._row(shade.b, paper.b),
      0, 0, 0, 1, 0, //
    ]),
    child: child,
  );

  /// One channel: from [dark] to [light] by how bright the photograph is.
  List<double> _row(double dark, double light) {
    final span = (light - dark) * contrast;
    final offset = dark + (light - dark) * ((1 - contrast) / 2 + lift);
    return [span * _red, span * _green, span * _blue, 0, offset * _white];
  }
}
