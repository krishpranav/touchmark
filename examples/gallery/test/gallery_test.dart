import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:touchmark_gallery/main.dart';

import 'fonts.dart';

Future<void> _open(WidgetTester tester, String name) async {
  await tester.runAsync(loadFonts);
  // A file cached by an earlier test never arrives in the next one.
  rootBundle.clear();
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
    'Sleep tracker': "Set tonight's alarm",
    'Food ordering': 'Bibimbap',
    'Running': 'Pause',
  };
  for (final MapEntry(key: name, value: landmark) in openings.entries) {
    testWidgets('$name opens from the chooser', (tester) async {
      await _open(tester, name);
      expect(find.text(landmark), findsOneWidget);
    });
  }

  testWidgets('a finished run leads to its summary', (tester) async {
    await _open(tester, 'Running');
    await tester.tap(find.text('Pause'));
    await tester.pump();
    await tester.tap(find.text('Finish'));
    await tester.pumpAndSettle();
    expect(find.text('Save run'), findsOneWidget);
  });
}
