/// Gets a project ready for a Touchmark screen: the preview tool, what the
/// judge needs, and the pictures the screen will show.
///
///     dart start.dart aloe forest_road
///
/// The names are those under the pictures in library/objects.jpg and
/// library/places.jpg.
library;

import 'dart:io';

const _failed = 1;

/// What every project gets, from the skill's folder to the project's.
const _tools = {
  'scripts/flutter/lib/preview.dart': 'test/touchmark/preview.dart',
  'scripts/flutter/lib/preview_craft.dart': 'test/touchmark/preview_craft.dart',
  'references/review.md': 'build/touchmark/review.md',
  'references/openings.jpg': 'build/touchmark/openings.jpg',
};

const _sides = ['left', 'top', 'right', 'bottom'];

/// The kinds of pictures, and how their files end.
const _kinds = {'objects': 'webp', 'places': 'jpg'};

void main(List<String> pictures) {
  final script = File.fromUri(Platform.script);
  final skill = script.parent.parent.parent.parent;
  try {
    prepare(skill: skill, project: Directory.current, pictures: pictures)
        .forEach(stdout.writeln);
  } on FormatException catch (error) {
    stderr.writeln(error.message);
    exitCode = _failed;
  } on FileSystemException catch (error) {
    stderr.writeln('Could not copy ${error.path}: ${error.osError?.message}');
    exitCode = _failed;
  }
}

/// Copies everything and returns what to tell the person who asked.
List<String> prepare({
  required Directory skill,
  required Directory project,
  required List<String> pictures,
}) {
  if (!File('${project.path}/pubspec.yaml').existsSync()) {
    throw FormatException(
      'No pubspec.yaml in ${project.path}. Run this in the project.',
    );
  }
  final found = _find(skill, pictures);
  final copies = {
    ..._tools,
    for (final file in found) 'library/$file': 'assets/$file'
  };
  for (final MapEntry(key: from, value: to) in copies.entries) {
    final target = File('${project.path}/$to')
      ..parent.createSync(recursive: true);
    File('${skill.path}/$from').copySync(target.path);
  }
  final folders = {for (final file in found) file.split('/').first};
  return [
    ...copies.values,
    if (folders.isNotEmpty) ...[
      '',
      'Add this under "flutter:" in pubspec.yaml:',
      '',
      '  assets:',
      for (final folder in folders) '    - assets/$folder/',
    ],
    ..._warnings(skill, pictures),
  ];
}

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
