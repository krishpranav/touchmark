import 'package:flutter/foundation.dart';

/// A thing to spell, with one of its letters left out. Sample data.
@immutable
class Word {
  const Word(
    this.text,
    this.picture, {
    required this.missing,
    required this.choices,
  });

  final String text;
  final String picture;

  /// Which letter is left out, counted from 0.
  final int missing;
  final List<String> choices;

  String get answer => text[missing];

  static const cake = Word(
    'cake',
    'party_cake',
    missing: 1,
    choices: ['o', 'a', 'e'],
  );
}

/// One place in the sticker book.
@immutable
class Prize {
  const Prize(this.word, this.picture, {this.tilt = 0, this.isEarned = true});

  final String word;
  final String picture;
  final double tilt;
  final bool isEarned;

  static const book = [
    Prize('moon', 'full_moon', tilt: -6),
    Prize('rose', 'rose', tilt: 8),
    Prize('chair', 'shell_chair', tilt: -4),
    Prize('fruit', 'pineapple', tilt: 7),
    Prize('bird', 'sparrow', tilt: -5),
    Prize('bike', 'red_bicycle', tilt: -7),
    Prize('skate', 'skateboard', tilt: 10),
    Prize('teapot', 'teapot', tilt: 4),
    Prize('cake', 'party_cake', tilt: -3, isEarned: false),
  ];
}
