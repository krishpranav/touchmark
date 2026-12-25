/// What a designer would find with a ruler. It measures the plain phones only:
/// at large text sizes a screen has other worries.
part of 'preview.dart';

/// Type from here up is a figure or a name, not reading text.
const _display = 40.0;

Future<List<PreviewFinding>> _craft(
  WidgetTester tester,
  _Condition condition,
  _Pixels pixels,
) async {
  if (condition.textScale != 1 || condition.state != PreviewState.full) {
    return const [];
  }
  final screen = Offset.zero & condition.size;
  final lines = _lines(tester).where((line) => line.box.overlaps(screen));
  final pictures = await _pictures(tester, screen);
  final problems = [
    ..._margins(lines, screen),
    ..._edges(lines.toList(), pixels),
    ..._baselines(lines.toList()),
    ..._typeRange(lines),
    ..._posters(lines, screen),
    ..._capitals(lines),
    ..._lonelyWords(lines),
    if (!condition.isAtEnd) ...[
      ..._holes(condition, pixels),
      ..._coveredText(tester, lines, screen),
    ],
    for (final picture in pictures) ...[
      ..._softPicture(picture),
      ..._cutSides(picture, screen, pixels),
      ..._sunkenPicture(picture, screen, pixels),
    ],
    ..._piledPictures(pictures, screen, pixels),
    ..._crowdedText(lines, pictures, screen),
    ..._splitStatusBar(condition, pixels),
  ];
  return [
    for (final (rule, detail) in problems)
      PreviewFinding(condition: condition.name, rule: rule, detail: detail),
  ];
}

typedef _Problem = (String rule, String detail);

// Text -----------------------------------------------------------------------

/// A piece of text as it stands on the screen.
class _Line {
  const _Line(
    this.element,
    this.paragraph,
    this.box,
    this.scale,
    this.control,
  );

  final Element element;
  final RenderParagraph paragraph;
  final Rect box;
  final double scale;

  /// The button or tab it belongs to, which has its own alignment.
  final Element? control;

  String get text => paragraph.text.toPlainText();
  String get name => '"${text.replaceAll('\n', ' ')}"';
  double get size =>
      paragraph.textScaler.scale(paragraph.text.style?.fontSize ?? 14) * scale;
  int get weight => (paragraph.text.style?.fontWeight ?? FontWeight.w400).value;
  bool get isAtStart =>
      paragraph.textAlign == TextAlign.start ||
      paragraph.textAlign == TextAlign.left;

  /// A colon between two digits is set by eye.
  bool get hasWords => text.contains(RegExp(r'[\p{L}\p{N}]', unicode: true));

  Iterable<Rect> rows(int from, int to) => paragraph
      .getBoxesForSelection(TextSelection(baseOffset: from, extentOffset: to))
      .map((box) => box.toRect());

  /// The part of [box] that holds words, on the screen.
  Rect get extent {
    final own = Offset.zero & paragraph.size;
    final words = rows(0, text.trimRight().length)
        .map(own.intersect)
        .reduce((all, row) => all.expandToInclude(row));
    return MatrixUtils.transformRect(paragraph.getTransformTo(null), words);
  }

  int get rowCount =>
      {for (final row in rows(0, text.length)) row.bottom.round()}.length;

  /// Where the first row stands, from the top of the screen.
  double get baseline =>
      box.top +
      paragraph.getDryBaseline(
            paragraph.constraints,
            TextBaseline.alphabetic,
          )! *
          scale;
}

const _controls = ['Button', 'Tab', 'Chip', 'Segment', 'Destination', 'Field'];

Iterable<_Line> _lines(WidgetTester tester) sync* {
  for (final element in find.byType(RichText).evaluate()) {
    final paragraph = element.renderObject;
    if (paragraph is! RenderParagraph || !paragraph.hasSize) continue;
    final text = paragraph.text.toPlainText();
    if (text.trim().isEmpty || _isIcon(text)) continue;
    final transform = paragraph.getTransformTo(null);
    if (transform.entry(1, 0).abs() > .001) continue; // Turned on purpose.
    yield _Line(
      element,
      paragraph,
      MatrixUtils.transformRect(transform, Offset.zero & paragraph.size),
      transform.entry(0, 0),
      _controlAround(element),
    );
  }
}

