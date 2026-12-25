import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:touchmark_flutter/preview.dart';

const _ink = Color(0xFF11242D);
const _paper = Color(0xFFDFE8EB);

Widget _app(Widget child) => WidgetsApp(
      color: _paper,
      builder: (context, _) => AnnotatedRegion(
        value: SystemUiOverlayStyle.dark,
        child: ColoredBox(color: _paper, child: SafeArea(child: child)),
      ),
    );

Widget _text(String text, {double size = 17, FontWeight? weight}) => Text(
      text,
      style: TextStyle(
        fontSize: size,
        fontWeight: weight,
        color: _ink,
        fontFamily: 'Roboto',
      ),
    );

Widget _column(List<Widget> children) => Align(
      alignment: Alignment.topLeft,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: children,
        ),
      ),
    );

/// A dark shape on nothing. [bleeds] runs it into the picture's right side, or
/// up to [short] pixels from it, where a soft edge has faded.
Future<ui.Image> _shape({
  required bool bleeds,
  int size = 600,
  double short = 0,
}) {
  final recorder = ui.PictureRecorder();
  final side = size.toDouble();
  Canvas(recorder).drawRect(
    Rect.fromLTRB(
        side * .2, side * .2, bleeds ? side - short : side * .8, side * .8),
    Paint()..color = _ink,
  );
  return recorder.endRecording().toImage(size, size);
}

