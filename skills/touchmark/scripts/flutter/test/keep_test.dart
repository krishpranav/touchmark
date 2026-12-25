import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../bin/keep.dart';
import '../bin/source.dart';

const _before = r'''
class CartScreen extends StatelessWidget {
  Widget build(context) => Column(children: [
    Text('Your basket'),
    TextFormField(key: Key('code'), controller: _code, validator: isCode),
    IconButton(onPressed: () => widget.store.remove(item)),
    ElevatedButton(
      onPressed: () {
        analytics.logEvent('checkout_tapped');
        Navigator.of(context).pushNamed('/checkout');
      },
    ),
    TextButton(onPressed: widget.onHelp),
    TextButton(onPressed: () => Navigator.push(context,
      MaterialPageRoute(builder: (_) => const TermsScreen()))),
  ]);
}
''';

void main() {
  Inventory of(String code) => Inventory.of([Source('lib/cart.dart', code)]);

  test('lists what a screen can do', () {
    final kept = of(_before);

    expect(kept[Kind.action], containsAll(['store.remove', 'onHelp']));
    expect(kept[Kind.route], containsAll(['/checkout', 'TermsScreen']));
    expect(kept[Kind.event], ['checkout_tapped']);
    expect(kept[Kind.key], ['code']);
    expect(kept[Kind.field], containsAll(['code', 'validator isCode']));
  });

  test('misses nothing when only the look has changed', () {
    final after = _before
        .replaceAll('ElevatedButton', 'FilledButton')
        .replaceAll('Column', 'ListView')
        .replaceAll('widget.store.remove', '_store.remove');

    expect(of(_before).missingIn(of(after)), isEmpty);
  });

  test('names what a redesign has lost, and where it was', () {
    final after = _before
        .replaceAll("analytics.logEvent('checkout_tapped');", '')
        .replaceAll(
            'IconButton(onPressed: () => widget.store.remove(item)),', '');

    final missing = of(_before).missingIn(of(after));

    expect(missing.map((item) => '${item.kind.name} ${item.name}'), [
      'action store.remove',
      'event checkout_tapped',
    ]);
    expect(missing.first.where, 'lib/cart.dart:5');
  });

  test('reports changed words apart: they may have been meant', () {
    final after = _before.replaceAll('Your basket', 'Three things');

    expect(of(_before).missingIn(of(after)), isEmpty);
    expect(of(_before).wordsMissingIn(of(after)), ['Your basket']);
  });

  test('survives being saved and read again', () {
    final read = Inventory.fromJson(of(_before).toJson());

    expect(read.missingIn(of(_before)), isEmpty);
    expect(of(_before).missingIn(read), isEmpty);
  });

  group('in a project', () {
    late Directory project;
    late File screen;
    late String saved;

    setUp(() {
      project = Directory.systemTemp.createTempSync('keep');
      screen = File('${project.path}/cart.dart')..writeAsStringSync(_before);
      saved = '${project.path}/build/keep.json';
    });
    tearDown(() => project.deleteSync(recursive: true));

    void loseTheHelp() => screen.writeAsStringSync(
          _before.replaceAll('TextButton(onPressed: widget.onHelp),', ''),
        );

    test('says what is gone since it was saved', () {
      save([screen.path], file: saved);
      expect(check([screen.path], file: saved).isWhole, isTrue);

      loseTheHelp();
      final result = check([screen.path], file: saved);

      expect(result.isWhole, isFalse);
      expect(result.lines.first, startsWith('missing action: onHelp'));
    });

    test('keeps the first list when saved again halfway', () {
      save([screen.path], file: saved);
      loseTheHelp();

      expect(() => save([screen.path], file: saved), throwsFormatException);
      expect(check([screen.path], file: saved).isWhole, isFalse);
    });

    test('makes a new list for another screen', () {
      save([screen.path], file: saved);
      final other = File('${project.path}/home.dart')
        ..writeAsStringSync('final a = Button(onPressed: widget.onOpen);');

      save([other.path], file: saved);

      expect(check([other.path], file: saved).isWhole, isTrue);
    });

    test('says so when nothing was saved', () {
      expect(() => check([screen.path], file: saved), throwsFormatException);
    });
  });
}
