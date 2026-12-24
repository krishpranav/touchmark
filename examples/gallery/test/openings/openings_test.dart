import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:touchmark_gallery/openings/bands.dart';
import 'package:touchmark_gallery/openings/behind.dart';
import 'package:touchmark_gallery/openings/beside.dart';
import 'package:touchmark_gallery/openings/ground.dart';
import 'package:touchmark_gallery/openings/pages.dart';
import 'package:touchmark_gallery/openings/wall.dart';

import '../phone_view.dart';

void main() {
  test('the skill carries the same openings as the gallery', () {
    const skill = '../../skills/touchmark/references/flutter/openings';
    final files = Directory('lib/openings').listSync().whereType<File>();

    expect(files, isNotEmpty);
    for (final file in files) {
      final name = file.uri.pathSegments.last;
      expect(
        File('$skill/$name').readAsStringSync(),
        file.readAsStringSync(),
        reason: '$name differs; copy it from lib/openings',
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
      await openOnPhone(tester, screen(() => taps++));

      await tester.tap(find.text(label));

      expect(taps, 1);
    });
  }

  testWidgets('swiping to the next cake orders that one', (tester) async {
    final ordered = <String>[];
    await openOnPhone(tester, Pages(onOrder: ordered.add));

    await tester.fling(find.byType(PageView), const Offset(-300, 0), 1200);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Order for Saturday'));

    expect(ordered, ['Dark chocolate']);
  });
}
