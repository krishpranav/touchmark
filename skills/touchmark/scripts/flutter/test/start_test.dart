import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../bin/start.dart';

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
}