bool _isIcon(String text) => text.runes.every((rune) => rune >= 0xE000);

Element? _controlAround(Element element) {
  Element? control;
  element.visitAncestorElements((ancestor) {
    final type = ancestor.widget.runtimeType.toString();
    if (_controls.any(type.contains)) control = ancestor;
    return control == null;
  });
  return control;
}

/// Lines that miss the margin by a little. Large type is judged by its ink: a
/// figure carries air on its left, which has to hang outside.
Iterable<_Problem> _edges(List<_Line> lines, _Pixels pixels) sync* {
  const reach = 14.0;
  final free = lines.where((l) => l.control == null && l.isAtStart).toList();
  final small = free.where((l) => l.size < _display);
  final counts = <int, int>{};
  for (final line in small) {
    counts.update(line.box.left.round(), (n) => n + 1, ifAbsent: () => 1);
  }
  if (counts.isEmpty) return;
  final margin =
      counts.entries.reduce((a, b) => b.value > a.value ? b : a).key.toDouble();
  if (counts[margin.round()]! < 2) return;
  for (final line in free) {
    final box = line.box.left - margin;
    if (box.abs() > reach) continue;
    if (line.size < _display) {
      if (box.abs() < 1.5 || box.abs() > 7) continue;
      yield (
        'edge',
        '${line.name} starts ${box.toStringAsFixed(1)} from the margin at '
            '${margin.round()}; put it on the margin or clearly off it',
      );
      continue;
    }
    final ink = _firstInk(line, pixels);
    if (ink == null || (ink - margin) > -5 && (ink - margin) < 5) continue;
    yield (
      'edge',
      'the ink of ${line.name} starts ${(ink - margin).toStringAsFixed(1)} '
          'from the margin at ${margin.round()}; shift it until the first '
          'stem stands on the margin',
    );
  }
}

/// How far left the first row of [line] is really drawn.
double? _firstInk(_Line line, _Pixels pixels) {
  final color = line.paragraph.text.style?.color;
  if (color == null || line.text.isEmpty) return null;
  final row = MatrixUtils.transformRect(
    line.paragraph.getTransformTo(null),
    line.rows(0, 1).firstOrNull ?? Rect.zero,
  );
  const enough = 3; // Rows of ink, so a stray pixel doesn't count.
  // Only where digits and capitals are: the line reaches over what is above.
  final top = line.baseline - line.size * .65;
  for (var x = row.left - 4; x < row.right; x += .5) {
    var hits = 0;
    for (var y = top; y < line.baseline; y += 2) {
      final pixel = pixels.at(Offset(x, y));
      if (pixel != null && _distance(pixel, color) < .12) hits++;
    }
    if (hits >= enough) return x;
  }
  return null;
}

/// Neighbors whose baselines miss each other by a little.
Iterable<_Problem> _baselines(List<_Line> lines) sync* {
  for (final (index, a) in lines.indexed) {
    for (final b in lines.skip(index + 1)) {
      if (a.control != b.control || !a.hasWords || !b.hasWords) continue;
      if (a.rowCount > 1 || b.rowCount > 1) continue;
      final isBeside = a.box.right <= b.box.left || b.box.right <= a.box.left;
      final shared =
          math.min(a.box.bottom, b.box.bottom) - math.max(a.box.top, b.box.top);
      final lower = math.min(a.box.height, b.box.height);
      if (!isBeside || shared < lower * .6) continue;
      final off = (a.baseline - b.baseline).abs();
      if (off < .8 || off > 6) continue;
      yield (
        'baseline',
        '${a.name} and ${b.name} stand ${off.toStringAsFixed(1)} apart; '
            'align the row by baseline',
      );
    }
  }
}

