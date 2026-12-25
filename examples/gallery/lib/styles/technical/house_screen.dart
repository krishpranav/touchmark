import 'package:material_ui/material_ui.dart';

import '../../look/look.dart';
import '../../look/parts.dart';
import 'tariff.dart';

/// What every circuit in the house draws at this moment.
class HouseScreen extends StatelessWidget {
  const HouseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final busiest = Circuit.all.reduce((a, b) => a.watts > b.watts ? a : b);
    return Field(
      action: const _Tabs(),
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(look.margin, 10, look.margin, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text.rich(
                TextSpan(
                  text: grouped(Circuit.total),
                  children: [TextSpan(text: ' W', style: look.headline)],
                ),
                semanticsLabel: '${Circuit.total} watts now',
                textScaler: TextScaler.noScaling,
                style: look.figure.copyWith(fontSize: 88, color: look.ink),
              ),
              const SizedBox(height: 6),
              Text(
                'Everything that is on, at 09:41',
                style: look.body.copyWith(color: look.ink),
              ),
              const SizedBox(height: 20),
              const _Heads(),
            ],
          ),
        ),
        for (final circuit in Circuit.all)
          _Row(circuit, isBusiest: circuit == busiest),
      ],
    );
  }
}

/// The widths the heads and the rows share.
abstract final class _Columns {
  static const day = 76.0;
  static const watts = 72.0;
  static const today = 58.0;
  static const gap = 12.0;
}

class _Heads extends StatelessWidget {
  const _Heads();

  @override
  Widget build(BuildContext context) {
    if (isTextLarge(context)) return const SizedBox.shrink();
    final look = Look.of(context);
    final style = look.label.copyWith(color: look.soft);
    return Row(
      children: [
        Expanded(child: Text('Circuit', style: style)),
        SizedBox(
          width: _Columns.day,
          child: Text('since 00:00', style: style),
        ),
        SizedBox(
          width: _Columns.today + _Columns.gap,
          child: Text('kWh', textAlign: TextAlign.end, style: style),
        ),
        SizedBox(
          width: _Columns.watts,
          child: Text('W now', textAlign: TextAlign.end, style: style),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.circuit, {required this.isBusiest});

  final Circuit circuit;
  final bool isBusiest;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final name = Text(circuit.name, style: look.body.copyWith(color: look.ink));
    final watts = Text(
      grouped(circuit.watts),
      textAlign: TextAlign.end,
      style: look.title.copyWith(color: isBusiest ? look.signal : look.ink),
    );
    final today = Text(
      circuit.today.toStringAsFixed(1),
      textAlign: TextAlign.end,
      style: look.body.copyWith(color: look.soft),
    );
    return Semantics(
      container: true,
      label:
          '${circuit.name}, ${circuit.watts} watts now, '
          '${circuit.today.toStringAsFixed(1)} kilowatt-hours today',
      excludeSemantics: true,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: look.margin),
        child: DecoratedBox(
          decoration: BoxDecoration(border: Border(top: look.rule)),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: isTextLarge(context)
                ? Wrap(
                    spacing: 16,
                    children: [
                      name,
                      watts,
                      Text('W now', style: look.body),
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Expanded(child: name),
                      _Hours(circuit.hours),
                      const SizedBox(width: _Columns.gap),
                      SizedBox(width: _Columns.today, child: today),
                      SizedBox(width: _Columns.watts, child: watts),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

/// The day so far, hour by hour, all rows to the same scale.
class _Hours extends StatelessWidget {
  const _Hours(this.hours);

  final List<double> hours;

  static const _height = 26.0;
  static const _most = 1.5;
  static const _least = 1.0; // So an hour with nothing still counts as one.

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final bars = SizedBox(
      width: _Columns.day,
      height: _height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final hour in hours)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: 2),
                child: ColoredBox(
                  color: look.ink,
                  child: SizedBox(
                    height: (_height * hour / _most).clamp(_least, _height),
                    width: double.infinity,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
    // As a character of a line of text, so the row can align its foot.
    return Text.rich(
      TextSpan(
        children: [
          WidgetSpan(
            alignment: PlaceholderAlignment.aboveBaseline,
            baseline: TextBaseline.alphabetic,
            child: bars,
          ),
        ],
      ),
      textScaler: TextScaler.noScaling,
      style: look.body,
    );
  }
}

class _Tabs extends StatelessWidget {
  const _Tabs();

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(border: Border(top: look.rule)),
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.4,
        child: NavigationBar(
          selectedIndex: 1,
          destinations: const [
            NavigationDestination(icon: Icon(Icons.bar_chart), label: 'Prices'),
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'House',
            ),
            NavigationDestination(icon: Icon(Icons.schedule), label: 'Planned'),
          ],
        ),
      ),
    );
  }
}
