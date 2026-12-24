import 'package:material_ui/material_ui.dart';

import 'food/food_app.dart';
import 'run/run_app.dart';
import 'sleep/sleep_app.dart';

void main() => runApp(const Gallery());

/// Opens any of the three example apps.
class Gallery extends StatelessWidget {
  const Gallery({super.key});

  static const _apps = <(String, Widget)>[
    ('Sleep tracker', SleepApp()),
    ('Food ordering', FoodApp()),
    ('Running', RunApp()),
  ];

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Touchmark examples',
    debugShowCheckedModeBanner: false,
    home: Builder(
      builder: (context) => Scaffold(
        appBar: AppBar(title: const Text('Touchmark examples')),
        body: ListView(
          children: [
            for (final (name, app) in _apps)
              ListTile(
                title: Text(name),
                onTap: () =>
                    Navigator.of(context)
                        .push(MaterialPageRoute<void>(builder: (_) => app)),
              ),
          ],
        ),
      ),
    ),
  );
}