Iterable<_Problem> _typeRange(Iterable<_Line> lines) sync* {
  const mostSizes = 5;
  const mostWeights = 3;
  final sizes = {
    for (final line in lines)
      if (line.size < _display) (line.size * 2).round() / 2,
  }.toList()
    ..sort();
  if (sizes.length > mostSizes) {
    yield (
      'type-sizes',
      '${sizes.length} sizes below $_display (${sizes.join(', ')}); '
          '$mostSizes are enough',
    );
  }
  final weights = {for (final line in lines) line.weight}.toList()..sort();
  if (weights.length > mostWeights) {
    yield (
      'type-weights',
      '${weights.length} weights (${weights.join(', ')}); '
          '$mostWeights are enough',
    );
  }
}

/// Line upon line as wide as the screen. One of them answers a question; three
/// are a front page, and nobody can tell which one they came for.
Iterable<_Problem> _posters(Iterable<_Line> lines, Rect screen) sync* {
  const most = 2;
  const share = .8; // Of the screen, so margins of up to 39 still count.
  final wide = [
    for (final line in lines)
      if (line.size >= _display &&
          line.control == null &&
          line.rowCount == 1 &&
          line.box.width >= screen.width * share)
        line,
  ];
  if (wide.length <= most) return;
  yield (
    'poster',
    '${wide.map((line) => line.name).join(', ')} are all as wide as the '
        'screen; keep the one people came for and set the others in ordinary '
        'type, with the details they need',
  );
}

/// Labels in capitals: the first thing a generated screen puts over a heading.
Iterable<_Problem> _capitals(Iterable<_Line> lines) sync* {
  const least = 8; // Letters, so that REM and LHR pass.
  for (final line in lines) {
    final letters = line.text.replaceAll(RegExp(r'\P{L}', unicode: true), '');
    if (line.size >= _display || letters.length < least) continue;
    if (letters != letters.toUpperCase()) continue;
    if (letters == letters.toLowerCase()) continue; // Has no capitals at all.
    yield ('capitals', '${line.name} is all capitals; use sentence case');
  }
}

/// Words that touch the side of the screen. What runs off it does so on purpose.
Iterable<_Problem> _margins(Iterable<_Line> lines, Rect screen) sync* {
  const least = 10.0; // The narrowest margin of a look is 16.
  const whole = -1.0; // A hair over the side still counts as touching it.
  final touching = [
    for (final line in lines)
      if (line.control == null && line.hasWords)
        if (line.extent case final words)
          if (words.left >= whole && words.right <= screen.right - whole)
            if (words.left < least || words.right > screen.right - least) line,
  ];
  if (touching.isEmpty) return;
  final more = touching.length > 1 ? ' and ${touching.length - 1} more' : '';
  yield (
    'margin',
    '${touching.first.name}$more: words touch the side of the screen; give '
        'them the margin the button has, 16 to 24',
  );
}

/// A single word on the last row of something longer.
Iterable<_Problem> _lonelyWords(Iterable<_Line> lines) sync* {
  const short = .4; // Of the box: a longer word fills its row well enough.
  for (final line in lines) {
    final text = line.text.trimRight();
    final start = text.lastIndexOf(RegExp(r'\s')) + 1;
    if (start == 0 || text.split(RegExp(r'\s+')).length < 4) continue;
    if (line.rowCount < 2) continue;
    final before = line.rows(start - 2, start - 1).lastOrNull;
    final word = line.rows(start, text.length).lastOrNull;
    if (before == null || word == null) continue;
    final isAlone = word.top > before.bottom - 1;
    if (!isAlone || word.width > line.paragraph.size.width * short) continue;
    yield (
      'lonely-word',
      '${line.name} leaves "${text.substring(start)}" alone on its last row; '
          'use Balanced, or fewer words',
    );
  }
}

