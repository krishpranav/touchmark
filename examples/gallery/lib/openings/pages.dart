import 'package:material_ui/material_ui.dart';

import '../look/look.dart';
import '../look/parts.dart';

/// Pages: one thing to a page, each on its own color, the next one in sight.
///
/// Good for choosing one of a few by looking: tonight's cakes, a week of
/// looks, plans to pick from.
class Pages extends StatefulWidget {
  const Pages({required this.onOrder, super.key});

  final ValueChanged<String> onOrder;

  @override
  State<Pages> createState() => _PagesState();
}

class _PagesState extends State<Pages> {
  static const _cakes = [
    _Cake(
      'Birthday layers',
      'Six colors of sponge, serves 14',
      '£38',
      'party_cake',
    ),
    _Cake(
      'Dark chocolate',
      'Three layers, no nuts, serves 10',
      '£32',
      'chocolate_cake',
    ),
  ];

  final _pages = PageController(viewportFraction: .9);
  var _index = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final page = look.pairAt(_index);
    final field = page.field;
    final button = look.fillOn(page);
    return AnnotatedRegion(
      value: clockOn(field),
      child: Scaffold(
        extendBody: true,
        backgroundColor: field,
        bottomNavigationBar: PinnedAction(
          'Order for Saturday',
          field: isTextLarge(context) ? field : Colors.transparent,
          fill: button.field,
          ink: button.ink,
          onPressed: () => widget.onOrder(_cakes[_index].name),
        ),
        // Pages start below the clock, so no edge runs behind the battery.
        body: SafeArea(
          bottom: false,
          child: PageView.builder(
            controller: _pages,
            padEnds: false,
            clipBehavior: Clip.none,
            itemCount: _cakes.length,
            onPageChanged: (index) => setState(() => _index = index),
            itemBuilder: (context, index) => _Page(_cakes[index], index: index),
          ),
        ),
      ),
    );
  }
}

class _Cake {
  const _Cake(this.name, this.line, this.price, this.file);

  final String name;
  final String line;
  final String price;
  final String file;
}

class _Page extends StatelessWidget {
  const _Page(this.cake, {required this.index});

  final _Cake cake;
  final int index;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final pair = look.pairAt(index);
    final under = MediaQuery.paddingOf(context).bottom; // Where the button is.
    final isParted = look.pairs.isEmpty && index > 0;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: pair.field,
        border: isParted ? Border(left: look.rule) : null,
      ),
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(look.margin, 12, look.margin, 0),
            sliver: SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: EdgeInsets.only(bottom: under + 20),
                child: _content(context, look, pair),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _content(BuildContext context, Look look, Pair pair) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        cake.name,
        textScaler: headlineScaler(context, most: 1.1),
        style: look.headline.copyWith(color: pair.ink),
      ),
      Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Center(
            child: Cutout(
              AssetImage('assets/objects/${cake.file}.webp'),
              shadow: look.pairs.isEmpty ? null : shadeOf(pair.field),
            ),
          ),
        ),
      ),
      Text(
        cake.price,
        style: look.headline.sized(32).copyWith(color: pair.ink),
      ),
      const SizedBox(height: 4),
      for (final line in [cake.line, 'Order by Thursday, collect from 9'])
        Balanced(line, style: look.body.copyWith(color: pair.ink)),
    ],
  );
}
