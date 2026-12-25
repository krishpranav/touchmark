import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'balanced.dart';
import 'look.dart';

export 'balanced.dart';

/// A screen of one color. What scrolls stops below the clock, so no picture
/// ever slides under it.
class Field extends StatelessWidget {
  const Field({
    required this.children,
    this.color,
    this.top,
    this.rest,
    this.action,
    this.bar,
    super.key,
  });

  /// The look's field, unless a screen has a color of its own.
  final Color? color;

  /// The color behind the clock, when it is not that of the rest.
  final Color? top;

  /// Fills what the children leave free, down to the button. It scrolls with
  /// them when that is too little. A LayoutBuilder can't be inside it.
  final Widget? rest;

  /// Stays at the bottom: a [PinnedAction] or a navigation bar.
  final Widget? action;

  /// Stays at the top, below the clock.
  final Widget? bar;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final field = color ?? Look.of(context).field;
    final sky = top ?? field;
    return AnnotatedRegion(
      value: clockOn(sky),
      child: Scaffold(
        backgroundColor: field,
        bottomNavigationBar: action,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ColoredBox(
              color: sky,
              child: SizedBox(height: MediaQuery.paddingOf(context).top),
            ),
            ?bar,
            Expanded(
              child: _SoftEnd(
                color: action == null ? null : field,
                child: CustomScrollView(
                  // A picture in the rest may rise over what is above it.
                  paintOrder: SliverPaintOrder.lastIsTop,
                  slivers: [
                    SliverList.list(children: children),
                    if (rest != null)
                      SliverFillRemaining(hasScrollBody: false, child: rest),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lets a list run out into [color] above a pinned button instead of cutting a
/// row in two, as long as there is more to scroll to.
class _SoftEnd extends StatefulWidget {
  const _SoftEnd({required this.child, this.color});

  final Widget child;

  /// Null when nothing is pinned below.
  final Color? color;

  @override
  State<_SoftEnd> createState() => _SoftEndState();
}

class _SoftEndState extends State<_SoftEnd> {
  static const _height = 24.0; // Higher, and a row looks switched off.
  bool _hasMore = false;

  bool _onMove(Notification notification) {
    final metrics = switch (notification) {
      ScrollMetricsNotification(depth: 0, :final metrics) => metrics,
      ScrollUpdateNotification(depth: 0, :final metrics) => metrics,
      _ => null,
    };
    if (metrics == null || metrics.axis != Axis.vertical) return false;
    final hasMore = metrics.extentAfter > 1;
    if (hasMore != _hasMore) setState(() => _hasMore = hasMore);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color;
    return NotificationListener<Notification>(
      onNotification: _onMove,
      child: Stack(
        fit: StackFit.expand,
        children: [
          widget.child,
          if (color != null && _hasMore)
            Positioned(
              key: const ValueKey('more below'),
              left: 0,
              right: 0,
              bottom: 0,
              height: _height,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [color.withValues(alpha: 0), color],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A clock that reads on [ground].
SystemUiOverlayStyle clockOn(Color ground) {
  const pale = .18; // From here on, dark reads better than light.
  return ground.computeLuminance() > pale
      ? SystemUiOverlayStyle.dark
      : SystemUiOverlayStyle.light;
}

/// A darker shade of [ground], for the shadow of what stands on it. Never grey
/// on a color.
Color shadeOf(Color ground) {
  final color = HSLColor.fromColor(ground);
  return color.withLightness(color.lightness * .45).toColor();
}

/// A thing cut out of its photo, with a soft shadow in its own shape.
///
/// By night no shadow shows, and a black thing would be lost. It is lit from
/// behind instead, as in a studio.
class Cutout extends StatelessWidget {
  const Cutout(
    this.image, {
    this.shadow,
    this.label,
    this.fall = 14,
    this.blur = 16,
    this.isStanding = false,
    super.key,
  });

  final ImageProvider image;

  /// A darker shade of the field, unless it stands on something else.
  final Color? shadow;

  /// What a screen reader says. Leave it out when the text beside it says it.
  final String? label;
  final double fall;
  final double blur;

  /// Whether it stands on an edge that hides what is below, such as a button.
  /// The shadow then fades out above its foot. Otherwise the edge cuts it off.
  final bool isStanding;

  static const _backlight = .28; // Of the way from the field to the ink.

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final isLit = shadow == null && look.isDark;
    final behind = isLit
        ? Color.lerp(look.field, look.ink, _backlight)!
        : shadow ?? shadeOf(look.field);
    return Stack(
      clipBehavior: Clip.none,
      fit: StackFit.passthrough,
      children: [
        Transform.translate(
          offset: Offset(0, isLit ? 0 : fall),
          child: ImageFiltered(
            imageFilter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
            child: _fadeAtFoot(
              Image(
                image: image,
                fit: BoxFit.contain,
                color: behind,
                excludeFromSemantics: true,
              ),
            ),
          ),
        ),
        Image(
          image: image,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.medium,
          semanticLabel: label,
          excludeFromSemantics: label == null,
        ),
      ],
    );
  }

  Widget _fadeAtFoot(Widget silhouette) {
    if (!isStanding) return silhouette;
    // A blur reaches about three times its size, and the shadow also falls.
    final reach = blur * 3 + fall;
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (bounds) => LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: const [Color(0x00000000), Color(0x00000000), Color(0xFF000000)],
        stops: [
          0,
          (reach / bounds.height).clamp(0, 1),
          (reach * 2.5 / bounds.height).clamp(0, 1),
        ],
      ).createShader(bounds),
      child: silhouette,
    );
  }
}

/// One line of type as wide as its box. It ignores the text setting, because it
/// is large already.
class Poster extends StatelessWidget {
  const Poster(this.text, {this.style, this.label, super.key});

  final String text;

  /// The look's figure in its ink, unless given.
  final TextStyle? style;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final style = DefaultTextStyle.of(context).style
        .merge(this.style ?? Theme.of(context).textTheme.displayLarge);
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: Directionality.of(context),
      maxLines: 1,
    )..layout();
    final shape = painter.size.aspectRatio;
    painter.dispose();
    return AspectRatio(
      aspectRatio: shape, // Or a page that shares out its height gets it wrong.
      child: FittedBox(
        alignment: AlignmentDirectional.centerStart,
        child: Text(
          text,
          semanticsLabel: label,
          maxLines: 1,
          softWrap: false,
          textScaler: TextScaler.noScaling,
          style: style,
        ),
      ),
    );
  }
}

/// The one filled button, pinned within reach of the thumb.
class PinnedAction extends StatelessWidget {
  const PinnedAction(
    this.label, {
    required this.onPressed,
    this.field,
    this.fill,
    this.ink,
    this.gap = 12,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;

  /// Between what scrolls and the button.
  final double gap;

  /// These come from the look, unless the bottom of the screen has another
  /// color.
  final Color? field;
  final Color? fill;
  final Color? ink;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return ColoredBox(
      color: field ?? look.field,
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 16),
        child: Padding(
          padding: EdgeInsets.fromLTRB(look.margin, gap, look.margin, 0),
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.4,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: fill,
                foregroundColor: ink,
                minimumSize: Size.fromHeight(look.controlHeight),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
              onPressed: onPressed,
              child: Text(label, textAlign: TextAlign.center),
            ),
          ),
        ),
      ),
    );
  }
}

/// Says what is missing or what went wrong, and offers one way on.
class Message extends StatelessWidget {
  const Message({
    required this.title,
    required this.body,
    this.action,
    this.onAction,
    super.key,
  });

  final String title;
  final String body;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Padding(
      padding: EdgeInsets.all(look.margin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Balanced(
            title,
            scaler: headlineScaler(context),
            style: look.headline.copyWith(color: look.ink),
          ),
          const SizedBox(height: 12),
          Balanced(body, style: look.body.copyWith(color: look.ink)),
          if (action != null) ...[
            const SizedBox(height: 24),
            OutlinedButton(onPressed: onAction, child: Text(action!)),
          ],
        ],
      ),
    );
  }
}

/// For type of 28 and up. Body text follows the setting all the way.
TextScaler headlineScaler(BuildContext context, {double most = 1.3}) =>
    MediaQuery.textScalerOf(context).clamp(maxScaleFactor: most);

/// Whether the phone's text is so large that pictures have to make room.
bool isTextLarge(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(1) > 1.5;
