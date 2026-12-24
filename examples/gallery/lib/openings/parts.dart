import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// A screen of one color. What scrolls stops below the clock, so no picture
/// ever slides under it.
class Field extends StatelessWidget {
  const Field({
    required this.color,
    required this.children,
    this.top,
    this.rest,
    this.action,
    super.key,
  });

  final Color color;

  /// The color behind the clock, when it is not that of the rest.
  final Color? top;

  /// Fills what the children leave free, down to the button. It scrolls with
  /// them when that is too little. A LayoutBuilder can't be inside it.
  final Widget? rest;
  final Widget? action;
  final List<Widget> children;

  static const _pale = .18; // from here on, dark reads better than light

  @override
  Widget build(BuildContext context) {
    final sky = top ?? color;
    return AnnotatedRegion(
      value: sky.computeLuminance() > _pale
          ? SystemUiOverlayStyle.dark
          : SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: color,
        bottomNavigationBar: action,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ColoredBox(
              color: sky,
              child: SizedBox(height: MediaQuery.paddingOf(context).top),
            ),
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverList.list(children: children),
                  if (rest != null)
                    SliverFillRemaining(hasScrollBody: false, child: rest),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A thing cut out of its photo, with a soft shadow in its own shape.
///
/// [shadow] is a darker shade of the field behind it, never grey.
class Cutout extends StatelessWidget {
  const Cutout(
    this.image, {
    required this.shadow,
    this.label,
    this.fall = 14,
    this.blur = 16,
    super.key,
  });

  final ImageProvider image;
  final Color shadow;

  /// What a screen reader says. Leave it out when the text beside it says it.
  final String? label;
  final double fall;
  final double blur;

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    fit: StackFit.passthrough,
    children: [
      Transform.translate(
        offset: Offset(0, fall),
        child: ImageFiltered(
          imageFilter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Image(
            image: image,
            fit: BoxFit.contain,
            color: shadow,
            excludeFromSemantics: true,
          ),
        ),
      ),
      Image(
        image: image,
        fit: BoxFit.contain,
        semanticLabel: label,
        excludeFromSemantics: label == null,
      ),
    ],
  );
}

/// One line of type as wide as its box. It ignores the text setting, because it
/// is large already.
class Poster extends StatelessWidget {
  const Poster(this.text, {required this.style, this.label, super.key});

  final String text;
  final TextStyle style;
  final String? label;

  @override
  Widget build(BuildContext context) => FittedBox(
    child: Text(
      text,
      semanticsLabel: label,
      maxLines: 1,
      softWrap: false,
      textScaler: TextScaler.noScaling,
      style: style,
    ),
  );
}

/// The one filled button, pinned within reach of the thumb.
class PinnedAction extends StatelessWidget {
  const PinnedAction(
    this.label, {
    required this.field,
    required this.fill,
    required this.ink,
    required this.style,
    required this.onPressed,
    this.gap = 12,
    super.key,
  });

  final String label;

  /// Between what scrolls and the button.
  final double gap;
  final Color field;
  final Color fill;
  final Color ink;
  final TextStyle style;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: field,
    child: SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, gap, 20, 0),
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.4,
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: fill,
              foregroundColor: ink,
              minimumSize: const Size.fromHeight(60),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              textStyle: style,
            ),
            onPressed: onPressed,
            child: Text(label),
          ),
        ),
      ),
    ),
  );
}

/// For type of 28 and up. Body text follows the setting all the way.
TextScaler headlineScaler(BuildContext context, {double most = 1.3}) =>
    MediaQuery.textScalerOf(context).clamp(maxScaleFactor: most);

/// Whether the phone's text is so large that pictures have to make room.
bool isTextLarge(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(1) > 1.5;
