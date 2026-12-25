import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'city_map.dart';
import '../styles/sporty/sporty.dart';
import '../styles/style_app.dart';
import 'live_screen.dart';
import 'run_data.dart';
import 'summary_screen.dart';

/// Loads the map, then opens on the run in progress.
class RunApp extends StatefulWidget {
  const RunApp({super.key});

  @override
  State<RunApp> createState() => _RunAppState();
}

class _RunAppState extends State<RunApp> {
  late final Future<CityMap> _map = CityMap.load(rootBundle);

  @override
  Widget build(BuildContext context) => Dressed(
    light: Sporty.light(),
    dark: Sporty.dark(),
    child: FutureBuilder(
      future: _map,
      builder: (context, snapshot) => switch (snapshot) {
        AsyncSnapshot(:final data?) => LiveScreen(
          map: data,
          onFinish: () => Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => Dressed(
                light: Sporty.light(),
                dark: Sporty.dark(),
                child: SummaryScreen(map: data, run: sampleRun),
              ),
            ),
          ),
        ),
        AsyncSnapshot(hasError: true) => const Scaffold(
          body: Center(child: Text('The map did not load.')),
        ),
        _ => const Scaffold(),
      },
    ),
  );
}
