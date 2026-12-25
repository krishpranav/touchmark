/// Renders one screen in nine conditions, plus its far end when it scrolls,
/// measures each one, and writes the images, a contact sheet and a report.
///
/// Runs under `flutter test`, so it needs no emulator. The status bar and home
/// indicator are drawn on afterwards, in the colors a phone would pick; the
/// keyboard is not simulated.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

part 'preview_craft.dart';

enum PreviewState { full, loading, empty, error }

/// Builds the whole app, themes included, showing the screen in [state].
typedef PreviewBuilder = Widget Function(PreviewState state);

@immutable
class PreviewFinding {
  const PreviewFinding({
    required this.condition,
    required this.rule,
    required this.detail,
  });

  final String condition;
  final String rule;
  final String detail;

  Map<String, Object> toJson() => {
        'condition': condition,
        'rule': rule,
        'detail': detail,
      };

  @override
  String toString() => '[$condition] $rule: $detail';
}

@immutable
class PreviewReport {
  const PreviewReport({
    required this.screen,
    required this.conditions,
    required this.findings,
    this.allowed = const {},
  });

  final String screen;
  final List<String> conditions;
  final List<PreviewFinding> findings;

  /// The rules this screen breaks on purpose, each with its reason.
  final Map<String, String> allowed;

  Map<String, Object> toJson() => {
        'screen': screen,
        'conditions': conditions,
        'findings': [for (final finding in findings) finding.toJson()],
        'allowed': allowed,
      };
}

/// Registers a test that renders [app] and fails when a check does.
///
/// [allow] lets a screen break a rule on purpose: the rule, and the reason.
void previewTest(
  String name, {
  required PreviewBuilder app,
  Set<PreviewState> states = const {...PreviewState.values},
  Map<String, String> allow = const {},
  String outDir = 'build/touchmark',
}) {
  testWidgets('preview of $name', (tester) async {
    final report = await renderPreview(
      tester,
      name: name,
      app: app,
      states: states,
      allow: allow,
      outDir: outDir,
    );
    expect(report.findings, isEmpty, reason: report.findings.join('\n'));
  });
}

Future<PreviewReport> renderPreview(
  WidgetTester tester, {
  required String name,
  required PreviewBuilder app,
  Set<PreviewState> states = const {...PreviewState.values},
  Map<String, String> allow = const {},
  String outDir = 'build/touchmark',
}) async {
  await tester.runAsync(_loadFonts);
  final folder = Directory('$outDir/$name')..createSync(recursive: true);
  final semantics = tester.ensureSemantics();
  final shots = <_Shot>[];
  final findings = <PreviewFinding>[];
  try {
    for (final condition in _conditions) {
      if (!states.contains(condition.state)) continue;
      final result = await _renderOne(tester, condition, app);
      if (result == null) continue;
      shots.add(result.$1);
      findings.addAll(
        result.$2.where((finding) => !allow.containsKey(finding.rule)),
      );
    }
  } finally {
    semantics.dispose();
  }
  final report = PreviewReport(
    screen: name,
    conditions: [for (final shot in shots) shot.condition.name],
    findings: List.unmodifiable(findings),
    allowed: allow,
  );
  await tester.runAsync(() async {
    for (final shot in shots) {
      await _writePng(shot.image, '${folder.path}/${shot.condition.name}.png');
    }
    await _writePng(await _sheet(shots), '${folder.path}/sheet.png');
  });
  for (final shot in shots) {
    shot.image.dispose();
  }
  File('${folder.path}/report.json').writeAsStringSync(
    const JsonEncoder.withIndent('  ').convert(report.toJson()),
  );
  return report;
}

// Conditions ----------------------------------------------------------------

const _pixelRatio = 2.0;

class _Condition {
  const _Condition(
    this.name,
    this.label, {
    this.size = const Size(393, 852),
    this.top = 59,
    this.bottom = 34,
    this.platform = TargetPlatform.iOS,
    this.brightness = Brightness.light,
    this.textScale = 1,
    this.uses24Hours = true,
    this.state = PreviewState.full,
    this.isAtEnd = false,
  });

