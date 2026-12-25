import 'package:material_ui/material_ui.dart';

import '../look/look.dart';
import '../look/parts.dart';

/// Wall: the one fact people came for, as wide as the screen, and around it
/// everything else they need to act on it.
///
/// Good when there is nothing to photograph: times, seats, scores, words. Only
/// one line is this large. A second one would make it a poster.
class Wall extends StatelessWidget {
  const Wall({required this.onShow, super.key});

  final VoidCallback onShow;

  static const _places = [('Screen', '3'), ('Row', 'F'), ('Seat', '12')];
  static const _evening = [
    ('20:30', 'Doors open', '11 minutes away on foot'),
    ('20:45', 'The film starts', '104 minutes, with subtitles'),
    ('22:29', 'It ends', 'Last tram at 22:48'),
  ];

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Field(
      action: PinnedAction('Show the code at the door', onPressed: onShow),
      // Three groups that share what height a phone has to spare.
      rest: Padding(
        padding: EdgeInsets.fromLTRB(look.margin, 12, look.margin, 20),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [_Fact(), _Seat(_places), _Evening(_evening)],
        ),
      ),
      children: const [],
    );
  }
}

/// What it is, when and where, and the one line that is as wide as the screen.
class _Fact extends StatelessWidget {
  const _Fact();

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Balanced(
          'The Third Man',
          style: look.headline.copyWith(color: look.ink),
          scaler: headlineScaler(context),
        ),
        const SizedBox(height: 4),
        Balanced(
          'Tonight at the Astor, in 34 minutes',
          style: look.label.sized(17).copyWith(color: look.ink),
        ),
        const SizedBox(height: 16),
        Poster('20:45', style: look.figure.copyWith(color: look.accent)),
        const SizedBox(height: 20),
      ],
    );
  }
}

/// Where to go, to be read while walking. Each value has its name, so nobody
/// has to know that F is a row.
class _Seat extends StatelessWidget {
  const _Seat(this.places);

  final List<(String, String)> places;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Wrap(
        spacing: 32,
        runSpacing: 8,
        children: [
          for (final (name, value) in places)
            MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: look.label.copyWith(color: look.soft)),
                  Text(value, style: look.headline.copyWith(color: look.ink)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

typedef _Moment = (String time, String what, String detail);

/// When, what, and the one detail that helps. The times take the width their
/// typeface needs, so the words beside them stand in one line.
class _Evening extends StatelessWidget {
  const _Evening(this.moments);

  final List<_Moment> moments;

  static const _air = EdgeInsets.symmetric(vertical: 14);

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final rule = BorderSide(color: look.line, width: look.stroke);
    final title = look.title.copyWith(color: look.ink);
    Widget words(_Moment moment) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(moment.$2, style: title),
        Text(moment.$3, style: look.label.copyWith(color: look.soft)),
      ],
    );
    if (isTextLarge(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final moment in moments)
            DecoratedBox(
              decoration: BoxDecoration(border: Border(top: rule)),
              child: Padding(
                padding: _air,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(moment.$1, style: title),
                    words(moment),
                  ],
                ),
              ),
            ),
        ],
      );
    }
    return Table(
      border: TableBorder(top: rule, horizontalInside: rule),
      columnWidths: const {0: IntrinsicColumnWidth()},
      defaultVerticalAlignment: TableCellVerticalAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        for (final moment in moments)
          TableRow(
            children: [
              Padding(
                padding: _air.copyWith(right: 20),
                child: Text(moment.$1, softWrap: false, style: title),
              ),
              Padding(padding: _air, child: words(moment)),
            ],
          ),
      ],
    );
  }
}
