import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:touchmark_flutter/preview.dart';

const _ink = Color(0xFF11242D);
const _paper = Color(0xFFDFE8EB);

Widget _app(Widget child) => WidgetsApp(
      color: _paper,
      // Pale in the dark too, so it has to ask for a dark clock.
      builder: (context, _) => AnnotatedRegion(
        value: SystemUiOverlayStyle.dark,
        child: ColoredBox(
          color: _paper,
          // Flutter's target check skips whatever touches the edge of the screen.
          child: SafeArea(
            minimum: const EdgeInsets.all(24),
            child: Align(alignment: Alignment.topLeft, child: child),
          ),
        ),
      ),
    );

Widget _text(String text, {Color color = _ink}) => Text(
      text,
      style: TextStyle(fontSize: 17, color: color, fontFamily: 'Roboto'),
    );

Widget _button(String label, double size) => Semantics(
      container: true, // Or a lone button merges into the whole screen.
      button: true,
      child: GestureDetector(
        onTap: () {},
        child: SizedBox.square(dimension: size, child: _text(label)),
      ),
    );

/// A picture of one dark color, as a file would hold it.
late Uint8List _drawn;

/// Holds its picture back until it is decoded, as many screens do.
class _LatePicture extends StatefulWidget {
  const _LatePicture();

  @override
  State<_LatePicture> createState() => _LatePictureState();
}

class _LatePictureState extends State<_LatePicture> {
  final _image = MemoryImage(_drawn);
  bool _isReady = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    precacheImage(_image, context).then((_) {
      if (mounted) setState(() => _isReady = true);
    });
  }

  @override
  Widget build(BuildContext context) => SizedBox.square(
        dimension: 200,
        child: _isReady
            ? Image(image: _image, semanticLabel: 'A dark square')
            : null,
      );
}