  final String name;
  final String label;
  final Size size;
  final double top;
  final double bottom;
  final TargetPlatform platform;
  final Brightness brightness;
  final double textScale;
  final bool uses24Hours;
  final PreviewState state;

  /// Scrolled as far as it goes. Left out when there is nothing to scroll.
  final bool isAtEnd;
}

const _conditions = [
  _Condition('light', 'Light'),
  _Condition('dark', 'Dark', brightness: Brightness.dark),
  _Condition(
    'android',
    'Android',
    size: Size(412, 915),
    top: 40,
    bottom: 24,
    platform: TargetPlatform.android,
    uses24Hours: false,
  ),
  _Condition(
    'small',
    'Small phone',
    size: Size(375, 667),
    top: 20,
    bottom: 0,
  ),
  _Condition('text-200', 'Text at 200%', textScale: 2),
  _Condition('text-310', 'Text at 310%', textScale: 3.1),
  _Condition('loading', 'Loading', state: PreviewState.loading),
  _Condition(
    'empty',
    'Empty',
    state: PreviewState.empty,
    brightness: Brightness.dark,
  ),
  _Condition('error', 'Error', state: PreviewState.error),
  _Condition('light-end', 'Light, scrolled to the end', isAtEnd: true),
];

// Rendering -----------------------------------------------------------------

class _Shot {
  const _Shot(this.condition, this.image);

  final _Condition condition;
  final ui.Image image;
}

Future<(_Shot, List<PreviewFinding>)?> _renderOne(
  WidgetTester tester,
  _Condition condition,
  PreviewBuilder app,
) async {
  final errors = <String>[];
  final reportError = FlutterError.onError;
  _setDevice(tester, condition);
  debugDefaultTargetPlatformOverride = condition.platform;
  debugDisableShadows = false; // Tests draw shadows as solid blocks.
  WidgetsApp.debugAllowBannerOverride = false;
  FlutterError.onError =
      (details) => errors.add(details.exceptionAsString().split('\n').first);
  try {
    await tester.pumpWidget(
      KeyedSubtree(key: UniqueKey(), child: app(condition.state)),
      phase: EnginePhase.build,
    );
    await _settle(tester, condition.platform);
    if (condition.isAtEnd && !await _scrollToEnd(tester)) return null;
    // Whatever overflowed on the way here may have settled since, so ask again.
    errors.removeWhere(_isOverflow);
    _nameFonts(tester, condition.platform);
    tester.binding.renderViews.first.reassemble();
    await _frame(tester);
    final findings = [
      for (final error in errors.toSet())
        PreviewFinding(
          condition: condition.name,
          rule: _isOverflow(error) ? 'overflow' : 'exception',
          detail: error,
        ),
      ...await _measure(tester, condition),
    ];
    final pixels = (await tester.runAsync(() => _Pixels.of(tester)))!;
    final clockInk = _clockInk(tester, condition);
    findings
      ..addAll(_sunkenText(tester, condition, pixels))
      ..addAll(_hiddenClock(condition, pixels, clockInk))
      ..addAll(await _craft(tester, condition, pixels));
    final image = await tester.runAsync(
      () => _withSystemBars(condition, pixels, clockInk),
    );
    pixels.image.dispose();
    await tester.pumpWidget(const SizedBox());
    return (_Shot(condition, image!), findings);
  } finally {
    FlutterError.onError = reportError;
    debugDefaultTargetPlatformOverride = null;
    debugDisableShadows = true;
    WidgetsApp.debugAllowBannerOverride = true;
    tester.view.reset();
    tester.platformDispatcher.clearAllTestValues();
  }
}

bool _isOverflow(String error) => error.contains('overflowed');

void _setDevice(WidgetTester tester, _Condition condition) {
  final insets = FakeViewPadding(
    top: condition.top * _pixelRatio,
    bottom: condition.bottom * _pixelRatio,
  );
  tester.view
    ..devicePixelRatio = _pixelRatio
    ..physicalSize = condition.size * _pixelRatio
    ..padding = insets
    ..viewPadding = insets;
  // The clock format comes first: only the other two tell the app to look again.
  tester.platformDispatcher
    ..alwaysUse24HourFormatTestValue = condition.uses24Hours
    ..textScaleFactorTestValue = condition.textScale
    ..platformBrightnessTestValue = condition.brightness;
}

