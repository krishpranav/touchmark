/// Writes down what a screen can do before it is redesigned, and says what is
/// gone afterwards.
///
///     dart keep.dart save lib/cart
///     dart keep.dart check lib/cart
///
/// It reads names, not meaning: something it misses may only have moved to a
/// file that wasn't given, and something it finds may no longer be reachable.
library;

import 'dart:convert';
import 'dart:io';

import 'source.dart';

const _usage = 'Usage: dart keep.dart save|check <files or folders>';
const _wrongUsage = 64;
const _failed = 1;
const _file = 'build/touchmark/keep.json';

void main(List<String> arguments) {
  if (arguments.length < 2 || !['save', 'check'].contains(arguments.first)) {
    stderr.writeln(_usage);
    exitCode = _wrongUsage;
    return;
  }
  try {
    final paths = arguments.sublist(1);
    if (arguments.first == 'save') {
      stdout.writeln('${save(paths)}\nSaved in $_file.');
      return;
    }
    final (:isWhole, :lines) = check(paths);
    lines.forEach(stdout.writeln);
    if (!isWhole) exitCode = _failed;
  } on FormatException catch (error) {
    stderr.writeln(error.message);
    exitCode = _failed;
  } on FileSystemException catch (error) {
    stderr.writeln('Could not read ${error.path}: ${error.message}');
    exitCode = _failed;
  }
}

/// Writes the list down. A list from halfway through a redesign would hide
/// what is already gone, so the first one is not replaced by it.
Inventory save(List<String> paths, {String file = _file}) {
  final now = Inventory.of(read(paths));
  final earlier = _savedIn(file);
  final isSame = earlier != null && earlier.paths.join() == paths.join();
  if (isSame && earlier.inventory.missingIn(now).isNotEmpty) {
    throw FormatException(
      'There is a list from before, and some of it is gone from the code by '
      'now. Run "check". If that redesign is over, delete $file first.',
    );
  }
  File(file)
    ..createSync(recursive: true)
    ..writeAsStringSync(jsonEncode({'paths': paths, ...now.toJson()}));
  return now;
}

/// What is gone since the list was written, in words.
({bool isWhole, List<String> lines}) check(
  List<String> paths, {
  String file = _file,
}) {
  final before = _savedIn(file)?.inventory;
  if (before == null) {
    throw const FormatException('Nothing was saved before the redesign.');
  }
  final now = Inventory.of(read(paths));
  final missing = before.missingIn(now);
  final words = before.wordsMissingIn(now);
  return (
    isWhole: missing.isEmpty,
    lines: [
      for (final item in missing)
        'missing ${item.kind.name}: ${item.name} (${item.where})',
      if (words.isNotEmpty) 'Words that are gone, meant or not:',
      for (final text in words) '  "$text"',
      if (missing.isEmpty)
        'Everything is still there: ${before.length} things kept.'
      else
        'Put these back, or tell the user why they are gone.',
    ],
  );
}

({List<Object?> paths, Inventory inventory})? _savedIn(String file) {
  if (!File(file).existsSync()) return null;
  final json =
      jsonDecode(File(file).readAsStringSync()) as Map<String, Object?>;
  return (
    paths: json['paths']! as List<Object?>,
    inventory: Inventory.fromJson(json),
  );
}

enum Kind { action, route, event, key, field, words }

typedef Item = ({Kind kind, String name, String where});

class Inventory {
  const Inventory(this._items);

  factory Inventory.of(List<Source> sources) => Inventory([
        for (final source in sources) ..._itemsIn(source, sources),
      ]);

  factory Inventory.fromJson(Map<String, Object?> json) => Inventory([
        for (final entry in json['items']! as List<Object?>)
          if (entry case {'kind': final String kind, 'name': final String name})
            (
              kind: Kind.values.byName(kind),
              name: name,
              where: entry['where']! as String,
            ),
      ]);

  final List<Item> _items;

  int get length => {for (final item in _items) (item.kind, item.name)}.length;

  List<String> operator [](Kind kind) => {
        for (final item in _items)
          if (item.kind == kind) item.name,
      }.toList();

  List<Item> missingIn(Inventory other) => [
        for (final kind in Kind.values)
          if (kind != Kind.words)
            for (final name in this[kind])
              if (!other._has(kind, name))
                _items.firstWhere((i) => i.kind == kind && i.name == name),
      ];

  List<String> wordsMissingIn(Inventory other) {
    final there = other[Kind.words].toSet();
    return this[Kind.words].where((text) => !there.contains(text)).toList();
  }

  /// `store.remove` is still there as `cart.remove`: parts get other names
  /// when a screen is split.
  bool _has(Kind kind, String name) => kind == Kind.action
      ? this[kind].any((it) => it.split('.').last == name.split('.').last)
      : this[kind].contains(name);

  Map<String, Object> toJson() => {
        'items': [
          for (final item in _items)
            {'kind': item.kind.name, 'name': item.name, 'where': item.where},
        ],
      };

  @override
  String toString() => [
        for (final kind in Kind.values)
          if (kind != Kind.words && this[kind].isNotEmpty)
            '${kind.name}: ${this[kind].join(', ')}',
      ].join('\n');
}

// Reading ---------------------------------------------------------------------

final _handler = RegExp(r'\bon[A-Z]\w*:\s*');
final _call =
    RegExp(r'(?<![\w.])([a-z_]\w*(?:[?!]?\.[a-z_]\w*)*)(?:<[^>()]*>)?\(');
