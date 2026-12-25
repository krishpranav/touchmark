import 'package:flutter_test/flutter_test.dart';

import '../bin/source.dart';

void main() {
  test('blanks comments and strings, and keeps every position', () {
    const code = "final a = 'Card('; // Card(\nCard(); /* Card( */ b();";
    final source = Source('a.dart', code);

    expect(source.code.length, code.length);
    expect('Card('.allMatches(source.code), hasLength(1));
    expect(source.lineOf(source.code.indexOf('Card(')), 2);
  });

  test('reads what strings say, and the code inside them', () {
    final source = Source('a.dart', r'''
Text('Hello ${store.name('x')}, it\'s $day');
Text("""two
lines""");
RegExp(r'\d+\');
''');

    expect(source.strings.map((string) => string.text), [
      r"Hello ${store.name('x')}, it\'s $day",
      'two\nlines',
      r'\d+\',
    ]);
    expect(source.code, contains('store.name('));
    expect(source.strings[1].line, 2);
  });

  test('finds the end of a call, brackets in strings aside', () {
    final source = Source('a.dart', "f(g(1), ')', [2]) + h()");

    expect(source.callAt(source.code.indexOf('(')), "(g(1), ' ', [2])");
  });
}