/// Text that something solid lies on while the screen is at rest: a price under
/// the button. Figures may stand behind a thing on purpose.
Iterable<_Problem> _coveredText(
  WidgetTester tester,
  Iterable<_Line> lines,
  Rect screen,
) sync* {
  for (final line in lines) {
    if (line.size >= _display) continue;
    if (ModalRoute.of(line.element)?.isCurrent == false) continue;
    final toScreen = line.paragraph.getTransformTo(null);
    final window = _window(line.paragraph, screen);
    // The space that ends a row may hang out of the text's own box.
    final box = Offset.zero & line.paragraph.size;
    final isCovered = line
        .rows(0, line.text.length)
        .map(box.intersect)
        .map((row) => MatrixUtils.transformRect(toScreen, row).deflate(1))
        .expand((row) => [row.centerLeft, row.center, row.centerRight])
        .where(window.contains)
        .any((point) => _hasSolidOver(tester, line.paragraph, point));
    if (!isCovered) continue;
    yield (
      'covered-text',
      '${line.name} lies under something solid; leave room for what is pinned '
          'over it',
    );
  }
}

/// The part of [screen] in which [render] is drawn at all: a list cuts off
/// what has scrolled out of it.
Rect _window(RenderObject render, Rect screen) {
  var window = screen;
  RenderObject child = render;
  for (var it = child.parent; it != null; child = it, it = it.parent) {
    final clip = it.describeApproximatePaintClip(child);
    if (clip == null) continue;
    window = window.intersect(
      MatrixUtils.transformRect(it.getTransformTo(null), clip),
    );
  }
  return window;
}

bool _hasSolidOver(
  WidgetTester tester,
  RenderParagraph paragraph,
  Offset point,
) {
  final hit = HitTestResult();
  tester.binding.hitTestInView(hit, point, tester.view.viewId);
  final above = hit.path.map((entry) => entry.target);
  if (above.contains(paragraph)) return false;
  final around = <Object>{};
  for (RenderObject? it = paragraph; it != null; it = it.parent) {
    around.add(it);
  }
  return above.any((target) => !around.contains(target) && _isSolid(target));
}

bool _isSolid(Object target) {
  const solid = .9;
  final color = switch (target) {
    RenderPhysicalShape(:final color) => color,
    RenderPhysicalModel(:final color) => color,
    RenderDecoratedBox(decoration: BoxDecoration(:final color)) => color,
    RenderDecoratedBox(decoration: ShapeDecoration(:final color)) => color,
    // What a ColoredBox draws with, which Flutter keeps to itself.
    RenderBox() when '${target.runtimeType}' == '_RenderColoredBox' =>
      (target as dynamic).color as Color,
    _ => null,
  };
  return color != null && color.a > solid;
}

// Space ----------------------------------------------------------------------

/// The tallest stretch between two things in which nothing happens at all.
Iterable<_Problem> _holes(_Condition condition, _Pixels pixels) sync* {
  const tolerated = .27;
  const step = 2.0;
  final bottom = condition.size.height - condition.bottom;
  var hasStarted = false;
  var from = condition.top;
  var tallest = 0.0;
  Color? last;
  for (var y = condition.top + 4; y < bottom; y += step) {
    final color = _flatRow(condition.size.width, y, pixels);
    final goesOn =
        color != null && last != null && _distance(color, last) < .02;
    if (!goesOn) {
      if (hasStarted) tallest = math.max(tallest, y - from);
      if (color == null) hasStarted = true;
      from = y;
    }
    last = color;
  }
  if (tallest < condition.size.height * tolerated) return;
  yield (
    'hole',
    '${tallest.round()} points in the middle hold nothing; make the big thing '
        'bigger or answer another question there',
  );
}

/// The color of a row of pixels, or null when something is drawn in it.
Color? _flatRow(double width, double y, _Pixels pixels) {
  final first = pixels.at(Offset(1, y));
  if (first == null) return null;
  for (var x = 4.0; x < width; x += 3) {
    final color = pixels.at(Offset(x, y));
    if (color != null && _distance(color, first) > .03) return null;
  }
  return first;
}

double _distance(Color a, Color b) =>
    ((a.r - b.r).abs() + (a.g - b.g).abs() + (a.b - b.b).abs()) / 3;

// Pictures -------------------------------------------------------------------

/// A picture as it stands on the screen, and how much of each of its sides is
/// painted.
class _Picture {
  const _Picture(this.place, this.width, this.sides, this.outline);

