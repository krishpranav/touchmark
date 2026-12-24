import 'package:material_ui/material_ui.dart';
import 'package:touchmark_flutter/preview.dart';
import 'package:touchmark_gallery/openings/bands.dart';
import 'package:touchmark_gallery/openings/behind.dart';
import 'package:touchmark_gallery/openings/beside.dart';
import 'package:touchmark_gallery/openings/ground.dart';
import 'package:touchmark_gallery/openings/pages.dart';
import 'package:touchmark_gallery/openings/wall.dart';
import 'package:touchmark_gallery/openings/window.dart';

void main() {
  for (final (name, screen) in [
    ('behind', Behind(onAdd: () {})),
    ('bands', Bands(onOpen: (_) {})),
    ('beside', Beside(onLimit: () {})),
    ('ground', Ground(onAdd: () {})),
    ('pages', Pages(onOrder: (_) {})),
    ('window', const Window()),
    ('wall', Wall(onShow: () {})),
  ]) {
    previewTest(
      'opening-$name',
      states: {PreviewState.full},
      app: (_) => MaterialApp(home: screen),
    );
  }
}