/// Lets images decode and entrances finish. Never waits for the tree to go
/// quiet, because a looping animation would keep it busy for good.
Future<void> _settle(WidgetTester tester, TargetPlatform platform) async {
  const frame = Duration(milliseconds: 250);
  const frames = 10;
  _nameFonts(tester, platform);
  await _frame(tester);
  await _loadImages(tester);
  for (var i = 0; i < frames; i++) {
    await _frame(tester, frame);
    _nameFonts(tester, platform);
  }
}

/// Loads what is on screen, and then what the app only shows once that is
/// there: many screens hold a picture back until it is decoded.
Future<void> _loadImages(WidgetTester tester) async {
  const rounds = 4;
  const breath = Duration(milliseconds: 5);
  final loaded = <ImageProvider>{};
  for (var i = 0; i < rounds; i++) {
    final images = find
        .byType(Image, skipOffstage: false)
        .evaluate()
        .where((element) => !loaded.contains((element.widget as Image).image))
        .toList();
    await tester.runAsync(() async {
      for (final element in images) {
        final image = (element.widget as Image).image;
        loaded.add(image);
        await precacheImage(image, element);
      }
      // The app's own loading needs real time too.
      await Future<void>.delayed(breath);
    });
    await _frame(tester);
    if (images.isEmpty && imageCache.pendingImageCount == 0) return;
  }
}

/// Draws a frame even when nothing asked for one, which a plain pump skips.
Future<void> _frame(WidgetTester tester, [Duration? after]) {
  tester.binding.scheduleFrame();
  return tester.pump(after);
}

/// False when the screen has nothing to scroll.
Future<bool> _scrollToEnd(WidgetTester tester) async {
  final positions = tester
      .stateList<ScrollableState>(find.byType(Scrollable))
      .map((scrollable) => scrollable.position)
      .where((p) => p.axis == Axis.vertical && p.maxScrollExtent > 0);
  if (positions.isEmpty) return false;
  final position = positions.first;
  // A lazy list learns its true length on the way down.
  while (position.pixels < position.maxScrollExtent) {
    position.jumpTo(position.maxScrollExtent);
    await _frame(tester);
  }
  await _loadImages(tester); // The far end brings pictures of its own.
  await _frame(tester, const Duration(seconds: 1));
  return true;
}

/// The finished screen, readable pixel by pixel.
class _Pixels {
  const _Pixels(this.image, this._bytes);

  static Future<_Pixels> of(WidgetTester tester) async {
    final view = tester.binding.renderViews.first;
    // ignore: invalid_use_of_protected_member
    final layer = view.debugLayer! as OffsetLayer;
    final image = await layer.toImage(view.paintBounds);
    return _Pixels(image, (await image.toByteData())!);
  }

  final ui.Image image;
  final ByteData _bytes;

  /// The color at [point], given in logical pixels. Null off the screen.
  Color? at(Offset point) {
    final x = (point.dx * _pixelRatio).round();
    final y = (point.dy * _pixelRatio).round();
    if (x < 0 || y < 0 || x >= image.width || y >= image.height) return null;
    final start = (y * image.width + x) * 4;
    return Color.fromARGB(
      255,
      _bytes.getUint8(start),
      _bytes.getUint8(start + 1),
      _bytes.getUint8(start + 2),
    );
  }
}

const _darkInk = Color(0xFF0B0F11);
const _lightInk = Color(0xFFF4F6F7);

double _clockMiddle(_Condition condition) =>
    condition.top / 2 + (condition.top > 50 ? 4 : 0);

/// The color a phone would draw the clock in: what the app asks for under the
/// status bar, or else what suits the brightness.
Color _clockInk(WidgetTester tester, _Condition condition) {
  final view = tester.binding.renderViews.first;
  // ignore: invalid_use_of_protected_member
  final style = view.debugLayer!.find<SystemUiOverlayStyle>(
    Offset(view.paintBounds.center.dx, condition.top * _pixelRatio / 2),
  );
  final isLight = switch (condition.platform) {
    TargetPlatform.iOS => style?.statusBarBrightness,
    _ => switch (style?.statusBarIconBrightness) {
        Brightness.light => Brightness.dark,
        Brightness.dark => Brightness.light,
        null => null,
      },
  };
  return (isLight ?? condition.brightness) == Brightness.dark
      ? _lightInk
      : _darkInk;
}

