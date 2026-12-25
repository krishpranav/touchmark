import 'package:material_ui/material_ui.dart';

import '../../look/look.dart';
import '../../look/parts.dart';
import 'price_chart.dart';
import 'tariff.dart';

/// What electricity costs now, when it is cheapest, and what that saves.
class PriceScreen extends StatefulWidget {
  const PriceScreen({
    required this.now,
    required this.onPlan,
    this.tariff = Tariff.sample,
    super.key,
  });

  final DateTime now;
  final Tariff tariff;
  final ValueChanged<String> onPlan;

  @override
  State<PriceScreen> createState() => _PriceScreenState();
}

class _PriceScreenState extends State<PriceScreen> {
  static const _run = 4; // Two hours, which is what a dishwasher takes.

  late final int _now = Tariff.slotAt(widget.now);
  late final int _cheap = widget.tariff.cheapest(from: _now, length: _run);
  late var _read = _now;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final start = Tariff.timeOf(_cheap);
    return Field(
      action: PinnedAction(
        'Start the dishwasher at $start',
        onPressed: () => widget.onPlan(start),
      ),
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(look.margin, 10, look.margin, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Reading(
                pence: widget.tariff.prices[_read],
                when: _read == _now
                    ? 'until ${Tariff.timeOf(_now + 1)}'
                    : 'at ${Tariff.timeOf(_read)}',
              ),
              const SizedBox(height: 12),
              PriceChart(
                tariff: widget.tariff,
                now: _now,
                read: _read,
                cheap: _cheap,
                cheapLength: _run,
                onRead: (slot) => setState(() => _read = slot),
              ),
              const SizedBox(height: 18),
              _Costs(
                now: widget.tariff.prices[_now],
                later: widget.tariff.average(_cheap, _run),
                start: start,
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ],
    );
  }
}

class _Reading extends StatelessWidget {
  const _Reading({required this.pence, required this.when});

  final double pence;
  final String when;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final figure = Transform.translate(
      offset: const Offset(-5, 0), // Its first digit carries air.
      child: Text(
        pence.toStringAsFixed(1),
        semanticsLabel: '$pence pence for a kilowatt-hour',
        textScaler: TextScaler.noScaling,
        style: look.figure.copyWith(color: look.ink),
      ),
    );
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('p per kWh', style: look.title.copyWith(color: look.ink)),
        Text(when, style: look.body.copyWith(color: look.signal)),
      ],
    );
    if (isTextLarge(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [figure, words],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        figure,
        const SizedBox(width: 10),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 17),
            child: words,
          ),
        ),
      ],
    );
  }
}

/// The same job now and in the cheap hours, side by side.
class _Costs extends StatelessWidget {
  const _Costs({required this.now, required this.later, required this.start});

  final double now;
  final double later;
  final String start;

  @override
  Widget build(BuildContext context) => isTextLarge(context)
      ? _stacked(Look.of(context))
      : _table(Look.of(context));

  Widget _table(Look look) {
    final small = look.label.copyWith(color: look.soft);
    final plain = look.body.copyWith(color: look.ink);
    final strong = look.title.copyWith(color: look.ink);
    return Table(
      columnWidths: const {
        0: FlexColumnWidth(2),
        1: FlexColumnWidth(),
        2: FlexColumnWidth(1.1),
      },
      defaultVerticalAlignment: TableCellVerticalAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        _row(look, ['One run', 'now', 'at $start'], [small, small, small]),
        for (final load in Load.all)
          _row(
            look,
            [load.name, load.costAt(now), load.costAt(later)],
            [plain, plain, strong],
          ),
      ],
    );
  }

  TableRow _row(Look look, List<String> cells, List<TextStyle> styles) =>
      TableRow(
        decoration: BoxDecoration(border: Border(bottom: look.rule)),
        children: [
          for (final (index, cell) in cells.indexed)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Text(
                cell,
                textAlign: index == 0 ? TextAlign.start : TextAlign.end,
                style: styles[index],
              ),
            ),
        ],
      );

  /// For large text: a job, then what it costs, one below the other.
  Widget _stacked(Look look) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final load in Load.all)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Text.rich(
            TextSpan(
              text: '${load.name}\n',
              children: [
                TextSpan(
                  text: '${load.costAt(now)} now, ${load.costAt(later)} later',
                  style: look.body,
                ),
              ],
            ),
            style: look.title.copyWith(color: look.ink),
          ),
        ),
    ],
  );
}
