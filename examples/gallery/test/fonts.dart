import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

/// Loads the app's own typefaces. Tests otherwise draw every letter as a wide
/// square, and nothing sits where it does on a phone.
Future<void> loadFonts() async {
  if (_hasFonts) return;
  _hasFonts = true;
  final manifest = jsonDecode(await rootBundle.loadString('FontManifest.json'));
  for (final entry
      in (manifest as List<Object?>).cast<Map<String, Object?>>()) {
    final loader = FontLoader(entry['family']! as String);
    for (final font in entry['fonts']! as List<Object?>) {
      loader.addFont(
        rootBundle.load((font! as Map<String, Object?>)['asset']! as String),
      );
    }
    await loader.load();
  }
  final system = File('/System/Library/Fonts/SFNS.ttf');
  if (!system.existsSync()) return;
  final loader = FontLoader('SystemUi')
    ..addFont(system.readAsBytes().then(ByteData.sublistView));
  await loader.load();
}

bool _hasFonts = false;
