import 'package:touchmark_gallery/styles/swiss/mountain_pass.dart';
import 'package:touchmark_gallery/styles/swiss/pass_screen.dart';
import 'package:touchmark_gallery/styles/swiss/passes_screen.dart';
import 'package:touchmark_gallery/styles/swiss/swiss.dart';

import 'shots.dart';

void main() {
  final (light, dark) = (Swiss.light(), Swiss.dark());
  takeBoth(
    'swiss-1',
    light: light,
    dark: dark,
    screen: () => PassScreen(pass: MountainPass.furka, onStart: () {}),
  );
  takeBoth(
    'swiss-2',
    light: light,
    dark: dark,
    screen: () =>
        PassesScreen(passes: MountainPass.all, onOpen: (_) {}, onWarn: () {}),
  );
}
