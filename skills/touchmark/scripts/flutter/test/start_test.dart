import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../bin/start.dart';
import '../bin/styles.dart';

void main() {
  final skill = Directory('../..');
  late Directory project;

  setUp(() {
    project = Directory.systemTemp.createTempSync('touchmark_start');
    File('${project.path}/pubspec.yaml').writeAsStringSync('name: app\n');
  });
  tearDown(() => project.deleteSync(recursive: true));

  bool has(String path) => File('${project.path}/$path').existsSync();

  test('brings the preview tool and what the judge needs', () {
    prepare(skill: skill, project: project, pictures: []);

    expect(has('test/touchmark/preview.dart'), isTrue);
    expect(has('test/touchmark/preview_craft.dart'), isTrue);
    expect(has('build/touchmark/review.md'), isTrue);
    expect(has('build/touchmark/openings.jpg'), isTrue);
  });

  test('brings the pictures and says what to list in pubspec.yaml', () {
    final report = prepare(
      skill: skill,
      project: project,
      pictures: ['aloe', 'forest_road'],
    );

    expect(has('assets/objects/aloe.webp'), isTrue);
    expect(has('assets/places/forest_road.jpg'), isTrue);
    expect(report, contains('    - assets/objects/'));
    expect(report, contains('    - assets/places/'));
  });

  test('warns of a side where the photo ended', () {
    List<String> warnings(List<String> pictures) => prepare(
          skill: skill,
          project: project,
          pictures: pictures,
        ).where((line) => line.contains('cut off')).toList();

    expect(warnings(['loaves', 'teapot']), [
      allOf(contains('loaves'), contains('left, bottom')),
    ]);
    expect(warnings(['teapot', 'forest_road']), isEmpty);
  });

  test('copies nothing when a picture is not in the library', () {
    expect(
      () => prepare(skill: skill, project: project, pictures: ['aloe', 'yak']),
      throwsA(
        isA<FormatException>().having(
          (error) => error.message,
          'message',
          allOf(contains('yak'), contains('haworthia')),
        ),
      ),
    );
    expect(has('assets/objects/aloe.webp'), isFalse);
  });

  test('refuses a folder that is not a Flutter project', () {
    File('${project.path}/pubspec.yaml').deleteSync();

    expect(
      () => prepare(skill: skill, project: project, pictures: []),
      throwsFormatException,
    );
  });

  group('a style', () {
    test('comes with everything it rests on, in one go', () {
      final report = prepare(
        skill: skill,
        project: project,
        pictures: ['aloe'],
        style: 'swiss',
      ).join('\n');

      expect(has('lib/look/look.dart'), isTrue);
      expect(has('lib/look/parts.dart'), isTrue);
      expect(has('lib/styles/swiss/swiss.dart'), isTrue);
      expect(has('lib/styles/swiss/duotone.dart'), isTrue);
      expect(report, contains('- family: Archivo'));
      expect(report, contains('- assets/objects/'));
      expect(report, contains('theme: Swiss.light().theme'));
    });

    test('leaves what the project has already made its own', () {
      File('${project.path}/lib/look/look.dart')
        ..createSync(recursive: true)
        ..writeAsStringSync('// ours');

      final report = prepare(
        skill: skill,
        project: project,
        pictures: [],
        style: 'swiss',
      );

      final look = File('${project.path}/lib/look/look.dart');
      expect(look.readAsStringSync(), '// ours');
      expect(report, contains('lib/look/look.dart was there and stays'));
    });

    test('that does not exist is answered with those that do', () {
      expect(
        () => prepare(
          skill: skill,
          project: project,
          pictures: [],
          style: 'gothic',
        ),
        throwsA(
          isA<FormatException>()
              .having((e) => e.message, 'message', contains('brutalist')),
        ),
      );
    });

    test('names the fonts its own code asks for', () {
      for (final MapEntry(key: style, value: fonts) in styleFonts.entries) {
        final folder = Directory('../../references/flutter/styles/$style');
        final code = folder
            .listSync()
            .whereType<File>()
            .map((file) => file.readAsStringSync())
            .join();
        for (final family in fonts.keys) {
          expect(code, contains("'${family.replaceAll(' ', '')}'"),
              reason: '$style and $family');
        }
      }
      final folders = Directory('../../references/flutter/styles').listSync();
      expect(styleFonts, hasLength(folders.length));
    });
  });

  test('styles can be tried on without touching the app', () {
    prepare(
      skill: skill,
      project: project,
      pictures: [],
      trials: ['swiss', 'soft'],
    );

    expect(has('test/touchmark/looks/look/look.dart'), isTrue);
    expect(has('test/touchmark/looks/openings/wall.dart'), isTrue);
    expect(has('test/touchmark/looks/styles/soft/soft.dart'), isTrue);
    expect(has('lib'), isFalse);
    expect(Directory('${project.path}/lib').existsSync(), isFalse);
  });

  test('an audit puts its tools where git does not look', () {
    prepare(skill: skill, project: project, pictures: [], isAside: true);

    expect(has('build/touchmark/preview.dart'), isTrue);
    expect(has('build/touchmark/preview_sheet.dart'), isTrue);
    expect(Directory('${project.path}/test').existsSync(), isFalse);
  });

  test('reads what was asked for', () {
    final request = Request.of(['--style', 'swiss', 'aloe', '--aside']);

    expect(request.style, 'swiss');
    expect(request.pictures, ['aloe']);
    expect(request.isAside, isTrue);
    expect(Request.of(['--try', 'soft,bold']).trials, ['soft', 'bold']);
    expect(() => Request.of(['--stlye', 'swiss']), throwsFormatException);
    expect(() => Request.of(['--style']), throwsFormatException);
  });
}