  final Rect place;
  final int width;

  /// Left, top, right, bottom, from 0 to 1. Empty for an ordinary photo.
  final List<double> sides;

  /// Points on the edge of the thing and the way out of it, on the screen.
  final List<(Offset, Offset)> outline;

  /// Whether the edge of the thing comes closer to [box] than [distance].
  bool isWithin(double distance, Rect box) {
    final around = box.inflate(distance);
    return around.overlaps(place) &&
        outline.any((step) => around.contains(step.$1));
  }
}

Future<List<_Picture>> _pictures(WidgetTester tester, Rect screen) async {
  final found = <_Picture>[];
  for (final element in find.byType(RawImage).evaluate()) {
    final render = element.renderObject;
    if (render is! RenderImage || render.image == null) continue;
    if (render.color != null) continue; // A shadow, or a shape in one color.
    final image = render.image!;
    final transform = render.getTransformTo(null);
    if (transform.entry(1, 0).abs() > .001) continue; // Turned on purpose.
    final natural = Size(image.width.toDouble(), image.height.toDouble());
    final fitted = applyBoxFit(
      render.fit ?? BoxFit.scaleDown,
      natural,
      render.size,
    );
    if (fitted.source != natural) continue; // Cropped by its own box.
    final place = MatrixUtils.transformRect(
      transform,
      render.alignment
          .resolve(TextDirection.ltr)
          .inscribe(fitted.destination, Offset.zero & render.size),
    );
    if (!place.overlaps(screen) || place.width < 60) continue;
    final shape = (await tester.runAsync(() => _Shape.of(image)))!;
    final window = _window(render, screen); // The rest lies under a bar.
    found.add(
      _Picture(place, image.width, shape.sides, [
        for (final (point, way) in shape.outline)
          if (place.topLeft + point * (place.width / image.width)
              case final spot when window.contains(spot))
            (spot, way),
      ]),
    );
  }
  return found;
}

/// Which pixels of a picture are painted.
class _Shape {
  const _Shape(this.image, this._bytes);

  static Future<_Shape> of(ui.Image image) async =>
      _Shape(image, (await image.toByteData())!);

  final ui.Image image;
  final ByteData _bytes;

  bool _isPainted(int x, int y) =>
      _bytes.getUint8((y * image.width + x) * 4 + 3) > 128;

  /// How much of the left, top, right and bottom side is painted. Empty for an
  /// ordinary photo, which fills its corners.
  List<double> get sides {
    final (right, bottom) = (image.width - 1, image.height - 1);
    final corners = [
      _isPainted(0, 0),
      _isPainted(right, 0),
      _isPainted(0, bottom),
      _isPainted(right, bottom),
    ];
    if (corners.every((corner) => corner)) return const [];
    double share(int count, bool Function(int) test) =>
        [for (var i = 0; i < count; i++) test(i)].where((hit) => hit).length /
        count;
    // The edge of a cut-out fades over its last pixels, a cut one too.
    final deep = [for (var i = 0; i < _depth(image.width); i++) i];
    final high = [for (var i = 0; i < _depth(image.height); i++) i];
    return [
      share(image.height, (y) => deep.any((d) => _isPainted(d, y))),
      share(image.width, (x) => high.any((d) => _isPainted(x, d))),
      share(image.height, (y) => deep.any((d) => _isPainted(right - d, y))),
      share(image.width, (x) => high.any((d) => _isPainted(x, bottom - d))),
    ];
  }

  /// How many pixels from the border still count as the border.
  static int _depth(int length) => math.max(1, (length * .005).round());

  /// The outermost painted pixels, on rows and columns spread over the picture.
  List<(Offset, Offset)> get outline {
    const samples = 40;
    if (sides.isEmpty) return const [];
    List<(Offset, Offset)> ends(int count, int length, Axis along) => [
          for (var i = 0; i < samples; i++)
            ..._ends((i + .5) * count ~/ samples, length, along),
        ];
    return [
      ...ends(image.height, image.width, Axis.horizontal),
      ...ends(image.width, image.height, Axis.vertical),
    ];
  }

