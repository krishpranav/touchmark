import 'package:touchmark_gallery/styles/soft/soft.dart';
import 'package:touchmark_gallery/styles/soft/cat_screen.dart';
import 'package:touchmark_gallery/styles/soft/meals.dart';
import 'package:touchmark_gallery/styles/soft/week_screen.dart';

import 'shots.dart';

void main() {
  final (light, dark) = (Soft.light(), Soft.dark());
  takeBoth(
    'soft-1',
    light: light,
    dark: dark,
    screen: () => CatScreen(onFeed: () {}),
  );
  takeBoth(
    'soft-2',
    light: light,
    dark: dark,
    screen: () => WeekScreen(days: DayOfMeals.week, onPlan: () {}),
  );
}
