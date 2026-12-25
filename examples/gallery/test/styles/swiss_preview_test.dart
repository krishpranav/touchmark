import 'package:touchmark_gallery/styles/swiss/mountain_pass.dart';
import 'package:touchmark_gallery/styles/swiss/pass_screen.dart';
import 'package:touchmark_gallery/styles/swiss/passes_screen.dart';
import 'package:touchmark_gallery/styles/swiss/swiss.dart';

import 'style_preview.dart';

void main() {
  final looks = (light: Swiss.light(), dark: Swiss.dark());
  previewStyle(
    'swiss-pass',
    looks,
    PassScreen(pass: MountainPass.furka, onStart: () {}),
  );
  previewStyle(
    'swiss-passes',
    looks,
    PassesScreen(passes: MountainPass.all, onOpen: (_) {}, onWarn: () {}),
  );
  previewParts('swiss', looks);
}
