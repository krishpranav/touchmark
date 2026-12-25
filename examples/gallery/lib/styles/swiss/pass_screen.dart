import 'package:material_ui/material_ui.dart';

import '../../look/look.dart';
import '../../look/parts.dart';
import 'duotone.dart';
import 'mountain_pass.dart';
import 'passes_screen.dart';

/// One pass: the mountain, printed in the color of the page, and four facts.
class PassScreen extends StatelessWidget {
  const PassScreen({required this.pass, required this.onStart, super.key});

  final MountainPass pass;
  final VoidCallback onStart;

  static const _share = .47; // Of the screen's height, for the mountain.
  static const _seam = [0.0, .3]; // Where the sky takes over from the page.

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final sky = look.isDark ? look.fill : look.field;
    return Field(
      top: sky,
      action: PinnedAction('Take the ${pass.name} road', onPressed: onStart),
      children: [
        Stack(
          children: [
            Container(
              width: double.infinity,
              height: MediaQuery.sizeOf(context).height * _share,
              foregroundDecoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [sky, sky.withValues(alpha: 0)],
                  stops: _seam,
                ),
              ),
              child: Duotone(
                shade: look.isDark ? look.field : const Color(0xFF14060A),
                paper: sky,
                lift: .12,
                child: Image.asset(
                  'assets/places/peak_in_cloud.jpg',
                  fit: BoxFit.cover,
                  alignment: const FractionalOffset(.5, .62),
                  excludeFromSemantics: true,
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: look.margin),
              child: Transform.translate(
                offset: const Offset(-9, 0), // The F carries air.
                child: Poster(pass.name),
              ),
            ),
          ],
        ),
        _Fact('Summit', '${pass.metres} m'),
        _Fact('Road', pass.isOpen ? 'Open until 18:00' : pass.closedBy!),
        const _Fact('Up there', '6°, dry'),
        _Fact('Way', '${pass.from} to ${pass.to}'),
        Divider(color: look.ink),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.name, this.value);

  final String name;
  final String value;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final small = Text(name, style: look.label.copyWith(color: look.ink));
    final large = Text(value, style: look.title.copyWith(color: look.ink));
    return MergeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: look.ink, width: look.stroke),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(look.margin, 12, look.margin, 12),
          child: isTextLarge(context)
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [small, large],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    SizedBox(width: firstColumn(context), child: small),
                    Expanded(child: large),
                  ],
                ),
        ),
      ),
    );
  }
}
