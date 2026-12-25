import 'package:flutter_test/flutter_test.dart';

import '../bin/audit.dart';
import '../bin/source.dart';

void main() {
  List<Finding> check(String code, {String path = 'lib/home_screen.dart'}) =>
      audit([Source(path, code)]);
  Set<String> rules(String code, {String path = 'lib/home_screen.dart'}) =>
      {for (final finding in check(code, path: path)) finding.rule};

  test('names the line, and what to do about it', () {
    final [finding] = check('''
Widget build(context) => Column(children: [
  IconButton(icon: Icon(Icons.delete), onPressed: remove),
]);''');

    expect(finding.rule, 'no-name');
    expect(finding.line, 2);
    expect(finding.toString(), startsWith('lib/home_screen.dart:2'));
    expect(finding.toString(), contains('tooltip'));
  });

  test('is content with a named button and a described picture', () {
    expect(
      rules('''
IconButton(tooltip: 'Remove', icon: x, onPressed: remove);
Image.asset('a.webp', semanticLabel: 'A cake');
Image(image: cake, excludeFromSemantics: true);'''),
      isEmpty,
    );
  });

  for (final (rule, code) in [
    ('fixed-text', 'data.copyWith(textScaler: TextScaler.noScaling);'),
    ('fixed-text', 'MediaQuery.withNoTextScaling(child: x);'),
    ('no-dark', 'MaterialApp(theme: light, home: x);'),
    ('no-name', "Image.asset('cake.webp', width: 40);"),
    ('swallowed-error', 'try { save(); } catch (e) { /* later */ }'),
    ('old-back', 'WillPopScope(onWillPop: ask, child: x);'),
    ('small-target', 'tapTargetSize: MaterialTapTargetSize.shrinkWrap,'),
    ('not-released', 'final _name = TextEditingController();'),
    ('default-purple', 'ColorScheme.fromSeed(seedColor: Colors.deepPurple);'),
    ('decoration', 'decoration: BoxDecoration(gradient: LinearGradient()),'),
    ('greeting', "Text('Good morning, Sam');"),
    ('filler', "Text('Something went wrong');"),
    ('emoji-icon', "Text('🥐 Croissant');"),
    ('capitals', 'Text(title.toUpperCase());'),
    ('equal-tiles', 'GridView.count(crossAxisCount: 2, children: tiles);'),
    ('card-soup', 'Card(child: a); Card(child: b); Card(child: c);'),
    ('raw-color', 'color: Color(0xFF112233),'),
    ('raw-size', 'TextStyle(fontSize: 17);'),
    ('builder-method', 'Widget _buildHeader() => x;'),
    ('eager-list', 'ListView(children: items.map(Row.new).toList());'),
  ]) {
    test('finds $rule', () => expect(rules(code), {rule}));
  }

  test('lets one huge figure keep its size', () {
    expect(rules("Text('7', textScaler: TextScaler.noScaling);"), isEmpty);
  });

  test('takes a button style for a style', () {
    expect(rules('IconButton.styleFrom(padding: x);'), isEmpty);
  });

  test('accepts an app that has a dark theme', () {
    expect(rules('MaterialApp(theme: a, darkTheme: b, home: x);'), isEmpty);
  });

  test('accepts a picture whose name stands around it', () {
    expect(
      rules('Semantics(label: name, image: true, child: Image(image: cake));'),
      isEmpty,
    );
  });

  test('lets a theme hold colors and sizes', () {
    expect(
      rules('ThemeData(x: Color(0xFF112233), y: TextStyle(fontSize: 17));'),
      isEmpty,
    );
  });

  test('is quiet about a controller that is released', () {
    expect(
      rules('''
final _name = TextEditingController();
void dispose() { _name.dispose(); }'''),
      isEmpty,
    );
  });

  test('counts repeats once, at the first line', () {
    final [finding] = check('a(Color(0xFF112233));\nb(Color(0xFF445566));');

    expect(finding.line, 1);
    expect(finding.toString(), contains('2 times'));
  });

  test('puts what shuts people out before what is dull', () {
    final findings = check('''
Text('Welcome back, Sam');
Widget _buildHeader() => x;
WillPopScope(child: x);''');

    expect(findings.map((finding) => finding.level), [
      Level.broken,
      Level.generated,
      Level.code,
    ]);
  });
}