Future<ui.Image> _withSystemBars(
  _Condition condition,
  _Pixels pixels,
  Color clockInk,
) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)
    ..drawImage(pixels.image, Offset.zero, Paint())
    ..scale(_pixelRatio);
  _drawSystemBars(canvas, condition, pixels, clockInk);
  final size = condition.size * _pixelRatio;
  final picture = recorder.endRecording();
  final image = await picture.toImage(size.width.ceil(), size.height.ceil());
  picture.dispose();
  return image;
}

void _drawSystemBars(
  Canvas canvas,
  _Condition condition,
  _Pixels pixels,
  Color ink,
) {
  final middle = _clockMiddle(condition);
  final clock = _label('9:41', 15, ink, FontWeight.w600);
  clock.paint(canvas, Offset(28, middle - clock.height / 2));
  final battery = RRect.fromRectAndRadius(
    Rect.fromCenter(
      center: Offset(condition.size.width - 40, middle),
      width: 23,
      height: 11,
    ),
    const Radius.circular(3.5),
  );
  canvas
    ..drawRRect(
      battery,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = ink.withValues(alpha: 0.5),
    )
    ..drawRRect(battery.deflate(2), Paint()..color = ink);
  if (condition.bottom == 0) return;
  // The home indicator takes its color from what lies under it.
  final home = Offset(condition.size.width / 2, condition.size.height - 10);
  final isOnDark = (pixels.at(home)?.computeLuminance() ?? 1) < 0.3;
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: home,
        width: 134,
        height: 5,
      ),
      const Radius.circular(3),
    ),
    Paint()..color = isOnDark ? _lightInk : _darkInk,
  );
}

// Measuring -----------------------------------------------------------------

Future<List<PreviewFinding>> _measure(
  WidgetTester tester,
  _Condition condition,
) async {
  final rules = {
    'touch-target': condition.platform == TargetPlatform.iOS
        ? iOSTapTargetGuideline
        : androidTapTargetGuideline,
    'control-name': labeledTapTargetGuideline,
    'contrast': textContrastGuideline,
  };
  final findings = <PreviewFinding>[];
  for (final MapEntry(key: rule, value: guideline) in rules.entries) {
    final result = await guideline.evaluate(tester);
    if (result.passed) continue;
    findings.add(
      PreviewFinding(
        condition: condition.name,
        rule: rule,
        detail: (result.reason ?? 'failed').trim(),
      ),
    );
  }
  return [
    ...findings,
    ..._cutText(tester, condition),
    ..._brokenWords(tester, condition),
  ];
}

Iterable<RenderParagraph> _paragraphs(WidgetTester tester) => find
    .byType(RichText)
    .evaluate()
    .map((element) => element.renderObject)
    .whereType<RenderParagraph>();

/// Text that ran out of lines and shows no sign of it. An ellipsis counts as
/// a sign.
Iterable<PreviewFinding> _cutText(WidgetTester tester, _Condition condition) =>
    _paragraphs(tester)
        .where(
          (p) => p.overflow != TextOverflow.ellipsis && p.didExceedMaxLines,
        )
        .map(
          (p) => PreviewFinding(
            condition: condition.name,
            rule: 'cut-text',
            detail: '"${p.text.toPlainText()}" does not fit and loses words',
          ),
        );

/// A word wider than its line gets split anywhere, "Wednesd-ay".
Iterable<PreviewFinding> _brokenWords(
  WidgetTester tester,
  _Condition condition,
) =>
    _paragraphs(tester)
        .where(
          (p) =>
              p.softWrap &&
              p.overflow != TextOverflow.ellipsis &&
              !p.didExceedMaxLines &&
              p.getMinIntrinsicWidth(double.infinity) > p.size.width + 1,
        )
        .map(
          (p) => PreviewFinding(
            condition: condition.name,
            rule: 'broken-word',
            detail: '"${p.text.toPlainText()}" breaks in the middle of a word',
          ),
        );

double _contrast(Color a, Color b) {
  final (first, second) = (a.computeLuminance(), b.computeLuminance());
  return (math.max(first, second) + .05) / (math.min(first, second) + .05);
}

