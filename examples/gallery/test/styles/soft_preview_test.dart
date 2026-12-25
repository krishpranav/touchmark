import 'package:touchmark_gallery/styles/soft/cat_screen.dart';
import 'package:touchmark_gallery/styles/soft/meals.dart';
import 'package:touchmark_gallery/styles/soft/week_screen.dart';
import 'package:touchmark_gallery/styles/soft/soft.dart';

import 'style_preview.dart';

void main() {
  final looks = (light: Soft.light(), dark: Soft.dark());
  previewStyle('soft-cat', looks, CatScreen(onFeed: () {}));
  previewStyle(
    'soft-week',
    looks,
    WeekScreen(days: DayOfMeals.week, onPlan: () {}),
  );
  previewParts('soft', looks);
}
