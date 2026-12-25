/// Reads Dart files for the audit and the redesign: code and words apart, so
/// that a bracket in a string or a color in a comment fools nobody.
library;

import 'dart:io';

/// The files under [paths], without what was generated.
List<Source> read(List<String> paths) {
  final files = <String>{
    for (final path in paths)
      if (Directory(path).existsSync())
        for (final entry in Directory(path).listSync(recursive: true))
          if (entry is File) entry.path else ''
      else if (File(path).existsSync())
        path
      else
        throw FormatException('There is no $path.'),
  };
  const generated = ['.g.dart', '.freezed.dart', '.gr.dart'];
  final wanted = files
      .where((path) => path.endsWith('.dart') && !generated.any(path.endsWith))
      .toList()
    ..sort();
  if (wanted.isEmpty) throw const FormatException('No Dart files there.');
  return [
    for (final path in wanted) Source(path, File(path).readAsStringSync()),
  ];
}

/// The words between two quotes.
class Literal {
  const Literal(this.text, this.offset, this.line);

  final String text;

  /// Of its first letter, in the file.
  final int offset;
  final int line;
}

class Source {
  factory Source(String path, String text) {
    final scanner = _Scanner(text)..scanCode(0);
    return Source._(path, text, scanner.code.toString(), scanner.strings);
  }

  const Source._(this.path, this.text, this.code, this.strings);

  final String path;
  final String text;

  /// The file with comments and words turned into spaces. Every other letter
  /// stands where it stood.
  final String code;
  final List<Literal> strings;

  int lineOf(int offset) =>
      '\n'.allMatches(text.substring(0, offset)).length + 1;

  /// The brackets that open at [open] and everything in them.
  String callAt(int open) {
    var depth = 0;
    for (var i = open; i < code.length; i++) {
      if ('([{'.contains(code[i])) depth++;
      if (')]}'.contains(code[i])) depth--;
      if (depth == 0) return code.substring(open, i + 1);
    }
    return code.substring(open);
  }

  /// The first words at or after [offset], if nothing but spaces, a name or a
  /// bracket stands before them.
  Literal? wordsAfter(int offset) {
    for (final string in strings) {
      if (string.offset < offset) continue;
      final between = code.substring(offset, string.offset);
      final isNext = RegExp(r'''^[\s(]*(?:name:\s*)?r?['"]+$''');
      return isNext.hasMatch(between) ? string : null;
    }
    return null;
  }
}

class _Scanner {
  _Scanner(this.text);

  final String text;
  final code = StringBuffer();
  final strings = <Literal>[];
  int _depth = 0;

  bool _at(int i, String what) => text.startsWith(what, i);

  void _blank(int from, int to) {
    for (var i = from; i < to; i++) {
      code.write(text[i] == '\n' ? '\n' : ' ');
    }
  }

  /// Until the end, or until the brace that closes code inside a string.
  int scanCode(int start) {
    var braces = 0;
    var i = start;
    while (i < text.length) {
      if (_at(i, '//')) {
        final end = text.indexOf('\n', i);
        i = _skip(i, end < 0 ? text.length : end);
      } else if (_at(i, '/*')) {
        final end = text.indexOf('*/', i + 2);
        i = _skip(i, end < 0 ? text.length : end + 2);
      } else if (text[i] == "'" || text[i] == '"') {
        i = _scanString(i, isRaw: _isRaw(i));
      } else {
        if (text[i] == '{') braces++;
        if (text[i] == '}' && braces-- == 0 && _depth > 0) return i;
        code.write(text[i]);
        i++;
      }
    }
    return i;
  }

  int _skip(int from, int to) {
    _blank(from, to);
    return to;
  }

  bool _isRaw(int quote) =>
      quote > 0 &&
      text[quote - 1] == 'r' &&
      (quote == 1 || !RegExp(r'\w').hasMatch(text[quote - 2]));

  int _scanString(int start, {required bool isRaw}) {
    final one = text[start];
    final quote = _at(start, one * 3) ? one * 3 : one;
    final from = start + quote.length;
    code.write(quote);
    var i = from;
    while (i < text.length && !_at(i, quote)) {
      if (!isRaw && text[i] == r'\' && i + 1 < text.length) {
        i = _skip(i, i + 2);
      } else if (!isRaw && _at(i, r'${')) {
        i = _scanInside(i);
      } else {
        i = _skip(i, i + 1);
      }
    }
    if (_depth == 0) {
      final line = '\n'.allMatches(text.substring(0, from)).length + 1;
      strings.add(Literal(text.substring(from, i), from, line));
    }
    if (i < text.length) code.write(quote);
    return i + quote.length;
  }

  int _scanInside(int start) {
    _blank(start, start + 2);
    _depth++;
    final end = scanCode(start + 2);
    _depth--;
    return end < text.length ? _skip(end, end + 1) : end;
  }
}