  List<(Offset, Offset)> _ends(int at, int length, Axis along) {
    final isRow = along == Axis.horizontal;
    bool test(int i) => isRow ? _isPainted(i, at) : _isPainted(at, i);
    Offset place(int i) => isRow
        ? Offset(i.toDouble(), at.toDouble())
        : Offset(at.toDouble(), i.toDouble());
    final way = isRow ? const Offset(1, 0) : const Offset(0, 1);
    var (first, last) = (0, length - 1);
    while (first < length && !test(first)) {
      first++;
    }
    if (first == length) return const [];
    while (!test(last)) {
      last--;
    }
    return [(place(first), -way), (place(last), way)];
  }
}

Iterable<_Problem> _softPicture(_Picture picture) sync* {
  const least = 1.9; // Pixels to the point. Phones show three.
  final density = picture.width / picture.place.width;
  if (density >= least) return;
  yield (
    'soft-picture',
    'a picture ${picture.width} pixels wide fills '
        '${picture.place.width.round()} points and will look soft; show it '
        'smaller or take a larger one',
  );
}

/// The straight side of a thing that ran out of its photo. It is fine where
/// the screen ends or where it stands on a line.
Iterable<_Problem> _cutSides(
  _Picture picture,
  Rect screen,
  _Pixels pixels,
) sync* {
  const tolerated = .15; // A round thing touches its border too.
  if (picture.sides.isEmpty) return;
  final place = picture.place;
  final checks = [
    ('left', place.left <= screen.left + 1, place.centerLeft, Axis.horizontal),
    ('top', place.top <= screen.top + 1, place.topCenter, Axis.vertical),
    (
      'right',
      place.right >= screen.right - 1,
      place.centerRight,
      Axis.horizontal
    ),
    (
      'bottom',
      place.bottom >= screen.bottom - 1,
      place.bottomCenter,
      Axis.vertical
    ),
  ];
  for (final (index, (side, isOff, middle, axis)) in checks.indexed) {
    if (picture.sides[index] < tolerated || isOff) continue;
    if (_isOnLine(place, middle, axis, pixels)) continue;
    yield (
      'cut-side',
      'a cut-out has a straight $side side in the open; let it run off the '
          'screen there, stand it on an edge, or take another',
    );
  }
}

/// A dark thing on a dark ground, or a pale one on a pale ground: most of its
/// outline can't be told from what lies behind it.
Iterable<_Problem> _sunkenPicture(
  _Picture picture,
  Rect screen,
  _Pixels pixels,
) sync* {
  const inside = 4.0;
  const outside = 3.0;
  const same = .1;
  const tolerated = .45;
  final steps = [
    for (final (point, way) in picture.outline)
      if (screen.deflate(outside).contains(point))
        (pixels.at(point - way * inside), pixels.at(point + way * outside)),
  ];
  if (steps.isEmpty) return;
  final lost = steps.where(
    (step) =>
        step.$1 != null &&
        step.$2 != null &&
        _distance(step.$1!, step.$2!) < same,
  );
  if (lost.length < steps.length * tolerated) return;
  yield (
    'sunken-picture',
    '${lost.length * 100 ~/ steps.length}% of a cut-out\'s outline is lost in '
        'the ground; put it on another color, or light it from behind',
  );
}

/// Things that touch or cover each other on one ground, where they read as a
/// pile. On grounds of different colors, leaning over the edge looks meant.
Iterable<_Problem> _piledPictures(
  List<_Picture> pictures,
  Rect screen,
  _Pixels pixels,
) sync* {
  const air = 8.0;
  for (final (index, a) in pictures.indexed) {
    for (final b in pictures.skip(index + 1)) {
      if (!a.place.inflate(air).overlaps(b.place)) continue;
      final (groundA, groundB) = (_groundOf(a, pixels), _groundOf(b, pixels));
      if (groundA == null || groundB == null) continue;
      if (_distance(groundA, groundB) > .04) continue;
      final near = b.place.inflate(air);
      final isClose = a.outline
          .map((step) => step.$1)
          .where((point) => near.contains(point) && screen.contains(point))
          .any((point) => b.isWithin(air, Rect.fromPoints(point, point)));
      if (!isClose) continue;
      yield (
        'crowded',
        'two cut-outs touch on the same ground; leave ${air.round()} points '
            'between them, or give each a ground of its own color',
      );
    }
  }
}

