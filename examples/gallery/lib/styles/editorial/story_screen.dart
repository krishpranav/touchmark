import 'package:material_ui/material_ui.dart';

import '../../look/look.dart';
import '../../look/parts.dart';
import 'drop_cap.dart';
import 'issue.dart';

/// A story, set to be read: a headline, a drop cap, a photo with its caption
/// and the facts you need to go there.
class StoryScreen extends StatelessWidget {
  const StoryScreen({required this.onListen, super.key});

  final VoidCallback onListen;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final reading = look.body.copyWith(fontSize: 19, color: look.ink);
    Widget inset(Widget child) => Padding(
      padding: EdgeInsets.symmetric(horizontal: look.margin),
      child: child,
    );
    return Field(
      bar: const _Bar(),
      action: PinnedAction(
        'Listen, ${Issue.lead.minutes} minutes',
        onPressed: onListen,
      ),
      children: [
        const SizedBox(height: 8),
        inset(
          Text(
            Issue.lead.headline,
            textScaler: headlineScaler(context),
            style: look.headline.copyWith(fontSize: 60, color: look.ink),
          ),
        ),
        const SizedBox(height: 20),
        inset(
          DropCap(
            Issue.opening,
            style: reading,
            capStyle: look.headline.copyWith(color: look.signal),
            capHeight: .76,
          ),
        ),
        const SizedBox(height: 24),
        const _Photo(),
        const SizedBox(height: 24),
        inset(Text(Issue.rest, style: reading)),
        const SizedBox(height: 28),
        inset(const _Facts()),
        const SizedBox(height: 28),
      ],
    );
  }
}

class _Bar extends StatefulWidget {
  const _Bar();

  @override
  State<_Bar> createState() => _BarState();
}

class _BarState extends State<_Bar> {
  var _isSaved = false;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 8),
    child: Row(
      children: [
        IconButton(
          tooltip: 'Back to this week',
          onPressed: () => Navigator.maybePop(context),
          icon: const Icon(Icons.arrow_back),
        ),
        const Spacer(),
        IconButton(
          tooltip: _isSaved ? 'Saved' : 'Save for later',
          isSelected: _isSaved,
          onPressed: () => setState(() => _isSaved = !_isSaved),
          selectedIcon: const Icon(Icons.bookmark),
          icon: const Icon(Icons.bookmark_outline),
        ),
      ],
    ),
  );
}

/// Runs off the right side, as a photo does in print; the caption keeps to the
/// column.
class _Photo extends StatelessWidget {
  const _Photo();

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Padding(
      padding: EdgeInsets.only(left: look.margin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 1.42,
            child: Image.asset(
              'assets/places/snow_road.jpg',
              fit: BoxFit.cover,
              alignment: const Alignment(0, .36),
              semanticLabel: Issue.caption,
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: EdgeInsets.only(right: look.margin),
            child: Text(
              Issue.caption,
              style: look.label.copyWith(color: look.soft),
            ),
          ),
        ],
      ),
    );
  }
}

class _Facts extends StatelessWidget {
  const _Facts();

  static const _names = 84.0;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final isStacked = isTextLarge(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (name, fact) in Issue.facts)
          DecoratedBox(
            decoration: BoxDecoration(border: Border(top: look.rule)),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Flex(
                direction: isStacked ? Axis.vertical : Axis.horizontal,
                crossAxisAlignment: isStacked
                    ? CrossAxisAlignment.start
                    : CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  SizedBox(
                    width: isStacked ? null : _names,
                    child: Text(
                      name,
                      style: look.title.copyWith(fontSize: 22, color: look.ink),
                    ),
                  ),
                  Flexible(
                    fit: isStacked ? FlexFit.loose : FlexFit.tight,
                    child: Text(
                      fact,
                      style: look.body.copyWith(color: look.ink),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
