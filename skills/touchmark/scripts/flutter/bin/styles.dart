/// The twelve styles, and the typefaces each one is set in.
library;

const styleFonts = <String, Map<String, List<int>>>{
  'minimalist': {
    'Host Grotesk': [400, 500],
  },
  'editorial': {
    'Libre Caslon Condensed': [500],
    'Newsreader': [400, 600],
  },
  'swiss': {
    'Archivo': [500, 700],
  },
  'luxury': {
    'Bellefair': [400],
    'Hanken Grotesk': [400],
  },
  'soft': {
    'Zen Maru Gothic': [500, 700],
  },
  'playful': {
    'Sour Gummy': [600, 800],
  },
  'brutalist': {
    'Dela Gothic One': [400],
    'Martian Mono': [400],
  },
  'retro': {
    'Shrikhand': [400],
    'Jost': [500],
  },
  'technical': {
    'B612': [400, 700],
  },
  'atmospheric': {
    'Instrument Sans': [400, 500, 600],
  },
  'bold': {
    'Parkinsans': [500, 800],
  },
  'sporty': {
    'Sofia Sans Extra Condensed': [900],
    'Sofia Sans': [500, 700],
  },
};

/// The style's class: `swiss` is `Swiss`.
String className(String style) =>
    style.substring(0, 1).toUpperCase() + style.substring(1);

/// Throws when one of [styles] is not among the twelve.
void checkStyles(Iterable<String> styles) {
  final unknown = styles.where((style) => !styleFonts.containsKey(style));
  if (unknown.isEmpty) return;
  throw FormatException(
    'No such style: ${unknown.join(', ')}. '
    'There are ${styleFonts.keys.join(', ')}.',
  );
}
