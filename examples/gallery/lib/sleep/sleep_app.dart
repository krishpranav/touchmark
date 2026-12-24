import 'package:material_ui/material_ui.dart';

import 'daybreak.dart';
import 'evening_screen.dart';
import 'morning_screen.dart';
import 'night.dart';

class SleepApp extends StatelessWidget {
  const SleepApp({super.key});

  @override
  Widget build(BuildContext context) => Theme(
    data: Daybreak.morning,
    child: MorningScreen(
      nights: sampleNights,
      usual: sampleUsual,
      onSetAlarm: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) =>
              Theme(data: Daybreak.evening, child: const EveningScreen()),
        ),
      ),
    ),
  );
}