void main() {
  late Directory out;
  setUp(() => out = Directory.systemTemp.createTempSync('touchmark_craft'));
  tearDown(() => out.deleteSync(recursive: true));

  Future<PreviewReport> look(
    WidgetTester tester,
    Widget screen, {
    Map<String, String> allow = const {},
  }) =>
      renderPreview(
        tester,
        name: 'screen',
        app: (_) => _app(screen),
        states: const {PreviewState.full},
        allow: allow,
        outDir: out.path,
      );

  Future<Set<String>> rules(WidgetTester tester, Widget screen) async => {
        for (final finding in (await look(tester, screen)).findings)
          if (finding.condition == 'light') finding.rule,
      };

  group('edges', () {
    Widget lines(double shift) => _column([
          _text('Coffee'),
          _text('Water'),
          _text('Time'),
          Padding(
            padding: EdgeInsets.only(left: shift),
            child: _text('Temperature'),
          ),
        ]);

    testWidgets('finds a line that nearly stands on the margin', (t) async {
      expect(await rules(t, lines(3)), {'edge'});
    });

    testWidgets('accepts a line on the margin, or clearly off it', (t) async {
      expect(await rules(t, lines(0)), isEmpty);
      expect(await rules(t, lines(32)), isEmpty);
    });

    testWidgets('finds a large figure whose stem hangs inwards', (t) async {
      Widget figure(double shift) => _column([
            Transform.translate(
              offset: Offset(shift, 0),
              child: _text('120', size: 140),
            ),
            _text('grams of coffee'),
            _text('for two cups'),
            _text('ground coarse'),
          ]);
      expect(await rules(t, figure(0)), {'edge'});
      expect(await rules(t, figure(-13)), isEmpty);
    });
  });

  testWidgets('does not take what is above a figure for its ink', (t) async {
    final screen = _column([
      const SizedBox(width: 300, height: 90, child: ColoredBox(color: _ink)),
      Transform.translate(
        offset: const Offset(-13, -40), // The line reaches into the block.
        child: _text('120', size: 140),
      ),
      _text('grams of coffee'),
      _text('for two cups'),
      _text('ground coarse'),
    ]);
    expect(await rules(t, screen), isEmpty);
  });

  group('baselines', () {
    Widget pair(CrossAxisAlignment alignment) => _column([
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: alignment,
            textBaseline: TextBaseline.alphabetic,
            children: [
              _text('Sourdough', size: 24),
              const SizedBox(width: 40),
              _text('£4'),
            ],
          ),
        ]);

    testWidgets('finds a price that floats beside its label', (t) async {
      expect(await rules(t, pair(CrossAxisAlignment.center)), {'baseline'});
    });

    testWidgets('lets a colon hang between its digits', (t) async {
      final clock = _column([
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _text('06', size: 60),
            Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: _text(':', size: 60),
            ),
            _text('30', size: 60),
          ],
        ),
      ]);
      expect(await rules(t, clock), isEmpty);
    });

    testWidgets('accepts a shared baseline', (t) async {
      expect(await rules(t, pair(CrossAxisAlignment.baseline)), isEmpty);
    });
  });

  group('type', () {
    testWidgets('finds too many sizes', (t) async {
      final screen = _column([
        for (final size in [12.0, 13.0, 14.0, 16.0, 18.0, 21.0, 24.0])
          _text('Size $size', size: size),
      ]);
      expect(await rules(t, screen), contains('type-sizes'));
    });

    testWidgets('finds too many weights', (t) async {
      final screen = _column([
        for (final weight in [
          FontWeight.w300,
          FontWeight.w400,
          FontWeight.w500,
          FontWeight.w700,
        ])
          _text('Weight', weight: weight),
      ]);
      expect(await rules(t, screen), {'type-weights'});
    });

    testWidgets('finds one word left alone on the last line', (t) async {
      Widget para(double width) => _column([
            SizedBox(
              width: width,
              child: _text('The road that closes in October', size: 30),
            ),
          ]);
      expect(await rules(t, para(330)), {'lonely-word'});
      expect(await rules(t, para(250)), isEmpty);
    });
  });

  group('capitals', () {
    testWidgets('finds a label that shouts', (t) async {
      final label = _column([_text('KIRK LANE SINGERS')]);
      expect(await rules(t, label), {'capitals'});
    });

    testWidgets('accepts short names, codes and large type', (t) async {
      final codes = _column([
        _text('REM'),
        _text('BA 2490 to LHR'),
        _text('LUX', size: 48),
      ]);
      expect(await rules(t, codes), isNot(contains('capitals')));
    });
  });

  group('margin', () {
    Widget at(double? left, String text, {double size = 17, double? right}) =>
        Stack(
          children: [
            Positioned(
              left: left,
              top: 80,
              right: right,
              child: _text(text, size: size),
            ),
          ],
        );

    testWidgets('finds words that touch the side of the screen', (t) async {
      expect(await rules(t, at(0, 'Firing 2, shelf B')), {'margin'});
      expect(await rules(t, at(4, 'Fri 10:00', size: 60)), {'margin'});
    });

    testWidgets('finds words that run up to the other side', (t) async {
      expect(await rules(t, at(null, 'See all', right: 3)), {'margin'});
    });

    testWidgets('accepts words with room beside them', (t) async {
      expect(await rules(t, at(20, 'Firing 2, shelf B')), isEmpty);
    });

    testWidgets('accepts a figure that runs off the screen', (t) async {
      expect(await rules(t, at(-60, '48', size: 300)), isEmpty);
    });
  });

  group('covered text', () {
    Widget under(Color cover, {double top = 24}) => Stack(
          children: [
            _column([_text('£38'), _text('Six colors of sponge')]),
            Positioned(
              left: 0,
              right: 0,
              top: top,
              height: 60,
              child: ColoredBox(color: cover),
            ),
          ],
        );

    testWidgets('finds a price that lies under a button', (t) async {
      expect(await rules(t, under(_ink)), contains('covered-text'));
    });

    testWidgets('accepts a button that stands clear of it', (t) async {
      expect(await rules(t, under(_ink, top: 200)), isEmpty);
    });

    testWidgets('accepts a list that ends at the button', (t) async {
      final screen = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 100,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
              children: [
                for (final name in ['Oven', 'Fridge', 'Lights', 'Heating'])
                  SizedBox(height: 50, child: _text(name)),
              ],
            ),
          ),
          const SizedBox(height: 60, child: ColoredBox(color: _ink)),
        ],
      );
      expect(await rules(t, screen), isNot(contains('covered-text')));
    });

    testWidgets('looks at the words, not at the space that ends a row',
        (t) async {
      const row = 'Parked at 09:55, so far.';
      final words = _text('$row $row') as Text;
      final painter = TextPainter(
        text: TextSpan(text: row, style: words.style),
        textDirection: TextDirection.ltr,
      )..layout();
      addTearDown(painter.dispose);
      final screen = Stack(
        children: [
          const Positioned.fill(child: ColoredBox(color: _paper)),
          Positioned(
            left: 24,
            top: 80,
            // As narrow as its words: the space after them hangs out.
            width: painter.width + 1,
            child: words,
          ),
        ],
      );
      expect(await rules(t, screen), isNot(contains('covered-text')));
    });

    testWidgets('accepts something sheer on top', (t) async {
      expect(await rules(t, under(const Color(0x14000000))), isEmpty);
    });
  });

  group('space', () {
    Widget apart(double gap) => _column([
          _text('Next train', size: 30),
          SizedBox(height: gap),
          _text('See later trains'),
        ]);

    testWidgets('finds a hole in the middle of a screen', (t) async {
      expect(await rules(t, apart(400)), {'hole'});
      expect(await rules(t, apart(120)), isEmpty);
    });

    testWidgets('lets a screen off when it says why', (t) async {
      final report = await look(
        t,
        apart(400),
        allow: {'hole': 'the white is the design'},
      );
      expect(report.findings.map((f) => f.rule), isNot(contains('hole')));
      expect(
        File('${out.path}/screen/report.json').readAsStringSync(),
        contains('the white is the design'),
      );
    });
  });

  group('pictures', () {
    Future<Widget> shown(
      WidgetTester tester, {
      required bool bleeds,
      int size = 600,
      Alignment at = Alignment.topLeft,
      double width = 200,
      double short = 0,
    }) async {
      final image = await tester.runAsync(
        () => _shape(bleeds: bleeds, size: size, short: short),
      );
      return Align(
        alignment: at,
        child: SizedBox.square(
          dimension: width,
          child: RawImage(image: image, fit: BoxFit.contain),
        ),
      );
    }

    testWidgets('finds a thing with a side cut straight', (t) async {
      expect(await rules(t, await shown(t, bleeds: true)), {'cut-side'});
      expect(await rules(t, await shown(t, bleeds: false)), isEmpty);
    });

    testWidgets('finds a cut whose last pixels have faded', (t) async {
      final screen = await shown(t, bleeds: true, short: 2);
      expect(await rules(t, screen), contains('cut-side'));
    });

    testWidgets('accepts the cut at the edge of the screen', (t) async {
      final screen = await shown(t, bleeds: true, at: Alignment.topRight);
      expect(await rules(t, screen), isEmpty);
    });

    testWidgets('accepts the cut where the ground changes', (t) async {
      final thing = await shown(t, bleeds: true);
      final screen = Stack(
        children: [
          const Positioned(
            left: 200,
            top: 0,
            bottom: 0,
            width: 193,
            child: ColoredBox(color: Color(0xFFFFFFFF)),
          ),
          thing,
        ],
      );
      expect(await rules(t, screen), isEmpty);
    });

    testWidgets('does not take the thing\'s own shadow for a line', (t) async {
      final thing = await shown(
        t,
        bleeds: true,
        at: Alignment.center,
      );
      final screen = Stack(
        children: [
          Center(
            child: Container(
              width: 200,
              height: 200,
              decoration: const BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: Color(0xCC000000),
                    blurRadius: 34,
                    offset: Offset(0, 14),
                  ),
                ],
              ),
            ),
          ),
          thing,
        ],
      );
      expect(await rules(t, screen), contains('cut-side'));
    });

    testWidgets('finds a dark thing on a dark ground', (t) async {
      final thing = await shown(t, bleeds: false);
      Widget on(Color ground) => ColoredBox(color: ground, child: thing);
      expect(
        await rules(t, on(const Color(0xFF14212A))),
        contains('sunken-picture'),
      );
      expect(await rules(t, on(const Color(0xFFFFC629))), isEmpty);
    });

    /// Two things one above the other, the second [apart] below the first.
    /// The shape leaves a fifth of its picture free on every side.
    Future<Widget> pile(
      WidgetTester tester, {
      required double apart,
      Color second = _paper,
    }) async {
      const free = 40.0;
      final thing = await shown(tester, bleeds: false);
      return Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 180,
            bottom: 0,
            child: ColoredBox(color: second),
          ),
          thing,
          Positioned(left: 0, top: 200 - free * 2 + apart, child: thing),
        ],
      );
    }

    testWidgets('finds things piled on one another', (t) async {
      expect(await rules(t, await pile(t, apart: -30)), {'crowded'});
      expect(await rules(t, await pile(t, apart: 2)), {'crowded'});
      expect(await rules(t, await pile(t, apart: 24)), isEmpty);
    });

    testWidgets('lets a thing lean over the edge of another color', (t) async {
      const band = Color(0xFFFFC629);
      final screen = await pile(t, apart: 10, second: band);
      expect(await rules(t, screen), isEmpty);
    });

    testWidgets('finds a label that a thing nearly touches', (t) async {
      final thing = await shown(t, bleeds: false);
      Widget labelled(double left) => Stack(
            children: [
              thing,
              Positioned(left: left, top: 80, child: _text('Done')),
            ],
          );
      expect(await rules(t, labelled(162)), {'crowded'});
      expect(await rules(t, labelled(180)), isEmpty);
    });

    testWidgets('finds a picture too small for its place', (t) async {
      final screen = await shown(t, bleeds: false, size: 200, width: 300);
      expect(await rules(t, screen), {'soft-picture'});
    });
  });

  testWidgets('finds an edge that runs behind the battery', (tester) async {
    final report = await renderPreview(
      tester,
      name: 'screen',
      app: (_) => const AnnotatedRegion(
        value: SystemUiOverlayStyle.dark,
        child: Row(
          textDirection: TextDirection.ltr,
          children: [
            Expanded(
              child: ColoredBox(
                  color: Color(0xFF9FE8C9), child: SizedBox.expand()),
            ),
            SizedBox(
              width: 50,
              child: ColoredBox(
                  color: Color(0xFFFFC629), child: SizedBox.expand()),
            ),
          ],
        ),
      ),
      states: const {PreviewState.full},
      outDir: out.path,
    );
    expect(
      report.findings.map((finding) => finding.detail),
      contains(contains('an edge runs behind')),
    );
  });

  group('a poster', () {
    Widget wide(String text) => SizedBox(
          width: 345,
          child: FittedBox(fit: BoxFit.fitWidth, child: _text(text, size: 80)),
        );

    testWidgets('is three lines that are all as wide as the screen',
        (tester) async {
      final found = await rules(
        tester,
        _column([wide('Thu 7 May'), wide('19:30'), wide('Town Hall')]),
      );

      expect(found, contains('poster'));
    });

    testWidgets('is not one wide line with ordinary type below it',
        (tester) async {
      final found = await rules(
        tester,
        _column([
          wide('19:30'),
          _text('Thursday 7 May', size: 28),
          _text('Town Hall, side door', size: 20),
        ]),
      );

      expect(found, isNot(contains('poster')));
    });
  });
}
