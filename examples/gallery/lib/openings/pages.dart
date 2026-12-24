import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'parts.dart';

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
      Color(0xFF7FD6FF),
      Color(0xFF05263B),
      Color(0x99227AA8),
    ),
    _Cake(
      'Dark chocolate',
      'Three layers, no nuts, serves 10',
      '£32',
      'chocolate_cake',
      Color(0xFFFFB3C9),
      Color(0xFF3A0716),
      Color(0x99B24A6B),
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
    final cake = _cakes[_index];
    return AnnotatedRegion(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        extendBody: true,
        backgroundColor: cake.field,
        bottomNavigationBar: PinnedAction(
          'Order for Saturday',
          field: isTextLarge(context) ? cake.field : Colors.transparent,
          fill: cake.ink,
          ink: Colors.white,
          style: _words(16, FontWeight.w700, Colors.white),
          onPressed: () => widget.onOrder(cake.name),
        ),
        body: PageView.builder(
          controller: _pages,
          padEnds: false,
          clipBehavior: Clip.none,
          itemCount: _cakes.length,
          onPageChanged: (index) => setState(() => _index = index),
          itemBuilder: (context, index) => _Page(_cakes[index]),
        ),
      ),
    );
  }
}

class _Cake {
  const _Cake(
    this.name,
    this.line,
    this.price,
    this.file,
    this.field,
    this.ink,
    this.shadow,
  );

  final String name;
  final String line;
  final String price;
  final String file;
  final Color field;
  final Color ink;
  final Color shadow;
}

class _Page extends StatelessWidget {
  const _Page(this.cake);

  final _Cake cake;

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height;
    return ColoredBox(
      color: cake.field,
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          20,
          MediaQuery.paddingOf(context).top + 16,
          20,
          16,
        ),
        children: [
          Text(
            cake.name,
            textScaler: headlineScaler(context, most: 1.1),
            style: _words(40, FontWeight.w700, cake.ink),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: height * .42,
            child: Cutout(
              AssetImage('assets/objects/${cake.file}.webp'),
              shadow: cake.shadow,
            ),
          ),
          const SizedBox(height: 30),
          Text(cake.price, style: _words(32, FontWeight.w700, cake.ink)),
          const SizedBox(height: 4),
          Text(cake.line, style: _words(15, FontWeight.w500, cake.ink)),
        ],
      ),
    );
  }
}

TextStyle _words(double size, FontWeight weight, Color ink) => TextStyle(
  fontFamily: 'Unbounded',
  fontSize: size,
  fontWeight: weight,
  height: size > 28 ? 1.08 : 1.45,
  letterSpacing: size > 28 ? -2 : -.3,
  color: ink,
);