/// Text over a picture, where Flutter's own check sees one dark patch and
/// calls it fine. Every quarter of a line needs ground that stands out.
Iterable<PreviewFinding> _sunkenText(
  WidgetTester tester,
  _Condition condition,
  _Pixels pixels,
) sync* {
  for (final paragraph in _paragraphs(tester)) {
    final style = paragraph.text.style;
    final ink = style?.color;
    final text = paragraph.text.toPlainText();
    // See-through ink marks what is switched off.
    if (ink == null || ink.a < 1 || text.trim().isEmpty) continue;
    final size = paragraph.textScaler.scale(style?.fontSize ?? 14);
    final needed = size >= 24 ? 3.0 : 4.5;
    final lines = paragraph
        .getBoxesForSelection(
          TextSelection(baseOffset: 0, extentOffset: text.length),
        )
        .map(
          (line) => MatrixUtils.transformRect(
            paragraph.getTransformTo(null),
            line.toRect(),
          ),
        )
        .where((line) => _isOnTop(tester, paragraph, line.center));
    if (!lines.any((line) => _isSunken(line, ink, needed, pixels))) continue;
    yield PreviewFinding(
      condition: condition.name,
      rule: 'sunken-text',
      detail: '"$text" is too close in color to what lies behind it',
    );
  }
}

bool _isSunken(Rect line, Color ink, double needed, _Pixels pixels) {
  const parts = 4;
  const steps = 14;
  const leastGround = .1; // Heavy letters cover most of a tight line.
  for (var part = 0; part < parts; part++) {
    final colors = [
      for (var x = 0; x < steps; x++)
        for (var y = 0; y < steps; y++)
          pixels.at(
            Offset(
              line.left + line.width * (part + (x + .5) / steps) / parts,
              line.top + line.height * (y + .5) / steps,
            ),
          ),
    ].nonNulls.toList();
    final ground = colors.where((color) => _contrast(ink, color) >= needed);
    if (colors.isNotEmpty && ground.length < colors.length * leastGround) {
      return true;
    }
  }
  return false;
}

/// Whether [target] is what a finger at [point] would meet, not a bar or a
/// sheet above it.
bool _isOnTop(WidgetTester tester, RenderObject target, Offset point) =>
    tester.hitTestOnBinding(point).path.any((entry) => entry.target == target);

Iterable<PreviewFinding> _hiddenClock(
  _Condition condition,
  _Pixels pixels,
  Color ink,
) sync* {
  const tolerated = .25;
  final middle = _clockMiddle(condition);
  final right = condition.size.width;
  for (final (what, from, to) in [
    ('clock', 28.0, 62.0),
    ('signal and battery', right - 76, right - 28),
  ]) {
    final behind = [
      for (var x = from; x <= to; x += 2)
        for (final y in [middle - 6, middle, middle + 6])
          pixels.at(Offset(x, y)),
    ].nonNulls.toList();
    final weak = behind.where((color) => _contrast(ink, color) < 3);
    if (weak.length <= behind.length * tolerated) continue;
    yield PreviewFinding(
      condition: condition.name,
      rule: 'status-bar',
      detail: 'the $what can\'t be read; keep what scrolls below the status '
          'bar, set SystemUiOverlayStyle, or calm the picture behind it',
    );
  }
}

// Fonts ---------------------------------------------------------------------

bool _areFontsLoaded = false;

/// Test runs draw every letter as a box until the real fonts are loaded: the
/// project's own from its manifest, then stand-ins for the system fonts.
Future<void> _loadFonts() async {
  if (_areFontsLoaded) return;
  _areFontsLoaded = true;
  await _loadProjectFonts();
  await _loadSystemFonts();
}

Future<void> _loadProjectFonts() async {
  final String manifest;
  try {
    manifest = await rootBundle.loadString('FontManifest.json');
  } on FlutterError {
    return; // The project declares no fonts.
  }
  for (final entry in jsonDecode(manifest) as List<Object?>) {
    final family = entry! as Map<String, Object?>;
    final loader = FontLoader(family['family']! as String);
    for (final font in family['fonts']! as List<Object?>) {
      loader.addFont(
        rootBundle.load((font! as Map<String, Object?>)['asset']! as String),
      );
    }
    await loader.load();
  }
}

