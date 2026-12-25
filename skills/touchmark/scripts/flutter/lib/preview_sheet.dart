/// Everything that turns single pictures into one, and what to do with it.
part of 'preview.dart';

/// Registers a test that puts screens which were already rendered side by side
/// in one picture: three styles for one app, or a screen before and after.
///
///     compareTest('change', {'Before': 'home-before', 'After': 'home'});
///
/// The keys are written above the columns, the values are the names that were
/// given to [previewTest]. The picture is `build/touchmark/change.png`.
void compareTest(
  String name,
  Map<String, String> columns, {
  String outDir = 'build/touchmark',
}) {
  testWidgets('comparison: $name', (tester) async {
    await tester.runAsync(() => compare(name, columns, outDir: outDir));
  });
}

/// Draws light over dark, one column for each screen in [columns].
Future<void> compare(
  String name,
  Map<String, String> columns, {
  String outDir = 'build/touchmark',
}) async {
  const rows = {'light': 'Light', 'dark': 'Dark'};
  await _loadFonts();
  final cells = <_Cell>[
    for (final MapEntry(key: file, value: mode) in rows.entries)
      for (final MapEntry(key: title, value: screen) in columns.entries)
        await _saved('$outDir/$screen/$file.png', '$title, $mode'),
  ];
  await _writePng(
    await _grid(cells, columns: columns.length),
    '$outDir/$name.png',
  );
  for (final (_, image, _) in cells) {
    image.dispose();
  }
}

Future<_Cell> _saved(String path, String label) async {
  final file = File(path);
  if (!file.existsSync()) {
    throw StateError('There is no $path. Render that screen first.');
  }
  final codec = await ui.instantiateImageCodec(await file.readAsBytes());
  final image = (await codec.getNextFrame()).image;
  codec.dispose();
  return (
    label,
    image,
    Size(image.width / _pixelRatio, image.height / _pixelRatio),
  );
}

/// What is left to do once no rule finds anything. Rules measure; they can't
/// see that a screen is dull, or that it leaves people asking.
String nextStep(PreviewReport report) =>
    '${report.screen}: ${report.conditions.length} pictures, no findings. '
    'That is not the finish line. Open '
    'build/touchmark/${report.screen}/sheet.png and look. Then have the '
    'pictures judged by someone who sees nothing else, as '
    'build/touchmark/review.md says, before you report.';

/// Fonts of styles that are only being tried on. They are not in the pubspec,
/// so the project stays as it is. Named like `Archivo-500.ttf`.
Future<void> _loadTrialFonts() async {
  final folder = Directory('build/touchmark/fonts');
  if (!folder.existsSync()) return;
  final families = <String, FontLoader>{};
  for (final file in folder.listSync().whereType<File>()) {
    final name = file.uri.pathSegments.last;
    if (!name.endsWith('.ttf')) continue;
    final family = name.split('-').first;
    families
        .putIfAbsent(family, () => FontLoader(family))
        .addFont(file.readAsBytes().then(ByteData.sublistView));
  }
  for (final loader in families.values) {
    await loader.load();
  }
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

Future<ui.Image> _sheet(List<_Shot> shots) => _grid(
      [
        for (final shot in shots)
          (shot.condition.label, shot.image, shot.condition.size),
      ],
      columns: 5,
    );

typedef _Cell = (String label, ui.Image image, Size size);

/// The pictures in rows, each with its name above it.
Future<ui.Image> _grid(List<_Cell> cells, {required int columns}) async {
  const gap = 36.0;
  const caption = 44.0;
  const cell = Size(412, 915);
  final rows = (cells.length / columns).ceil();
  final across = cells.length < columns ? cells.length : columns;
  final size = Size(
    gap + across * (cell.width + gap),
    gap + rows * (cell.height + caption + gap),
  );
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)
    ..drawRect(Offset.zero & size, Paint()..color = const Color(0xFF8A9094));
  for (final (index, (label, shot, shown)) in cells.indexed) {
    final origin = Offset(
      gap + index % columns * (cell.width + gap),
      gap + index ~/ columns * (cell.height + caption + gap),
    );
    _label(
      label,
      22,
      const Color(0xFF101416),
      FontWeight.w500,
    ).paint(canvas, origin);
    final frame = (origin + const Offset(0, caption)) & shown;
    canvas
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(frame, const Radius.circular(28)))
      ..drawImageRect(
        shot,
        Offset.zero & (shown * _pixelRatio),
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
