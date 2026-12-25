/// Finds in the code of a screen what shuts people out, what looks generated,
/// and what makes it hard to change. Changes nothing.
///
///     dart audit.dart lib/cart
///
/// It reads code, so it can't see whether a screen is dull, crowded or ugly.
/// The preview and a look at its pictures are for that.
library;

import 'dart:io';

import 'source.dart';

const _usage = 'Usage: dart audit.dart <files or folders>';
const _wrongUsage = 64;
const _failed = 1;

void main(List<String> paths) {
  if (paths.isEmpty) {
    stderr.writeln(_usage);
    exitCode = _wrongUsage;
    return;
  }
  try {
    final sources = read(paths);
    final findings = audit(sources);
    for (final level in Level.values) {
      final here = findings.where((finding) => finding.level == level);
      if (here.isEmpty) continue;
      stdout.writeln('\n${level.title}');
      here.forEach(stdout.writeln);
    }
    stdout.writeln(
      '\n${findings.length} findings in ${sources.length} files. '
      'This was the code. Render the screen and look at it too.',
    );
  } on FormatException catch (error) {
    stderr.writeln(error.message);
    exitCode = _failed;
  } on FileSystemException catch (error) {
    stderr.writeln('Could not read ${error.path}: ${error.message}');
    exitCode = _failed;
  }
}

enum Level {
  broken('Some people cannot use it'),
  generated('It looks generated'),
  code('It is hard to change');

  const Level(this.title);

  final String title;
}

class Finding {
  const Finding(this.rule, this.level, this.path, this.line, this.advice);

  final String rule;
  final Level level;
  final String path;
  final int line;
  final String advice;

  @override
  String toString() => '$path:$line  $rule: $advice';
}

/// Everything found in [sources], the most serious first.
List<Finding> audit(List<Source> sources) {
  final findings = [
    for (final source in sources)
      for (final rule in _rules) ...rule.check(source),
  ];
  return [
    for (final level in Level.values)
      ...findings.where((finding) => finding.level == level),
  ];
}

typedef _Search = Iterable<int> Function(Source source);

class _Rule {
  const _Rule(this.name, this.level, this.advice, this.search);

  final String name;
  final Level level;
  final String advice;
  final _Search search;

  /// What shuts people out is listed each time. The rest once per file.
  Iterable<Finding> check(Source source) {
    final lines = search(source).map(source.lineOf).toList()..sort();
    if (lines.isEmpty) return const [];
    if (level == Level.broken) {
      return [
        for (final line in lines)
          Finding(name, level, source.path, line, advice),
      ];
    }
    final times = lines.length > 1 ? ' (${lines.length} times)' : '';
    return [Finding(name, level, source.path, lines.first, '$advice$times')];
  }
}

// Ways to search --------------------------------------------------------------

_Search _code(String pattern) => (source) =>
    RegExp(pattern).allMatches(source.code).map((match) => match.start);

_Search _words(String pattern) {
  final words = RegExp(pattern, caseSensitive: false, unicode: true);
  return (source) => [
        for (final string in source.strings)
          if (words.hasMatch(string.text)) string.offset,
      ];
}

/// Calls of [name] whose brackets hold none of [wanted].
_Search _callWithout(String name, String wanted) => (source) => [
      for (final match in RegExp('$name\\(').allMatches(source.code))
        if (!source.callAt(match.end - 1).contains(RegExp(wanted))) match.start,
    ];

/// The same, unless the name stands right around it.
_Search _unnamed(String name, String wanted) => (source) => [
      for (final start in _callWithout(name, wanted)(source))
        if (!_isNamedAbove(source, start)) start,
    ];

bool _isNamedAbove(Source source, int start) {
  const names = r'\b(?:Semantics|ExcludeSemantics|MergeSemantics|Tooltip)\(';
  return RegExp(names).allMatches(source.code.substring(0, start)).any(
        (match) => match.end - 1 + source.callAt(match.end - 1).length > start,
      );
}

_Search _callWith(String name, String unwanted) => (source) => [
      for (final match in RegExp('$name\\(').allMatches(source.code))
        if (source.callAt(match.end - 1).contains(RegExp(unwanted)))
          match.start,
    ];

_Search _both(_Search one, _Search other) =>
    (source) => {...one(source), ...other(source)};

/// Only from the [count]th one on is it a habit.
_Search _atLeast(int count, _Search search) => (source) {
      final found = search(source).toList();
      return found.length < count ? const [] : found;
    };

/// A theme is where colors and sizes belong.
_Search _outsideTheme(_Search search) => (source) {
      final isTheme = source.code.contains(
            RegExp(r'\bThemeData\(|\bColorScheme(\.\w+)?\(|ThemeExtension<'),
          ) ||
          source.path.contains(
            RegExp('(theme|/look/|/styles/|tokens|colou?rs|palette)'),
          );
      return isTheme ? const [] : search(source);
    };

/// Controllers that are made here and never let go.
Iterable<int> _unreleased(Source source) => [
      for (final match in RegExp(
        r'\b(\w+)\s*=\s*(?:\w*Controller|FocusNode|Timer(?:\.periodic)?)\(',
      ).allMatches(source.code))
        if (!source.code.contains(
          RegExp('\\b${match[1]}[?!]?\\s*\\.{1,2}(dispose|cancel)\\('),
        ))
          match.start,
    ];

