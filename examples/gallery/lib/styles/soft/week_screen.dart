import 'package:material_ui/material_ui.dart';

import '../../look/look.dart';
import '../../look/parts.dart';
import 'meals.dart';

/// A week of meals as seven round bars. Tap one to read it.
class WeekScreen extends StatefulWidget {
  const WeekScreen({required this.days, required this.onPlan, super.key});

  final List<DayOfMeals> days;
  final VoidCallback onPlan;

  @override
  State<WeekScreen> createState() => _WeekScreenState();
}

class _WeekScreenState extends State<WeekScreen> {
  static const _share = .47; // Of the screen's height, for the tallest bar.
  static const _gap = 8.0; // It belongs to the bars, so a thumb finds them.

  late int _chosen = widget.days.indexWhere((day) => day.grams == _most);

  int get _most =>
      widget.days.map((day) => day.grams).reduce((a, b) => a > b ? a : b);

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final day = widget.days[_chosen];
    final perGram = MediaQuery.sizeOf(context).height * _share / _most;
    return Field(
      action: PinnedAction('Change the plan', onPressed: widget.onPlan),
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(look.margin, 4, look.margin, 28),
          child: Semantics(
            liveRegion: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: look.figure.fontSize,
                  child: FittedBox(
                    child: Text(
                      '${day.grams} g',
                      textScaler: TextScaler.noScaling,
                      style: look.figure.copyWith(color: look.ink),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(day.name, style: look.title.copyWith(color: look.ink)),
                Text(day.verdict, style: look.body.copyWith(color: look.ink)),
              ],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: look.margin - _gap / 2),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final (index, day) in widget.days.indexed)
                Expanded(
                  child: _Bar(
                    day,
                    height: day.grams * perGram,
                    gap: _gap,
                    isChosen: index == _chosen,
                    onTap: () => setState(() => _chosen = index),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar(
    this.day, {
    required this.height,
    required this.gap,
    required this.isChosen,
    required this.onTap,
  });

  final DayOfMeals day;
  final double height;
  final double gap;
  final bool isChosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Semantics(
      button: true,
      selected: isChosen,
      label: '${day.name}, ${day.grams} grams',
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: height,
          margin: EdgeInsets.symmetric(horizontal: gap / 2),
          alignment: Alignment.bottomCenter,
          padding: const EdgeInsets.only(bottom: 14),
          decoration: ShapeDecoration(
            color: isChosen ? look.signal : look.raised,
            shape: const StadiumBorder(),
          ),
          child: Text(
            day.letter,
            textScaler: TextScaler.noScaling,
            style: look.title.copyWith(
              color: isChosen ? look.onSignal : look.ink,
            ),
          ),
        ),
      ),
    );
  }
}