void main() {
  late Directory out;
  setUp(() => out = Directory.systemTemp.createTempSync('touchmark_preview'));
  tearDown(() => out.deleteSync(recursive: true));

  Future<PreviewReport> render(WidgetTester tester, PreviewBuilder build) =>
      renderPreview(tester, name: 'screen', app: build, outDir: out.path);

  testWidgets('a sound screen passes in all nine conditions', (tester) async {
    final report = await render(tester, (_) => _app(_button('Go', 200)));

    expect(report.findings, isEmpty);
    expect(report.conditions, hasLength(9));
    for (final condition in report.conditions) {
      final image = File('${out.path}/screen/$condition.png');
      expect(image.existsSync(), isTrue, reason: condition);
    }
    expect(
        File('${out.path}/screen/sheet.png').lengthSync(), greaterThan(1000));
  });

  testWidgets('also shows the end of a screen that scrolls', (tester) async {
    final report = await render(
      tester,
      (_) => _app(
        ListView(
          children: [for (var i = 0; i < 60; i++) _text('Row $i of the list')],
        ),
      ),
    );

    expect(report.conditions, hasLength(10));
    expect(report.conditions, contains('light-end'));
    expect(File('${out.path}/screen/light-end.png').existsSync(), isTrue);
  });

  testWidgets('draws text without a named font in the phone\'s own', (
    tester,
  ) async {
    // Fits even at 310% in a real font. In the test font, where a letter is a
    // wide square, it is too long at any size.
    final report = await render(
      tester,
      (_) => _app(
        const SizedBox(
          width: 195,
          child: Row(
            children: [
              Text.rich(
                TextSpan(
                  text: 'illicit',
                  children: [TextSpan(text: ' lilt')],
                ),
                style: TextStyle(fontSize: 17, color: _ink),
              ),
            ],
          ),
        ),
      ),
    );

    expect(report.findings, isEmpty);
  });

  testWidgets('asks the app for every state', (tester) async {
    final states = <PreviewState>[];
    await render(tester, (state) {
      states.add(state);
      return _app(_text('Hello'));
    });

    expect(states.toSet(), PreviewState.values.toSet());
  });

  testWidgets('leaves out states the screen does not have', (tester) async {
    final report = await renderPreview(
      tester,
      name: 'screen',
      app: (_) => _app(_text('Hello')),
      states: const {PreviewState.full},
      outDir: out.path,
    );
    expect(report.conditions, hasLength(6));
  });

  testWidgets('reports content that overflows, and still draws it', (
    tester,
  ) async {
    final report = await render(
      tester,
      (_) => _app(
        SizedBox(
          width: 100,
          child: Row(children: [_text('Far too long for this row')]),
        ),
      ),
    );

    expect(report.findings.map((f) => f.rule), contains('overflow'));
    expect(File('${out.path}/screen/light.png').existsSync(), isTrue);
  });

  testWidgets('reports small targets, missing names and faint text', (
    tester,
  ) async {
    final report = await render(
      tester,
      (_) => _app(
        Column(
          children: [
            _button('Go', 20),
            Semantics(
              container: true,
              child: GestureDetector(
                onTap: () {},
                child: const SizedBox.square(dimension: 60),
              ),
            ),
            _text('Barely there', color: const Color(0xFFC4D0D4)),
          ],
        ),
      ),
    );

    final rules = report.findings.map((f) => f.rule).toSet();
    expect(rules, containsAll(['touch-target', 'control-name', 'contrast']));
  });

  testWidgets('forgives rows that fade at the end of a list', (tester) async {
    Widget list({required int rows, Color color = _ink}) => SizedBox(
          height: 300,
          child: Stack(
            children: [
              ListView(
                children: [
                  for (var row = 0; row < rows; row++)
                    SizedBox(
                        height: 25, child: _text('Row $row', color: color)),
                ],
              ),
              const Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 40,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x00DFE8EB), _paper],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
    Future<Set<String>> faintIn(Widget child) async => {
          for (final finding
              in (await render(tester, (_) => _app(child))).findings)
            if (finding.rule == 'contrast') finding.condition,
        };

    // Scrolled to the end nothing follows, so there the fade is in the way.
    expect(await faintIn(list(rows: 40)), {'light-end'});
    expect(await faintIn(list(rows: 12)), contains('light'));
    expect(
      await faintIn(list(rows: 40, color: const Color(0xFFB9C4C8))),
      contains('light'),
    );
  });

  testWidgets('reports words that vanish without an ellipsis', (tester) async {
    Widget line(TextOverflow overflow) => SizedBox(
          width: 80,
          child: Text(
            'Deep sleep until morning',
            maxLines: 1,
            overflow: overflow,
            style: const TextStyle(
                fontSize: 17, color: _ink, fontFamily: 'Roboto'),
          ),
        );

    final cut = await render(tester, (_) => _app(line(TextOverflow.clip)));
    expect(cut.findings.map((f) => f.rule).toSet(), {'cut-text'});
    expect(cut.findings.first.detail, contains('Deep sleep until morning'));

    final marked = await render(
      tester,
      (_) => _app(line(TextOverflow.ellipsis)),
    );
    expect(marked.findings, isEmpty);
  });

  testWidgets('waits for a picture that the app shows once it is ready', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final recorder = PictureRecorder();
      Canvas(recorder).drawColor(_ink, BlendMode.src);
      final image = await recorder.endRecording().toImage(200, 200);
      _drawn = (await image.toByteData(format: ImageByteFormat.png))!
          .buffer
          .asUint8List();
    });
    await render(tester, (_) => _app(const _LatePicture()));

    final first = await tester.runAsync(() async {
      final bytes = File('${out.path}/screen/light.png').readAsBytesSync();
      final frame = await (await instantiateImageCodec(bytes)).getNextFrame();
      final pixels = (await frame.image.toByteData())!;
      final scale = frame.image.width / 393;
      final (x, y) = ((100 * scale).round(), (160 * scale).round());
      return pixels.getUint8((y * frame.image.width + x) * 4);
    });
    expect(first, _ink.r * 255);
  });

  testWidgets('writes the findings as JSON', (tester) async {
    await render(tester, (_) => _app(_button('Go', 20)));

    final json = jsonDecode(
      File('${out.path}/screen/report.json').readAsStringSync(),
    ) as Map<String, Object?>;
    expect(json['screen'], 'screen');
    final findings = json['findings']! as List<Object?>;
    expect(findings.first, containsPair('rule', 'touch-target'));
  });

  testWidgets('puts the test window back as it was', (tester) async {
    final before = tester.view.physicalSize;
    await render(tester, (_) => _app(_text('Hello')));
    expect(tester.view.physicalSize, before);
  });

  Iterable<String> rulesOf(PreviewReport report, String condition) =>
      report.findings
          .where((finding) => finding.condition == condition)
          .map((finding) => finding.rule);

  testWidgets('finds a word broken across lines', (tester) async {
    final report = await render(
      tester,
      (_) => _app(SizedBox(width: 120, child: _text('Wednesday'))),
    );

    expect(rulesOf(report, 'light'), isNot(contains('broken-word')));
    expect(rulesOf(report, 'text-310'), contains('broken-word'));
  });

  testWidgets('finds text that sinks into what lies behind it', (tester) async {
    Widget on(Color ground) => _app(
          ColoredBox(
            color: ground,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: _text('Asleep by 23:15'),
            ),
          ),
        );
    final sunk = await render(tester, (_) => on(const Color(0xFF000000)));
    final clear = await render(tester, (_) => on(const Color(0xFFFFFFFF)));

    expect(rulesOf(sunk, 'light'), contains('sunken-text'));
    expect(rulesOf(clear, 'light'), isNot(contains('sunken-text')));
  });

  testWidgets('leaves out text that something else covers', (tester) async {
    final report = await render(
      tester,
      (_) => _app(
        Stack(
          children: [
            _text('Under the bar'),
            const Positioned.fill(
              child: AbsorbPointer(child: ColoredBox(color: Color(0xFF000000))),
            ),
          ],
        ),
      ),
    );

    expect(rulesOf(report, 'light'), isNot(contains('sunken-text')));
  });

  testWidgets('finds a clock that can\'t be read, unless the app recolors it', (
    tester,
  ) async {
    const night =
        ColoredBox(color: Color(0xFF000000), child: SizedBox.expand());
    final dark = await render(tester, (_) => night);
    final light = await render(
      tester,
      (_) => const AnnotatedRegion(
        value: SystemUiOverlayStyle.light,
        child: night,
      ),
    );

    expect(rulesOf(dark, 'light'), contains('status-bar'));
    expect(rulesOf(light, 'light'), isNot(contains('status-bar')));
  });

  testWidgets('finds a picture under the signal and the battery', (
    tester,
  ) async {
    final report = await render(
      tester,
      (_) => const ColoredBox(
        color: _paper,
        child: Align(
          alignment: Alignment.topRight,
          child: ColoredBox(
            color: Color(0xFF000000),
            child: SizedBox(width: 120, height: 200),
          ),
        ),
      ),
    );

    expect(rulesOf(report, 'light'), contains('status-bar'));
  });
}
