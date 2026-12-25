/// A road over the Alps, and whether you can take it today.
class MountainPass {
  const MountainPass(
    this.name,
    this.metres, {
    required this.from,
    required this.to,
    this.closedBy,
  });

  final String name;
  final int metres;
  final String from;
  final String to;

  /// What keeps it shut, or null while it is open.
  final String? closedBy;

  bool get isOpen => closedBy == null;

  /// Names and heights are real. What is open today is sample data.
  static const all = [
    furka,
    MountainPass('Susten', 2224, from: 'Wassen', to: 'Innertkirchen'),
    MountainPass(
      'Grimsel',
      2164,
      from: 'Gletsch',
      to: 'Guttannen',
      closedBy: 'Snow',
    ),
    MountainPass('Gotthard', 2106, from: 'Airolo', to: 'Hospental'),
    MountainPass(
      'Oberalp',
      2044,
      from: 'Andermatt',
      to: 'Disentis',
      closedBy: 'Rockfall',
    ),
    MountainPass('Klausen', 1948, from: 'Altdorf', to: 'Linthal'),
  ];

  static const furka = MountainPass(
    'Furka',
    2429,
    from: 'Realp',
    to: 'Gletsch',
  );
}
