import 'package:material_ui/material_ui.dart';

import '../styles/atmospheric/atmospheric.dart';
import 'evening_screen.dart';
import 'morning_screen.dart';
import 'night.dart';

/// The hour decides here, not the phone's setting: the morning is always
/// light and the evening always dark.
class SleepApp extends StatelessWidget {
  const SleepApp({super.key});

  @override
  Widget build(BuildContext context) => Theme(
    data: Atmospheric.light().theme,
    child: MorningScreen(
      nights: sampleNights,
      usual: sampleUsual,
      onSetAlarm: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => Theme(
            data: Atmospheric.dark().theme,
            child: const EveningScreen(),
          ),
        ),
      ),
    ),
  );
}
