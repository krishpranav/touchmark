import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:touchmark_gallery/look/look.dart';
import 'package:touchmark_gallery/styles/brutalist/brutalist.dart';
import 'package:touchmark_gallery/styles/brutalist/lot_screen.dart';
import 'package:touchmark_gallery/styles/brutalist/lots.dart';
import 'package:touchmark_gallery/styles/brutalist/wall_screen.dart';
import 'package:touchmark_gallery/styles/luxury/compare_screen.dart';
import 'package:touchmark_gallery/styles/luxury/luxury.dart';
import 'package:touchmark_gallery/styles/luxury/treasure.dart';
import 'package:touchmark_gallery/styles/luxury/treasure_screen.dart';
import 'package:touchmark_gallery/styles/retro/diner_screen.dart';
import 'package:touchmark_gallery/styles/retro/drink_screen.dart';
import 'package:touchmark_gallery/styles/retro/retro.dart';
import 'package:touchmark_gallery/styles/soft/cat_screen.dart';
import 'package:touchmark_gallery/styles/soft/meals.dart';
import 'package:touchmark_gallery/styles/soft/soft.dart';
import 'package:touchmark_gallery/styles/soft/week_screen.dart';
import 'package:touchmark_gallery/styles/style_app.dart';
import 'package:touchmark_gallery/styles/swiss/mountain_pass.dart';
import 'package:touchmark_gallery/styles/swiss/pass_screen.dart';
import 'package:touchmark_gallery/styles/swiss/passes_screen.dart';
import 'package:touchmark_gallery/styles/swiss/swiss.dart';

import '../phone_view.dart';

void main() {
  Future<void> open(WidgetTester tester, Look look, Widget screen) =>
      openOnPhone(tester, StyleApp(light: look, dark: look, home: screen));

  group('Swiss', () {
    testWidgets('counts the open passes and opens the one tapped', (
      tester,
    ) async {
      MountainPass? opened;
      await open(
        tester,
        Swiss.light(),
        PassesScreen(
          passes: MountainPass.all,
          onOpen: (pass) => opened = pass,
          onWarn: () {},
        ),
      );
      expect(find.text('4 open'), findsOneWidget);

      await tester.tap(find.text('Grimsel'));

      expect(opened?.closedBy, 'Snow');
    });

    testWidgets('says what keeps a pass shut', (tester) async {
      final grimsel = MountainPass.all[2];
      await open(
        tester,
        Swiss.light(),
        PassScreen(pass: grimsel, onStart: () {}),
      );

      expect(find.text('Snow'), findsOneWidget);
      expect(find.text('Open until 18:00'), findsNothing);
    });
  });

  group('Luxury', () {
    testWidgets('keeps the thing of the day', (tester) async {
      var kept = 0;
      await open(
        tester,
        Luxury.light(),
        TreasureScreen(treasure: Treasure.watch, onKeep: () => kept++),
      );

      await tester.tap(find.text('Keep in my cabinet'));

      expect(kept, 1);
    });

    testWidgets('draws two things to the same scale', (tester) async {
      await open(
        tester,
        Luxury.light(),
        CompareScreen(
          left: Treasure.painted,
          right: Treasure.green,
          onSwap: () {},
        ),
      );

      double heightOf(Treasure thing) =>
          tester.getSize(find.bySemanticsLabel(thing.name).first).height;
      expect(
        heightOf(Treasure.painted) / heightOf(Treasure.green),
        closeTo(10.2 / 8.4, .01),
      );
    });
  });

  group('Soft', () {
    testWidgets('gives the cat a meal', (tester) async {
      var meals = 0;
      await open(tester, Soft.light(), CatScreen(onFeed: () => meals++));

      await tester.tap(find.text('Give Miso a meal'));

      expect(meals, 1);
    });

    testWidgets('opens on the largest day and reads out the one tapped', (
      tester,
    ) async {
      await open(
        tester,
        Soft.light(),
        WeekScreen(days: DayOfMeals.week, onPlan: () {}),
      );
      expect(find.text('205 g'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Monday, 150 grams'));
      await tester.pumpAndSettle();

      expect(find.text('150 g'), findsOneWidget);
      expect(find.text('20 g less than planned.'), findsOneWidget);
    });

    test('praises a day that kept to the plan', () {
      expect(
        const DayOfMeals('Tuesday', DayOfMeals.plan).verdict,
        'Just what the vet said.',
      );
    });
  });

  group('Brutalist', () {
    testWidgets('sells what is on the screen', (tester) async {
      var sold = 0;
      await open(
        tester,
        Brutalist.light(),
        LotScreen(lot: Lot.cruiser, onBuy: () => sold++),
      );

      await tester.tap(find.text('€45'));

      expect(sold, 1);
    });

    testWidgets('opens the cell that is tapped', (tester) async {
      Lot? opened;
      await open(
        tester,
        Brutalist.dark(),
        WallScreen(onOpen: (lot) => opened = lot, onSell: () {}),
      );

      await tester.tap(find.text('€320'));

      expect(opened?.name, 'Camera');
    });
  });

  group('Retro', () {
    testWidgets('adds up what is picked', (tester) async {
      int? ordered;
      await open(
        tester,
        Retro.light(),
        DinerScreen(onOrder: (cents) => ordered = cents),
      );

      await tester.tap(find.text('Double'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(r'Order for $22.00'));

      expect(ordered, 2200);
    });

    testWidgets('has no order without a burger', (tester) async {
      await open(tester, Retro.light(), DinerScreen(onOrder: (_) {}));

      await tester.tap(find.text('Classic'));
      await tester.pumpAndSettle();

      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(find.text('Pick a burger'), findsOneWidget);
      expect(button.onPressed, isNull);
    });

    testWidgets('prices the size that is chosen', (tester) async {
      int? added;
      await open(
        tester,
        Retro.dark(),
        DrinkScreen(onAdd: (cents) => added = cents),
      );

      await tester.tap(find.text('Jug'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(r'Add for $8.90'));

      expect(added, 890);
    });
  });
}