/// The color most of a thing stands on.
Color? _groundOf(_Picture picture, _Pixels pixels) {
  const outside = 3.0;
  final counts = <Color, int>{};
  for (final (point, way) in picture.outline) {
    final color = pixels.at(point + way * outside);
    if (color != null) counts.update(color, (n) => n + 1, ifAbsent: () => 1);
  }
  if (counts.isEmpty) return null;
  return counts.entries.reduce((a, b) => b.value > a.value ? b : a).key;
}

/// A label squeezed against a thing. A figure may stand behind one on purpose.
Iterable<_Problem> _crowdedText(
  Iterable<_Line> lines,
  List<_Picture> pictures,
  Rect screen,
) sync* {
  const air = 6.0;
  const leading = .2; // Of a row's height: the air above and below its letters.
  for (final line in lines) {
    if (line.size >= _display) continue;
    if (ModalRoute.of(line.element)?.isCurrent == false) continue;
    final toScreen = line.paragraph.getTransformTo(null);
    final window = _window(line.paragraph, screen);
    final isSqueezed = line
        .rows(0, line.text.length)
        .map((row) => MatrixUtils.transformRect(toScreen, row))
        .where(window.overlaps)
        .map(
          (row) => Rect.fromLTRB(
            row.left,
            row.top + row.height * leading,
            row.right,
            row.bottom - row.height * leading,
          ),
        )
        .any((row) => pictures.any((picture) => picture.isWithin(air, row)));
    if (!isSqueezed) continue;
    yield (
      'crowded',
      '${line.name} is squeezed against a picture; keep ${air.round()} points '
          'between them',
    );
  }
}

/// Whether the ground beside the picture changes color where its side is. A
/// line does so from one point to the next, a shadow over many.
bool _isOnLine(Rect place, Offset middle, Axis axis, _Pixels pixels) {
  const reach = 5; // Points a thing may stand off its line.
  const step = .03;
  final ends = switch (axis) {
    Axis.vertical => [
        Offset(place.left - 3, middle.dy),
        Offset(place.right + 3, middle.dy),
      ],
    Axis.horizontal => [
        Offset(middle.dx, place.top - 3),
        Offset(middle.dx, place.bottom + 3),
      ],
  };
  final across =
      axis == Axis.vertical ? const Offset(0, 1) : const Offset(1, 0);
  return ends.any((end) {
    final ground = [
      for (var i = -reach; i <= reach; i++)
        pixels.at(end + across * i.toDouble()),
    ].nonNulls.toList();
    return [
      for (var i = 1; i < ground.length; i++)
        _distance(ground[i - 1], ground[i]),
    ].any((change) => change > step);
  });
}

// Status bar -----------------------------------------------------------------

/// Two flat colors that meet behind the signs: readable, but it looks broken.
Iterable<_Problem> _splitStatusBar(
  _Condition condition,
  _Pixels pixels,
) sync* {
  final right = condition.size.width;
  final behind = [
    for (var x = right - 80; x <= right - 24; x += 2)
      pixels.at(Offset(x, _clockMiddle(condition))),
  ].nonNulls.toList();
  bool isFlat(Iterable<Color> colors) =>
      colors.every((color) => _distance(color, colors.first) < .02);
  for (var i = 2; i < behind.length - 2; i++) {
    if (_distance(behind[i - 1], behind[i]) < .06) continue;
    if (!isFlat(behind.take(i)) || !isFlat(behind.skip(i))) continue;
    yield (
      'status-bar',
      'an edge runs behind the signal and the battery; start what moves below '
          'the status bar',
    );
    return;
  }
}
