import 'package:material_ui/material_ui.dart';
import 'package:touchmark_gallery/look/look.dart';
import 'package:touchmark_gallery/openings/bands.dart';
import 'package:touchmark_gallery/openings/behind.dart';
import 'package:touchmark_gallery/openings/beside.dart';
import 'package:touchmark_gallery/openings/dress.dart';
import 'package:touchmark_gallery/openings/ground.dart';
import 'package:touchmark_gallery/openings/pages.dart';
import 'package:touchmark_gallery/openings/wall.dart';
import 'package:touchmark_gallery/openings/window.dart';

/// The seven layouts, and what each wears in the picture that shows them.
final layouts = <(String, Look, Widget)>[
  ('behind', Dress.behind, Behind(onAdd: () {})),
  ('bands', Dress.bands, Bands(onOpen: (_) {})),
  ('beside', Dress.beside, Beside(onLimit: () {})),
  ('ground', Dress.ground, Ground(onAdd: () {})),
  ('pages', Dress.pages, Pages(onOrder: (_) {})),
  ('window', Dress.window, const Window()),
  ('wall', Dress.wall, Wall(onShow: () {})),
];
