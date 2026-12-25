import 'package:flutter_test/flutter_test.dart';

import '../bin/fonts.dart';

void main() {
  test('asks for one weight, cut to the letters the app needs', () {
    final uri = cssUri('Zen Maru Gothic', 500, 'Aé €');
    expect(uri.host, 'fonts.googleapis.com');
    expect(uri.queryParameters['family'], 'Zen Maru Gothic:wght@500');
    expect(uri.queryParameters['text'], 'Aé €');
  });

  test('covers English and the other Latin languages by default', () {
    for (final letter in ['a', 'Z', '7', 'é', 'ß', 'Ł', 'ő', '€', '’', '…']) {
      expect(latin, contains(letter));
    }
  });

  test('finds the font file in the style sheet', () {
    const css = '''
@font-face {
  font-family: 'Zen Maru Gothic';
  src: url(https://fonts.gstatic.com/l/font?kit=abc&v=v18) format('truetype');
}''';
    expect(
      fontUri(css),
      Uri.parse('https://fonts.gstatic.com/l/font?kit=abc&v=v18'),
    );
  });

  test('refuses a style sheet without a file Flutter can read', () {
    expect(() => fontUri('/* nothing */'), throwsFormatException);
    expect(
      () => fontUri("src: url(https://fonts.gstatic.com/a) format('woff2');"),
      throwsFormatException,
    );
    expect(
      () => fontUri("src: url(https://example.com/a) format('truetype');"),
      throwsFormatException,
    );
  });

  test('names files the way pubspec entries read', () {
    expect(fileName('Zen Maru Gothic', 700), 'ZenMaruGothic-700.ttf');
  });

  test('looks for the license wherever Google Fonts keeps it', () {
    const root = 'https://raw.githubusercontent.com/google/fonts/main';
    expect(licenseUris('Zen Maru Gothic').map((uri) => '$uri'), [
      '$root/ofl/zenmarugothic/OFL.txt',
      '$root/apache/zenmarugothic/LICENSE.txt',
      '$root/ufl/zenmarugothic/UFL.txt',
    ]);
  });

  test('reads the weights, and refuses anything else', () {
    expect(weightsOf('400,700'), [400, 700]);
    expect(() => weightsOf('400,bold'), throwsFormatException);
    expect(() => weightsOf('450'), throwsFormatException);
  });

  test('prints the pubspec entry', () {
    expect(
        pubspecEntry({
          'Zen Maru Gothic': [400, 700]
        }, 'fonts'),
        '''
  fonts:
    - family: ZenMaruGothic
      fonts:
        - asset: fonts/ZenMaruGothic-400.ttf
          weight: 400
        - asset: fonts/ZenMaruGothic-700.ttf
          weight: 700
''');
  });

  test('lists two families under one heading', () {
    final entry = pubspecEntry({
      'Bellefair': [400],
      'Hanken Grotesk': [400],
    }, 'fonts');

    expect(
        RegExp(r'^  fonts:$', multiLine: true).allMatches(entry), hasLength(1));
    expect(entry, contains('fonts/HankenGrotesk-400.ttf'));
  });
}
