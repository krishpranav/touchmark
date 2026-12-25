import 'package:touchmark_gallery/look/look.dart';
import 'package:touchmark_gallery/styles/atmospheric/atmospheric.dart';
import 'package:touchmark_gallery/styles/bold/bold.dart';
import 'package:touchmark_gallery/styles/brutalist/brutalist.dart';
import 'package:touchmark_gallery/styles/editorial/editorial.dart';
import 'package:touchmark_gallery/styles/luxury/luxury.dart';
import 'package:touchmark_gallery/styles/minimalist/minimalist.dart';
import 'package:touchmark_gallery/styles/playful/playful.dart';
import 'package:touchmark_gallery/styles/retro/retro.dart';
import 'package:touchmark_gallery/styles/soft/soft.dart';
import 'package:touchmark_gallery/styles/sporty/sporty.dart';
import 'package:touchmark_gallery/styles/swiss/swiss.dart';
import 'package:touchmark_gallery/styles/technical/technical.dart';

/// Every style, by day and by night.
final styles = <(String, Look, Look)>[
  ('minimalist', Minimalist.light(), Minimalist.dark()),
  ('editorial', Editorial.light(), Editorial.dark()),
  ('swiss', Swiss.light(), Swiss.dark()),
  ('luxury', Luxury.light(), Luxury.dark()),
  ('soft', Soft.light(), Soft.dark()),
  ('playful', Playful.light(3), Playful.dark(3)),
  ('brutalist', Brutalist.light(), Brutalist.dark()),
  ('retro', Retro.light(), Retro.dark()),
  ('technical', Technical.light(), Technical.dark()),
  ('atmospheric', Atmospheric.light(), Atmospheric.dark()),
  ('bold', Bold.light(), Bold.dark()),
  ('sporty', Sporty.light(), Sporty.dark()),
];