Future<void> _loadSystemFonts() async {
  const weights = ['Light', 'Regular', 'Medium', 'Bold', 'Black'];
  final cache = Platform.resolvedExecutable.split('/artifacts/').first;
  final roboto = [
    for (final weight in weights)
      File('$cache/artifacts/material_fonts/Roboto-$weight.ttf'),
  ].where((file) => file.existsSync()).toList();
  final apple = File('/System/Library/Fonts/SFNS.ttf');
  final appleFiles = apple.existsSync() ? [apple] : roboto;
  await _loadFiles('Roboto', roboto);
  for (final family in const [
    'CupertinoSystemText',
    'CupertinoSystemDisplay',
    '.SF UI Text',
    '.SF UI Display',
  ]) {
    await _loadFiles(family, appleFiles);
  }
}

Future<void> _loadFiles(String family, List<File> files) async {
  if (files.isEmpty) return;
  final loader = FontLoader(family);
  for (final file in files) {
    loader.addFont(file.readAsBytes().then(ByteData.sublistView));
  }
  await loader.load();
}

/// Text without a named font falls back to the phone's own on a device, but to
/// boxes in a test, where the engine can't be told otherwise.
void _nameFonts(WidgetTester tester, TargetPlatform platform) {
  final family =
      platform == TargetPlatform.iOS ? 'CupertinoSystemText' : 'Roboto';
  void visit(RenderObject object) {
    if (object is RenderParagraph) object.text = _named(object.text, family);
    object.visitChildren(visit);
  }

  visit(tester.binding.renderViews.first);
}

InlineSpan _named(InlineSpan span, String family) {
  if (span is! TextSpan || span.style?.fontFamily != null) return span;
  return TextSpan(
    text: span.text,
    style: (span.style ?? const TextStyle()).copyWith(fontFamily: family),
    // The children inherit it, unless they name their own.
    children: span.children,
    recognizer: span.recognizer,
    mouseCursor: span.mouseCursor,
    onEnter: span.onEnter,
    onExit: span.onExit,
    semanticsLabel: span.semanticsLabel,
    semanticsIdentifier: span.semanticsIdentifier,
    locale: span.locale,
    spellOut: span.spellOut,
  );
}

// Contact sheet --------------------------------------------------------------

TextPainter _label(String text, double size, Color color, FontWeight weight) =>
    TextPainter(
      textDirection: TextDirection.ltr,
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: 'Roboto',
          fontSize: size,
          color: color,
          fontWeight: weight,
        ),
      ),
    )..layout();

Future<ui.Image> _sheet(List<_Shot> shots) async {
  const columns = 5;
  const gap = 36.0;
  const caption = 44.0;
  const cell = Size(412, 915);
  final rows = (shots.length / columns).ceil();
  final across = shots.length < columns ? shots.length : columns;
  final size = Size(
    gap + across * (cell.width + gap),
    gap + rows * (cell.height + caption + gap),
  );
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)
    ..drawRect(Offset.zero & size, Paint()..color = const Color(0xFF8A9094));
  for (final (index, shot) in shots.indexed) {
    final origin = Offset(
      gap + index % columns * (cell.width + gap),
      gap + index ~/ columns * (cell.height + caption + gap),
    );
    _label(
      shot.condition.label,
      22,
      const Color(0xFF101416),
      FontWeight.w500,
    ).paint(canvas, origin);
    final frame = (origin + const Offset(0, caption)) & shot.condition.size;
    canvas
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(frame, const Radius.circular(28)))
      ..drawImageRect(
        shot.image,
        Offset.zero & (shot.condition.size * _pixelRatio),
        frame,
        Paint()..filterQuality = FilterQuality.medium,
      )
      ..restore();
  }
  final picture = recorder.endRecording();
  final image = await picture.toImage(size.width.ceil(), size.height.ceil());
  picture.dispose();
  return image;
}

Future<void> _writePng(ui.Image image, String path) async {
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  if (bytes == null) throw StateError('Could not encode $path');
  await File(path).writeAsBytes(bytes.buffer.asUint8List());
}
