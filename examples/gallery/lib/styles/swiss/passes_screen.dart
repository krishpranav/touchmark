import 'package:material_ui/material_ui.dart';

import '../../look/look.dart';
import '../../look/parts.dart';
import 'mountain_pass.dart';

/// The first screen: every pass, and which of them are shut. A shut road is a
/// bar across the page.
class PassesScreen extends StatelessWidget {
  const PassesScreen({
    required this.passes,
    required this.onOpen,
    required this.onWarn,
    super.key,
  });

  final List<MountainPass> passes;
  final ValueChanged<MountainPass> onOpen;
  final VoidCallback onWarn;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final open = passes.where((pass) => pass.isOpen).length;
    return Field(
      action: PinnedAction('Warn me when one closes', onPressed: onWarn),
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(look.margin, 0, look.margin, 26),
          child: Transform.translate(
            offset: const Offset(-2, 0),
            child: Poster(
              '$open open',
              label: '$open of ${passes.length} open',
            ),
          ),
        ),
        for (final pass in passes) _Row(pass, onTap: () => onOpen(pass)),
        Divider(color: look.ink),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.pass, {required this.onTap});

  final MountainPass pass;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final (ground, ink) = pass.isOpen
        ? (look.field, look.ink)
        : (look.signal, look.onSignal);
    final facts = Text(
      pass.isOpen ? '${pass.metres} m' : '${pass.metres} m\n${pass.closedBy}',
      style: look.label.copyWith(
        color: ink,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
    final name = Text(
      pass.name,
      textScaler: headlineScaler(context),
      style: look.headline.copyWith(color: ink),
    );
    return Semantics(
      button: true,
      label:
          '${pass.name}, ${pass.metres} metres, '
          '${pass.isOpen ? 'open' : 'closed: ${pass.closedBy}'}',
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: ground,
        shape: Border(
          top: BorderSide(color: look.ink, width: look.stroke),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.fromLTRB(look.margin, 12, look.margin, 14),
            child: isTextLarge(context)
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [name, facts],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      SizedBox(width: firstColumn(context), child: facts),
                      Expanded(child: name),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

/// The narrow column that small facts stand in: one of four.
double firstColumn(BuildContext context) =>
    (MediaQuery.sizeOf(context).width - Look.of(context).margin * 2) / 4;
