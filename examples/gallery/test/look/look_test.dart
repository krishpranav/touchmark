import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:touchmark_gallery/look/look.dart';
import 'package:touchmark_gallery/styles/bold/bold.dart';
import 'package:touchmark_gallery/styles/brutalist/brutalist.dart';
import 'package:touchmark_gallery/styles/editorial/editorial.dart';
import 'package:touchmark_gallery/styles/luxury/luxury.dart';
import 'package:touchmark_gallery/styles/minimalist/minimalist.dart';
import 'package:touchmark_gallery/styles/playful/playful.dart';
import 'package:touchmark_gallery/styles/retro/retro.dart';
import 'package:touchmark_gallery/styles/soft/soft.dart';
import 'package:touchmark_gallery/styles/sporty/sporty.dart';
import 'package:touchmark_gallery/styles/swiss/swiss.dart';
import 'package:touchmark_gallery/styles/technical/technical.dart';

import '../styles/all_styles.dart';

/// The color sets that a style offers besides its first.
final _otherSets = <(String, Look)>[
  for (final ink in [Minimalist.blue, Minimalist.pine]) ...[
    ('minimalist $ink', Minimalist.light(ink)),
    ('minimalist $ink by night', Minimalist.dark(ink)),
  ],
  for (final page in [Editorial.sky, Editorial.lime]) ...[
    ('editorial $page', Editorial.light(page)),
    ('editorial $page by night', Editorial.dark(page)),
  ],
  for (final panel in [Technical.steel, Technical.sand]) ...[
    ('technical $panel', Technical.light(panel)),
    ('technical $panel by night', Technical.dark(panel)),
  ],
  for (var field = 0; field < Playful.fields.length; field++) ...[
    ('playful $field', Playful.light(field)),
    ('playful $field by night', Playful.dark(field)),
  ],
  for (final colors in [Swiss.yellow, Swiss.blue]) ...[
    ('swiss ${colors.field}', Swiss.light(colors)),
    ('swiss ${colors.field} by night', Swiss.dark(colors)),
  ],
  for (final colors in [Luxury.sage, Luxury.ice]) ...[
    ('luxury ${colors.field}', Luxury.light(colors)),
    ('luxury ${colors.field} by night', Luxury.dark(colors)),
  ],
  for (final colors in [Soft.butter, Soft.sky]) ...[
    ('soft ${colors.field}', Soft.light(colors)),
    ('soft ${colors.field} by night', Soft.dark(colors)),
  ],
  for (final colors in [Bold.leaf, Bold.sky]) ...[
    ('bold ${colors.field}', Bold.light(colors)),
    ('bold ${colors.field} by night', Bold.dark(colors)),
  ],
  for (final colors in [Sporty.ice, Sporty.lilac]) ...[
    ('sporty ${colors.field}', Sporty.light(colors)),
    ('sporty ${colors.field} by night', Sporty.dark(colors)),
  ],
  ('brutalist white', Brutalist.light(colors: Brutalist.white)),
  ('brutalist orange', Brutalist.light(signal: Brutalist.orange)),
  ('brutalist cyan by night', Brutalist.dark(signal: Brutalist.cyan)),
];

void main() {
  const readable = 4.5; // WCAG AA for text of any size.
  const large = 3.0; // The same for type from 24 points up.

  group('contrast in', () {
    final looks = [
      for (final (name, light, dark) in styles) ...[
        (name, light),
        ('$name by night', dark),
      ],
      ..._otherSets,
    ];
    for (final (name, look) in looks) {
      test(name, () {
        final pairs = {
          'ink on field': (look.ink, look.field),
          'soft on field': (look.soft, look.field),
          'fault on field': (look.fault, look.field),
          'ink on raised': (look.ink, look.raised),
          'soft on raised': (look.soft, look.raised),
          'button': (look.onFill, look.fill),
          'signal': (look.onSignal, look.signal),
          for (final (index, pair) in look.pairs.indexed)
            'pair $index': (pair.ink, pair.field),
        };
        for (final MapEntry(:key, value: (ink, ground)) in pairs.entries) {
          expect(contrast(ink, ground), greaterThan(readable), reason: key);
        }
        expect(contrast(look.accent, look.field), greaterThan(large));
      });
    }
  });

  test('takes the ink for type where the signal is too weak', () {
    final brutalist = Brutalist.light();

    expect(brutalist.accent, brutalist.ink);
    expect(Brutalist.dark().accent, Brutalist.green);
  });

  test('thins the ink only as far as it can still be read', () {
    for (final ink in [Minimalist.black, Minimalist.blue, Minimalist.pine]) {
      for (final look in [Minimalist.light(ink), Minimalist.dark(ink)]) {
        expect(
          contrast(Minimalist.unchosen(look), look.field),
          inInclusiveRange(3, 3.6),
        );
      }
    }
  });

  test('turns a button over where it would melt into the page', () {
    final look = Retro.dark();

    expect(look.fillOn(look.pairAt(0)).field, Retro.brown);
    expect(look.fillOn(Pair(look.field, look.ink)).field, Retro.mustard);
  });

  test('keeps the letters as close as they were at another size', () {
    const style = TextStyle(fontSize: 40, letterSpacing: -2);

    expect(style.sized(20).letterSpacing, -1);
    expect(style.sized(20).fontSize, 20);
    expect(const TextStyle(fontSize: 40).sized(20).letterSpacing, isNull);
  });
}
