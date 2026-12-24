/// Downloads a Google Fonts family cut down to the letters an app needs, so a
/// 4 MB file becomes about 25 KB.
///
///     dart fonts.dart "Zen Maru Gothic" 400,500,700 fonts
///
/// Add a fourth argument with extra letters for languages outside Latin.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

const _usage =
    'Usage: dart fonts.dart "<family>" <weights> <folder> [extra letters]';
const _wrongUsage = 64;
const _failed = 1;
const _patience = Duration(seconds: 20);

/// English, the other Latin languages, and the marks that go with them.
final String latin = String.fromCharCodes([
  for (var c = 0x20; c < 0x7F; c++) c,
  for (var c = 0xA0; c < 0x180; c++) c,
  ...'‘’‚“”„…–—•−×€™'.codeUnits,
]);

Future<void> main(List<String> arguments) async {
  if (arguments.length < 3 || arguments.length > 4) {
    stderr.writeln(_usage);
    exitCode = _wrongUsage;
    return;
  }
  if (!File('pubspec.yaml').existsSync()) {
    stderr.writeln('No pubspec.yaml here. Run this in the project.');
    exitCode = _failed;
    return;
  }
  final [family, weightList, folder, ...rest] = arguments;
  final client = HttpClient();
  try {
    final weights = weightsOf(weightList);
    await Directory(folder).create(recursive: true);
    for (final weight in weights) {
      final css =
          await _fetch(client, cssUri(family, weight, latin + rest.join()));
      final font = await _fetch(client, fontUri(utf8.decode(css)));
      final file = File('$folder/${fileName(family, weight)}');
      await file.writeAsBytes(font);
      stdout.writeln('${file.path}, ${font.length ~/ 1024} KB');
    }
    stdout
      ..writeln('\nAdd this under "flutter:" in pubspec.yaml:\n')
      ..write(pubspecEntry(family, weights, folder))
      ..writeln();
    await _saveLicense(client, family, folder);
  } on FormatException catch (error) {
    stderr.writeln(error.message);
    exitCode = _failed;
  } on HttpException catch (error) {
    stderr.writeln('Could not download $family: ${error.message}');
    exitCode = _failed;
  } on TimeoutException {
    stderr.writeln('Could not download $family: no answer in time');
    exitCode = _failed;
  } on IOException catch (error) {
    stderr.writeln('Could not download $family: $error');
    exitCode = _failed;
  } finally {
    client.close(force: true);
  }
}

/// The fonts work without their license file, but may not be shipped without
/// it, so a missing one is reported and does not undo the download.
Future<void> _saveLicense(
  HttpClient client,
  String family,
  String folder,
) async {
  for (final uri in licenseUris(family)) {
    try {
      final text = await _fetch(client, uri);
      final file = File('$folder/${uri.pathSegments.last}');
      await file.writeAsBytes(text);
      stdout.writeln('The license is in ${file.path}. Ship it with the app.');
      return;
    } on IOException {
      continue; // Each family is under one of the three.
    } on TimeoutException {
      break;
    }
  }
  stderr.writeln(
    'No license file found. Add the one from fonts.google.com before shipping.',
  );
}

List<Uri> licenseUris(String family) {
  final folder = family.replaceAll(' ', '').toLowerCase();
  return [
    for (final path in [
      'ofl/$folder/OFL.txt',
      'apache/$folder/LICENSE.txt',
      'ufl/$folder/UFL.txt',
    ])
      Uri.https('raw.githubusercontent.com', '/google/fonts/main/$path'),
  ];
}

List<int> weightsOf(String list) => [
      for (final part in list.split(','))
        switch (int.tryParse(part.trim())) {
          final weight?
              when weight >= 100 && weight <= 900 && weight % 100 == 0 =>
            weight,
          _ => throw FormatException('"$part" is not a weight from 100 to 900'),
        },
    ];

Uri cssUri(String family, int weight, String letters) =>
    Uri.https('fonts.googleapis.com', '/css2', {
      'family': '$family:wght@$weight',
      'text': letters,
    });

Uri fontUri(String css) {
  final match = RegExp(
    r"url\((https://fonts\.gstatic\.com/[^)]+)\)\s*format\('truetype'\)",
  ).firstMatch(css);
  if (match == null) {
    throw const FormatException('Google Fonts sent no TrueType file');
  }
  return Uri.parse(match.group(1)!);
}

String _familyName(String family) => family.replaceAll(' ', '');

String fileName(String family, int weight) =>
    '${_familyName(family)}-$weight.ttf';

String pubspecEntry(String family, List<int> weights, String folder) => [
      '  fonts:',
      '    - family: ${_familyName(family)}',
      '      fonts:',
      for (final weight in weights) ...[
        '        - asset: $folder/${fileName(family, weight)}',
        '          weight: $weight',
      ],
      '',
    ].join('\n');

Future<List<int>> _fetch(HttpClient client, Uri uri) =>
    _read(client, uri).timeout(_patience);

Future<List<int>> _read(HttpClient client, Uri uri) async {
  final request = await client.getUrl(uri);
  final response = await request.close();
  if (response.statusCode != HttpStatus.ok) {
    await response.drain<void>();
    throw HttpException('${uri.host} answered ${response.statusCode}');
  }
  return response.fold<List<int>>([], (all, part) => all..addAll(part));
}
