/// One issue of a travel weekly. Sample data: the places are made up.
class Story {
  const Story({
    required this.headline,
    required this.standfirst,
    required this.minutes,
    this.photo,
  });

  final String headline;
  final String standfirst;
  final int minutes;
  final String? photo;
}

abstract final class Issue {
  static const lead = Story(
    headline: 'Nine days of good ice',
    standfirst:
        'The lake at Orrem freezes for a week and a half. The whole valley '
        'takes it off work.',
    minutes: 12,
    photo: 'assets/places/frozen_lake.jpg',
  );

  static const more = [
    Story(
      headline: 'A tent, a pass and no moon',
      standfirst: 'Where the sky is still dark enough to keep you awake.',
      minutes: 8,
      photo: 'assets/places/tent_and_stars.jpg',
    ),
    Story(
      headline: 'The plough goes first',
      standfirst: 'One man keeps eleven villages on the map until April.',
      minutes: 6,
      photo: 'assets/places/snow_road.jpg',
    ),
  ];

  static const opening =
      'They test it with an axe. Three blows near the reeds, three by the '
      'boathouse, and then Marta Lind walks out alone, tapping, listening for '
      'the note to change. Ten centimetres will hold a person. At fifteen she '
      'lets the school come.';

  static const rest =
      'By noon there are two hundred people on the lake and nobody at work. '
      'The baker has moved his table to the jetty. The road from the pass is '
      'open one way at a time, so you arrive in the order of the plough.';

  static const caption = 'The road in, an hour after the plough';

  static const facts = [
    ('Go', 'late January, once the flag is up'),
    ('Ice', '15 cm for groups'),
    ('Train', 'to Orrem Halt, then 2 km on foot'),
    ('Skates', '€9 a day at the boathouse'),
  ];
}
