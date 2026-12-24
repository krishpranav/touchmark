import 'package:flutter/widgets.dart';

/// Past this, side-by-side layouts stack.
const _largeText = 1.5;

/// Whether the reader has set text large enough to need the full width.
bool isTextLarge(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(1) > _largeText;

/// For type that is already big. Body text follows the phone's setting all the
/// way; a headline that did the same would break in the middle of its words.
TextScaler headlineScaler(BuildContext context) =>
    MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3);
