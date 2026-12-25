import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:touchmark_gallery/gallery.dart';

import 'fonts.dart';

Future<void> _open(WidgetTester tester, String name) async {
  await tester.runAsync(loadFonts);
  // A file cached by an earlier test never arrives in the next one.
  rootBundle.clear();
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(393, 852);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const Gallery());
  await tester.tap(find.text(name));
  await tester.pump();
  // The map is read from disk, which only real time can finish.
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 300)),
  );
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  const openings = {
    'Minimalist': 'Steep Sencha',
    'Editorial': 'Slow Roads',
    'Swiss': '4 open',
    'Luxury': 'Watch, 1813',
    'Soft': 'Give Miso a meal',
    'Playful': 'I can spell',
    'Brutalist': 'Hall 4',
    'Retro': 'Burgers',
    'Technical': 'House',
    'Atmospheric': "Set tonight's alarm",
    'Bold': 'Bibimbap',
    'Sporty': 'Pause',
  };
  for (final MapEntry(key: name, value: landmark) in openings.entries) {
    testWidgets('$name opens from the chooser', (tester) async {
      await _open(tester, name);
      expect(find.text(landmark), findsOneWidget);
    });
  }

  testWidgets('a finished run leads to its summary', (tester) async {
    await _open(tester, 'Sporty');
    await tester.tap(find.text('Pause'));
    await tester.pump();
    await tester.tap(find.text('Finish'));
    await tester.pumpAndSettle();
    expect(find.text('Save run'), findsOneWidget);
  });
}
