import 'package:touchmark_gallery/styles/editorial/editorial.dart';
import 'package:touchmark_gallery/styles/editorial/front_screen.dart';
import 'package:touchmark_gallery/styles/editorial/story_screen.dart';

import 'shots.dart';

void main() {
  final (light, dark) = (Editorial.light(), Editorial.dark());
  takeBoth(
    'editorial-1',
    light: light,
    dark: dark,
    screen: () => FrontScreen(onRead: (_) {}),
  );
  takeBoth(
    'editorial-2',
    light: light,
    dark: dark,
    screen: () => StoryScreen(onListen: () {}),
  );
  takeLayouts('editorial', light: Editorial.light(), dark: Editorial.dark());
}
