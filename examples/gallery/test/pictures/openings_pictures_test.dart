import 'package:flutter_test/flutter_test.dart';
import 'package:touchmark_gallery/openings/bands.dart';
import 'package:touchmark_gallery/openings/behind.dart';
import 'package:touchmark_gallery/openings/beside.dart';
import 'package:touchmark_gallery/openings/ground.dart';
import 'package:touchmark_gallery/openings/pages.dart';
import 'package:touchmark_gallery/openings/wall.dart';
import 'package:touchmark_gallery/openings/window.dart';

import 'phone.dart';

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
    testWidgets(name, (tester) => takePicture(tester, 'opening-$name', screen));
  }
}