final _callOnResult = RegExp(r'\)\s*[?!]?\.([a-z]\w*)\(');
final _name = RegExp(r'^[a-z_]\w*(?:\.[a-z_]\w*)*$');
final _event = RegExp(
  r'(?:\b[\w.]*(?:analytics|tracker|telemetry)[\w.]*\.\w+|\b(?:\w+\.)?(?:logEvent|track|trackEvent|capture))\(',
  caseSensitive: false,
);
final _screen = RegExp(r'\b([A-Z]\w*(?:Screen|Page|Sheet|Dialog))\(');
final _key = RegExp(r'\b(?:Value)?Key(?:<\w+>)?\(');
final _textField = RegExp(r'\b\w*Text(?:Form)?Field\(');

/// What Dart and Flutter do for any screen. Losing it loses nothing.
const _plumbing = {
  'setState', 'of', 'maybeOf', 'copyWith', 'map', 'where', 'toList', 'toSet', //
  'join', 'forEach', 'fold', 'any', 'every', 'contains', 'padLeft', 'split',
  'toString', 'toStringAsFixed', 'toUpperCase', 'toLowerCase', 'trim', 'round',
  'format', 'dispose', 'initState', 'addListener', 'removeListener', 'unfocus',
  'push', 'pushNamed', 'pushReplacement', 'pushReplacementNamed', 'pop', 'go',
  'maybePop', 'canPop', 'read', 'watch', 'select', 'showSnackBar', 'lerp',
  'if', 'for', 'while', 'switch', 'catch', 'return', 'assert', 'super', 'main',
  'build', 'unawaited', 'print', 'debugPrint', 'resolve', 'withValues', 'all',
};

Iterable<Item> _itemsIn(Source source, List<Source> all) sync* {
  Item item(Kind kind, String name, int offset) => (
        kind: kind,
        name: name,
        where: '${source.path}:${source.lineOf(offset)}',
      );
  final events = [
    for (final match in _event.allMatches(source.code))
      if (source.wordsAfter(match.end) case final words?) (match.start, words),
  ];
  final keys = [
    for (final match in _key.allMatches(source.code))
      if (source.wordsAfter(match.end) case final words?) words,
  ];
  final eventsAt = {for (final (start, _) in events) start};
  for (final (name, offset) in _actions(source)) {
    if (!eventsAt.contains(offset)) yield item(Kind.action, name, offset);
  }
  for (final match in _screen.allMatches(source.code)) {
    final name = match[1]!;
    final isOwn =
        all.any((file) => file.code.contains(RegExp('class $name\\b')));
    if (!isOwn) yield item(Kind.route, name, match.start);
  }
  for (final (start, words) in events) {
    yield item(Kind.event, words.text, start);
  }
  for (final words in keys) {
    yield item(Kind.key, words.text, words.offset);
  }
  for (final (name, offset) in _fields(source)) {
    yield item(Kind.field, name, offset);
  }
  final used = {...keys, for (final (_, words) in events) words};
  for (final words in source.strings.where((it) => !used.contains(it))) {
    if (RegExp(r'^/[\w:/-]*$').hasMatch(words.text)) {
      yield item(Kind.route, words.text, words.offset);
    } else if (_isForPeople(words.text)) {
      yield item(Kind.words, words.text, words.offset);
    }
  }
}

bool _isForPeople(String text) =>
    RegExp(r'^\p{Lu}', unicode: true).hasMatch(text) ||
    (text.contains(' ') && text.contains(RegExp(r'\p{L}', unicode: true)));

/// Everything asked of something else, and what a control hands on directly.
Iterable<(String, int)> _actions(Source source) sync* {
  final code = source.code;
  for (final match in _call.allMatches(code)) {
    final name = _short(match[1]!);
    final isAsked = match[1]!.contains('.') || _isInHandler(code, match.start);
    if (isAsked && name != null) yield (name, match.start);
  }
  for (final match in _callOnResult.allMatches(code)) {
    final name = _short(match[1]!);
    if (name != null) yield (name, match.start);
  }
  for (final match in _handler.allMatches(code)) {
    final end = code.indexOf(RegExp('[,)]'), match.end);
    if (end < 0) continue;
    final value = code.substring(match.end, end).trim();
    if (!_name.hasMatch(value) || value == 'null') continue;
    final name = _short(value);
    if (name != null) yield (name, match.start);
  }
}

bool _isInHandler(String code, int offset) {
  final line = code.lastIndexOf('\n', offset) + 1;
  return code.substring(line, offset).contains(_handler);
}

/// `widget.store.remove` as `store.remove`, or null for plumbing and for a
/// private method: what that one does is read where it stands.
String? _short(String name) {
  final parts = name.replaceAll(RegExp('[?!]'), '').split('.');
  if (_plumbing.contains(parts.last)) return null;
  if (parts.length == 1 && parts.single.startsWith('_')) return null;
  const roots = {
    ...{'widget', 'context', 'super', 'this', 'theme', 'look', 'math'},
    ...{'canvas', 'path', 'paint', 'size'},
  };
  final own =
      parts.where((part) => part != 'widget' && part != 'this').toList();
  if (own.length > 1 && roots.contains(own.first)) return null;
  final last = own.length > 2 ? own.sublist(own.length - 2) : own;
  return last.map((part) => part.replaceFirst(RegExp('^_+'), '')).join('.');
}

Iterable<(String, int)> _fields(Source source) sync* {
  for (final match in _textField.allMatches(source.code)) {
    final call = source.callAt(match.end - 1);
    final controller = RegExp(r'controller:\s*([\w.]+)').firstMatch(call);
    final validator = RegExp(r'validator:\s*([\w.]+)').firstMatch(call);
    if (controller != null) {
      final name = controller[1]!.split('.').last;
      yield (name.replaceFirst(RegExp('^_+'), ''), match.start);
    }
    if (validator != null) yield ('validator ${validator[1]}', match.start);
  }
}
