/// Gets a project ready for a Touchmark screen: the preview tool, what the
/// judge needs, the pictures the screen will show, and the style it wears.
///
///     dart start.dart --style swiss aloe forest_road
///
/// The names are those under the pictures in library/objects.jpg and
/// library/places.jpg. Two more ways to use it:
///
///     dart start.dart --try swiss,soft,retro   styles to compare, lib/ untouched
///     dart start.dart --aside                  the tools only, all in build/
library;

import 'dart:async';
import 'dart:io';

import 'fonts.dart';
import 'styles.dart';

const _failed = 1;
const _aside = 'build/touchmark';
const _trial = 'test/touchmark/looks';
const _trialFonts = '$_aside/fonts';
const _tools = ['preview.dart', 'preview_craft.dart', 'preview_sheet.dart'];
const _forTheJudge = {
  'references/review.md': '$_aside/review.md',
  'references/openings.jpg': '$_aside/openings.jpg',
};

const _sides = ['left', 'top', 'right', 'bottom'];

/// The kinds of pictures, and how their files end.
const _kinds = {'objects': 'webp', 'places': 'jpg'};

/// What was asked for on the command line.
class Request {
  const Request({
    this.pictures = const [],
    this.style,
    this.trials = const [],
    this.isAside = false,
  });

  factory Request.of(List<String> arguments) {
    String after(String option) {
      final next = arguments.indexOf(option) + 1;
      if (next == 0) return '';
      if (next == arguments.length) {
        throw FormatException('$option needs the name of a style.');
      }
      return arguments[next];
    }

    const known = ['--style', '--try', '--aside'];
    for (final argument in arguments) {
      if (argument.startsWith('-') && !known.contains(argument)) {
        throw FormatException('No such option: $argument');
      }
    }
    final style = after('--style');
    final trials = after('--try');
    return Request(
      pictures: [
        for (final argument in arguments)
          if (!known.contains(argument) &&
              argument != style &&
              argument != trials)
            argument,
      ],
      style: style.isEmpty ? null : style,
      trials: trials.isEmpty ? const [] : trials.split(','),
      isAside: arguments.contains('--aside'),
    );
  }

  final List<String> pictures;
  final String? style;
  final List<String> trials;
  final bool isAside;
}

Future<void> main(List<String> arguments) async {
  final script = File.fromUri(Platform.script);
  final skill = script.parent.parent.parent.parent;
  try {
    final request = Request.of(arguments);
    prepare(
      skill: skill,
      project: Directory.current,
      pictures: request.pictures,
      style: request.style,
      trials: request.trials,
      isAside: request.isAside,
    ).forEach(stdout.writeln);
    await _fetchFonts(request);
  } on FormatException catch (error) {
    stderr.writeln(error.message);
    exitCode = _failed;
  } on FileSystemException catch (error) {
    stderr.writeln('Could not copy ${error.path}: ${error.osError?.message}');
    exitCode = _failed;
  }
}

/// Without a network everything else is still in place, so a failure is told
/// and does not undo it.
Future<void> _fetchFonts(Request request) async {
  final wanted = {
    if (request.style case final style?) style: 'fonts',
    for (final style in request.trials) style: _trialFonts,
  };
  final client = HttpClient();
  try {
    for (final MapEntry(key: style, value: folder) in wanted.entries) {
      for (final MapEntry(key: family, value: weights)
          in styleFonts[style]!.entries) {
        final saved = await download(client, family, weights, folder);
        saved.forEach(stdout.writeln);
      }
    }
  } on IOException catch (error) {
    stderr.writeln('The fonts are missing: $error');
    exitCode = _failed;
  } on TimeoutException {
    stderr.writeln('The fonts are missing: no answer in time');
    exitCode = _failed;
  } finally {
    client.close(force: true);
  }
}

