import 'package:touchmark_gallery/styles/editorial/editorial.dart';
import 'package:touchmark_gallery/styles/editorial/front_screen.dart';
import 'package:touchmark_gallery/styles/editorial/story_screen.dart';

import 'style_preview.dart';

void main() {
  final looks = (light: Editorial.light(), dark: Editorial.dark());
  previewStyle('editorial-front', looks, FrontScreen(onRead: (_) {}));
  previewStyle('editorial-story', looks, StoryScreen(onListen: () {}));
  previewParts('editorial', looks);
}
