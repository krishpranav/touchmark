import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:touchmark_gallery/look/look.dart';
import 'package:touchmark_gallery/look/parts.dart';
import 'package:touchmark_gallery/styles/editorial/editorial.dart';
import 'package:touchmark_gallery/styles/editorial/front_screen.dart';
import 'package:touchmark_gallery/styles/editorial/issue.dart';
import 'package:touchmark_gallery/styles/editorial/story_screen.dart';
import 'package:touchmark_gallery/styles/minimalist/minimalist.dart';
import 'package:touchmark_gallery/styles/minimalist/shelf_screen.dart';
import 'package:touchmark_gallery/styles/minimalist/tea.dart';
import 'package:touchmark_gallery/styles/minimalist/timer_screen.dart';
import 'package:touchmark_gallery/styles/parts_screen.dart';
import 'package:touchmark_gallery/styles/playful/book_screen.dart';
import 'package:touchmark_gallery/styles/playful/playful.dart';
import 'package:touchmark_gallery/styles/playful/spell_screen.dart';
import 'package:touchmark_gallery/styles/playful/words.dart';
import 'package:touchmark_gallery/styles/style_app.dart';
import 'package:touchmark_gallery/styles/technical/price_chart.dart';
import 'package:touchmark_gallery/styles/technical/price_screen.dart';
import 'package:touchmark_gallery/styles/technical/tariff.dart';
import 'package:touchmark_gallery/styles/technical/technical.dart';

import '../phone_view.dart';

void main() {
  Future<void> open(WidgetTester tester, Look look, Widget screen) =>
      openOnPhone(tester, StyleApp(light: look, dark: look, home: screen));

  group('Minimalist', () {
    testWidgets('steeps the tea that was chosen', (tester) async {
      Tea? steeped;
      await open(
        tester,
        Minimalist.light(),
        ShelfScreen(onSteep: (tea) => steeped = tea),
      );

      await tester.tap(find.text('Oolong'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Steep Oolong'));

      expect(steeped?.name, 'Oolong');
      expect(find.text('Heat the water\nto 85°'), findsOneWidget);
    });

    testWidgets('counts down and says when to pour', (tester) async {
      await open(
        tester,
        Minimalist.light(),
        TimerScreen(
          tea: Tea.shelf.first,
          elapsed: const Duration(minutes: 2, seconds: 58),
          onStop: () {},
        ),
      );
      expect(find.text('0:02'), findsOneWidget);

      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('Pour it now'), findsOneWidget);
    });

    test('says a time the way a person would', () {
      expect(clockOf(const Duration(seconds: 161)), '2:41');
      expect(
        spokenTime(const Duration(minutes: 1, seconds: 5)),
        '1 minute 5 seconds',
      );
      expect(spokenTime(Duration.zero), '0 seconds');
    });
  });

  group('Editorial', () {
    testWidgets('opens the story that was tapped', (tester) async {
      Story? opened;
      await open(
        tester,
        Editorial.light(),
        FrontScreen(onRead: (story) => opened = story),
      );

      await tester.tap(find.text(Issue.lead.headline));

      expect(opened, Issue.lead);
    });

    testWidgets('keeps a story for later', (tester) async {
      await open(tester, Editorial.light(), StoryScreen(onListen: () {}));

      await tester.tap(find.byIcon(Icons.bookmark_border));
      await tester.pump();

      expect(find.byIcon(Icons.bookmark), findsOneWidget);
    });
  });

  group('Technical', () {
    testWidgets('reads the price under the finger', (tester) async {
      await open(
        tester,
        Technical.light(),
        PriceScreen(now: DateTime(2026, 5, 4, 9, 41), onPlan: (_) {}),
      );
      expect(find.text('14.2'), findsOneWidget);

      final chart = tester.getRect(find.byType(PriceChart));
      final evening = chart.left + chart.width * 34.5 / 48;
      await tester.tapAt(Offset(evening, chart.center.dy));
      await tester.pump();

      expect(find.text('31.2'), findsOneWidget);
      expect(find.text('at 17:00'), findsOneWidget);
    });

    testWidgets('plans the job for the cheapest hours', (tester) async {
      String? start;
      await open(
        tester,
        Technical.light(),
        PriceScreen(
          now: DateTime(2026, 5, 4, 9, 41),
          onPlan: (time) => start = time,
        ),
      );

      await tester.tap(find.text('Start the dishwasher at 12:30'));

      expect(start, '12:30');
    });

    test('finds the cheapest hours that are still to come', () {
      const day = Tariff([1, 1, 9, 9, 4, 3, 8]);
      expect(day.cheapest(from: 0, length: 2), 0);
      expect(day.cheapest(from: 2, length: 2), 4);
    });

    test('writes money and large numbers as people do', () {
      expect(const Load('Dishwasher', 1.2).costAt(7), '8p');
      expect(const Load('Car', 22).costAt(14.2), '£3.12');
      expect(grouped(1140), '1,140');
      expect(grouped(92), '92');
    });
  });

  group('Playful', () {
    testWidgets('lets a child try again after a wrong letter', (tester) async {
      var solved = 0;
      await open(
        tester,
        Playful.light(),
        SpellScreen(word: Word.cake, onSay: () {}, onSolved: () => solved++),
      );

      await tester.tap(find.bySemanticsLabel('o'));
      await tester.pumpAndSettle();
      expect(solved, 0);
      expect(find.bySemanticsLabel('o, not this one'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('a'));
      await tester.pumpAndSettle();
      expect(solved, 1);
      expect(find.bySemanticsLabel('cake'), findsOneWidget);
    });

    testWidgets('goes on to the next word', (tester) async {
      var next = 0;
      await open(tester, Playful.light(1), BookScreen(onNext: () => next++));

      await tester.tap(find.text('Spell the next one'));

      expect(next, 1);
    });
  });

  group('Every style', () {
    testWidgets('dresses a form that works', (tester) async {
      await open(tester, Technical.light(), const PartsScreen());

      await tester.tap(find.text('Daily'));
      await tester.tap(find.text('Share with the house'));
      await tester.tap(find.text('Add it to today too'));
      await tester.pumpAndSettle();

      final switches = tester.widgetList<Switch>(find.byType(Switch));
      expect(switches.map((it) => it.value), [true, true]);
      expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isFalse);
    });

    testWidgets('opens and closes a menu', (tester) async {
      await open(tester, Editorial.light(), const TroubleScreen());

      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remind me later'));
      await tester.pumpAndSettle();

      expect(find.text('Remind me later'), findsNothing);
    });

    testWidgets('balances a headline to equal rows', (tester) async {
      const style = TextStyle(fontFamily: 'HostGrotesk', fontSize: 30);
      await openOnPhone(
        tester,
        const Center(
          child: SizedBox(
            width: 330,
            child: Balanced('The road that closes in October', style: style),
          ),
        ),
      );

      final text = tester.getSize(find.byType(RichText));
      expect(text.width, lessThan(300));
      expect(tester.getSize(find.byType(Balanced)).width, 330);
    });
  });
}
