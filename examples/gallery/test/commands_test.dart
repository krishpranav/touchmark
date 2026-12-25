import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _root = '../..';
const _skill = '$_root/skills/touchmark';

/// What people type, and what the skill promises to do for it.
void main() {
  final commands = {
    for (final file in Directory('$_root/commands').listSync().cast<File>())
      file.uri.pathSegments.last.replaceFirst('.md', ''): file
          .readAsStringSync(),
  };
  final skill = File('$_skill/SKILL.md').readAsStringSync();
  final readme = File('$_root/README.md').readAsStringSync();

  test('has the five Flutter commands', () {
    expect(commands.keys, {
      'flutter',
      'flutter-design',
      'flutter-redesign',
      'flutter-audit',
      'flutter-preview',
    });
  });

  for (final MapEntry(key: name, value: text) in commands.entries) {
    group(name, () {
      test('says what it does and what to type', () {
        expect(text, matches(RegExp(r'^---\ndescription: \S')));
        expect(text, contains('\nargument-hint: "'));
        expect(text, contains(r'$ARGUMENTS'));
        expect(text, contains('give two examples'));
      });

      test('names only files that exist', () {
        final paths = RegExp(r'\$\{CLAUDE_PLUGIN_ROOT\}/([\w./-]*\w)')
            .allMatches(text)
            .map((match) => match[1]!);
        expect(paths, isNotEmpty);
        for (final path in paths) {
          expect(
            FileSystemEntity.typeSync('$_root/$path'),
            isNot(FileSystemEntityType.notFound),
            reason: path,
          );
        }
      });

      test('is in the skill and in the README', () {
        expect(skill, contains('`$name <'));
        expect(readme, contains('/touchmark:$name '));
      });
    });
  }

  test('the guides name only tools and options that exist', () {
    final guides = [
      for (final file in Directory(
        '$_skill/references',
      ).listSync(recursive: true))
        if (file is File && file.path.endsWith('.md')) file.readAsStringSync(),
      ...commands.values,
    ].join('\n');
    final tools = RegExp(r'scripts/flutter/bin/(\w+\.dart)').allMatches(guides);
    expect(tools, isNotEmpty);
    for (final tool in tools) {
      final file = File('$_skill/scripts/flutter/bin/${tool[1]}');
      expect(file.existsSync(), isTrue, reason: tool[1]);
    }
    final start = File('$_skill/scripts/flutter/bin/start.dart');
    final options = RegExp(r'start\.dart (--\w+)').allMatches(guides);
    expect(options.map((option) => option[1]).toSet(), {
      '--style',
      '--try',
      '--aside',
    });
    for (final option in options) {
      expect(start.readAsStringSync(), contains("'${option[1]}'"));
    }
  });

  test('every part has the same version', () {
    String versionIn(String path, String pattern) =>
        RegExp(pattern)
            .firstMatch(File('$_root/$path').readAsStringSync())![1]!;
    expect({
      versionIn('skills/touchmark/SKILL.md', r'version: "([\d.]+)"'),
      versionIn('.claude-plugin/plugin.json', r'"version": "([\d.]+)"'),
      versionIn('.claude-plugin/marketplace.json', r'"version": "([\d.]+)"'),
    }, hasLength(1));
  });
}