// The rules -------------------------------------------------------------------

const _picture = r'(?<![\w.])Image(?:\.asset|\.network|\.file|\.memory)?';

final _rules = [
  _Rule(
    'no-name',
    Level.broken,
    'a screen reader finds a control or picture without a name; give the '
        'button a tooltip, the picture a semanticLabel or '
        'excludeFromSemantics',
    _both(
      _unnamed(
        r'\bIconButton(?:\.(?!styleFrom)\w+)?',
        'tooltip:|semanticLabel:',
      ),
      _unnamed(_picture, 'semanticLabel:|excludeFromSemantics:'),
    ),
  ),
  _Rule(
    'fixed-text',
    Level.broken,
    'everything below ignores the text size people set on their phone; let '
        'it follow, and hold back single figures only',
    _code(
      r'copyWith\([^()]*(?:textScaler:\s*(?:const\s+)?TextScaler\.(?:noScaling|linear\(1)|textScaleFactor:\s*1)|\.withNoTextScaling\(',
    ),
  ),
  _Rule(
    'no-dark',
    Level.broken,
    'no dark theme: at night this is a bright page; add darkTheme',
    _callWithout(r'\bMaterialApp(?:\.router)?', 'darkTheme:'),
  ),
  _Rule(
    'small-target',
    Level.broken,
    'the area to tap was made smaller; leave it at 48',
    _code(
      r'MaterialTapTargetSize\.shrinkWrap|minimumSize:\s*(?:const\s+)?Size\.zero',
    ),
  ),
  _Rule(
    'old-back',
    Level.broken,
    'WillPopScope breaks the back gesture of Android; use PopScope',
    _code(r'\bWillPopScope\('),
  ),
  _Rule(
    'swallowed-error',
    Level.broken,
    'an error disappears here and nobody hears of it; say what failed and '
        'offer a way on',
    _code(r'\bcatch\s*\([^)]*\)\s*\{\s*\}|\.catchError\(\([^)]*\)\s*\{\s*\}\)'),
  ),
  _Rule(
    'not-released',
    Level.broken,
    'made here and never let go; dispose or cancel it',
    _unreleased,
  ),
  _Rule(
    'default-purple',
    Level.generated,
    'the purple every new Flutter project has; take a color from the subject',
    _code(
      r'Colors\.(?:deepPurple|purple|indigo)|0xFF6750A4|0xFF673AB7|0xFF6366F1',
    ),
  ),
  _Rule(
    'decoration',
    Level.generated,
    'a gradient or frosted glass; fine as shade behind words, not in place '
        'of something real',
    _code(r'\b(?:Linear|Radial|Sweep)Gradient\(|\bBackdropFilter\('),
  ),
  _Rule(
    'greeting',
    Level.generated,
    'opens with a greeting; open with what people came for',
    _words(r'^(?:welcome back|good (?:morning|afternoon|evening)|hello|hi)\b'),
  ),
  _Rule(
    'filler',
    Level.generated,
    'words that would fit any app; name the thing and what happens',
    _words(
      r'^(?:something went wrong|oops|get started|unlock your|submit|learn more)\b',
    ),
  ),
  _Rule(
    'emoji-icon',
    Level.generated,
    'an emoji stands in for a picture or an icon; use a real one',
    _words(r'[\u{1F000}-\u{1FAFF}\u{2600}-\u{26FF}\u{2705}\u{2728}\u{2B50}]'),
  ),
  _Rule(
    'capitals',
    Level.generated,
    'capitals or wide spacing on a label; use sentence case, untracked',
    _code(r'(?<!\])\.toUpperCase\(\)|letterSpacing:\s*[1-9]'),
  ),
  _Rule(
    'equal-tiles',
    Level.generated,
    'a grid of equal tiles; show the one that matters large',
    _code(r'crossAxisCount:\s*2\b'),
  ),
  _Rule(
    'card-soup',
    Level.generated,
    'a card around everything; part rows by a line or by space',
    _atLeast(3, _code(r'(?<!\w)Card(?:\.\w+)?\(|boxShadow:')),
  ),
  _Rule(
    'raw-color',
    Level.code,
    'a color written into the screen; take it from the theme',
    _outsideTheme(
      _code(r'(?<!\w)Color(?:\.\w+)?\(|(?<!\w)Colors\.(?!transparent)\w+'),
    ),
  ),
  _Rule(
    'raw-size',
    Level.code,
    'a font size written into the screen; take the style from the theme',
    _outsideTheme(_code(r'\bfontSize:')),
  ),
  _Rule(
    'builder-method',
    Level.code,
    'a method that returns a widget; make it a widget of its own',
    _code(r'\bWidget\s+_\w+\('),
  ),
  _Rule(
    'eager-list',
    Level.code,
    'builds every row at once; use ListView.builder with keys from the data',
    _callWith(r'\bListView', r'\.map\(|\bfor\s*\('),
  ),
];
