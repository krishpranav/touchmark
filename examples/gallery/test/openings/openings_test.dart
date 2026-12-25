import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:touchmark_gallery/openings/bands.dart';
import 'package:touchmark_gallery/openings/behind.dart';
import 'package:touchmark_gallery/openings/beside.dart';
import 'package:touchmark_gallery/openings/dress.dart';
import 'package:touchmark_gallery/openings/ground.dart';
import 'package:touchmark_gallery/openings/pages.dart';
import 'package:touchmark_gallery/openings/wall.dart';
import 'package:touchmark_gallery/styles/style_app.dart';

import '../phone_view.dart';

void main() {
  test('the skill carries the same code as the gallery', () {
    const skill = '../../skills/touchmark/references/flutter';
    // The dress stays here, so that nobody copies its colors.
    final files = [
      for (final folder in ['look', 'openings'])
        ...Directory('lib/$folder').listSync().whereType<File>(),
    ].where((file) => !file.path.endsWith('dress.dart'));

    final styles = Directory('$skill/styles')
        .listSync(recursive: true)
        .whereType<File>()
        .map((copy) => File(copy.path.replaceFirst('$skill/', 'lib/')));

    expect(files, isNotEmpty);
    expect(styles, hasLength(16));
    for (final file in [...files, ...styles]) {
      final copy = file.path.replaceFirst('lib/', '$skill/');
      expect(
        File(copy).readAsStringSync(),
        file.readAsStringSync(),
        reason: '$copy differs; copy it from ${file.path}',
      );
    }
  });

  for (final (label, screen) in <(String, Widget Function(VoidCallback))>[
    ('Put in basket', (tap) => Behind(onAdd: tap)),
    ('Set a limit for tomorrow', (tap) => Beside(onLimit: tap)),
    ('Add an hour for £3.20', (tap) => Ground(onAdd: tap)),
    ('Show the code at the door', (tap) => Wall(onShow: tap)),
    ('Rainbow lorikeet', (tap) => Bands(onOpen: (_) => tap())),
    ('Order for Saturday', (tap) => Pages(onOrder: (_) => tap())),
  ]) {
    testWidgets('"$label" does something', (tester) async {
      var taps = 0;
      await openOnPhone(tester, _dressed(screen(() => taps++)));

      await tester.tap(find.text(label));

      expect(taps, 1);
    });
  }

  testWidgets('swiping to the next cake orders that one', (tester) async {
    final ordered = <String>[];
    await openOnPhone(tester, _dressed(Pages(onOrder: ordered.add)));

    await tester.fling(find.byType(PageView), const Offset(-300, 0), 1200);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Order for Saturday'));

    expect(ordered, ['Dark chocolate']);
  });
}

Widget _dressed(Widget screen) =>
    StyleApp(light: Dress.pages, dark: Dress.pages, home: screen);