/// Copies everything and returns what to tell the person who asked.
List<String> prepare({
  required Directory skill,
  required Directory project,
  required List<String> pictures,
  String? style,
  List<String> trials = const [],
  bool isAside = false,
}) {
  if (!File('${project.path}/pubspec.yaml').existsSync()) {
    throw FormatException(
      'No pubspec.yaml in ${project.path}. Run this in the project.',
    );
  }
  checkStyles([if (style != null) style, ...trials]);
  final found = _find(skill, pictures);
  final tools = isAside ? _aside : 'test/touchmark';
  final fresh = {
    for (final tool in _tools) 'scripts/flutter/lib/$tool': '$tools/$tool',
    ..._forTheJudge,
    for (final file in found) 'library/$file': 'assets/$file',
    if (trials.isNotEmpty)
      ..._dress(skill, trials, to: _trial, withOpenings: true),
  };
  // The project may have changed these since. They are its own now.
  final kept = style == null
      ? const <String, String>{}
      : _dress(skill, [style], to: 'lib');
  return [
    for (final MapEntry(key: from, value: to) in fresh.entries)
      _copy('${skill.path}/$from', project, to),
    for (final MapEntry(key: from, value: to) in kept.entries)
      if (File('${project.path}/$to').existsSync())
        '$to was there and stays'
      else
        _copy('${skill.path}/$from', project, to),
    ..._pubspec(found, style),
    if (style != null) ..._wiring(style),
    ..._warnings(skill, pictures),
  ];
}

String _copy(String from, Directory project, String to) {
  final target = File('${project.path}/$to')
    ..parent.createSync(recursive: true);
  File(from).copySync(target.path);
  return to;
}

/// The files of [styles] and what they rest on, from the skill to [to].
Map<String, String> _dress(
  Directory skill,
  List<String> styles, {
  required String to,
  bool withOpenings = false,
}) {
  const from = 'references/flutter';
  final folders = [
    'look',
    if (withOpenings) 'openings',
    for (final style in styles) 'styles/$style',
  ];
  return {
    for (final folder in folders)
      for (final file in Directory('${skill.path}/$from/$folder').listSync())
        '$from/$folder/${file.uri.pathSegments.last}':
            '$to/$folder/${file.uri.pathSegments.last}',
  };
}

List<String> _pubspec(List<String> pictures, String? style) {
  final folders = {for (final file in pictures) file.split('/').first};
  if (folders.isEmpty && style == null) return const [];
  return [
    '',
    'Add this under "flutter:" in pubspec.yaml:',
    '',
    if (folders.isNotEmpty) '  assets:',
    for (final folder in folders) '    - assets/$folder/',
    if (style != null) pubspecEntry(styleFonts[style]!, 'fonts'),
  ];
}

List<String> _wiring(String style) => [
      'And this to the MaterialApp:',
      '',
      '  theme: ${className(style)}.light().theme,',
      '  darkTheme: ${className(style)}.dark().theme,',
    ];

/// Names the pictures whose photo ended before the thing did, and where. The
/// list in library.md has it in its last column.
List<String> _warnings(Directory skill, List<String> pictures) {
  final row = RegExp(r'^\| `(\w+)` \|.*\| ([^|]+) \|$', multiLine: true);
  final list = File('${skill.path}/library/library.md').readAsStringSync();
  final sides = {
    for (final match in row.allMatches(list)) match[1]!: match[2]!,
  };
  final cut = [
    for (final name in pictures)
      if (sides[name] case final side? when _sides.any(side.startsWith))
        '$name is cut off straight at: $side',
  ];
  if (cut.isEmpty) return const [];
  return [
    '',
    ...cut,
    'Put that side against the edge of the screen, the button or the next '
        'field. If there is none, take a whole thing instead.',
  ];
}

/// The files with these names, such as `objects/aloe.webp`.
List<String> _find(Directory skill, List<String> names) {
  final library = {
    for (final MapEntry(key: kind, value: ending) in _kinds.entries)
      for (final file in Directory('${skill.path}/library/$kind').listSync())
        if (file.path.endsWith('.$ending'))
          file.uri.pathSegments.last.split('.').first:
              '$kind/${file.uri.pathSegments.last}',
  };
  final unknown = names.where((name) => !library.containsKey(name));
  if (unknown.isNotEmpty) {
    final known = library.keys.toList()..sort();
    throw FormatException(
      'Not in the library: ${unknown.join(', ')}. It has ${known.join(', ')}.',
    );
  }
  return [for (final name in names) library[name]!];
}
