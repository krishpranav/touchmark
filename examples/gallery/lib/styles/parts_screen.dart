import 'package:material_ui/material_ui.dart';

import '../look/look.dart';
import '../look/parts.dart';

/// A form with the parts every app needs. Nothing here says how it looks: the
/// theme of the style dresses all of it.
class PartsScreen extends StatefulWidget {
  const PartsScreen({super.key});

  @override
  State<PartsScreen> createState() => _PartsScreenState();
}

class _PartsScreenState extends State<PartsScreen> {
  static const _aroundBox = 11.0; // What Flutter keeps free on each side.

  final _name = TextEditingController(text: 'Water the fig');
  final _day = TextEditingController(text: '31 June');
  var _repeat = 'Weekly';
  var _loudness = .6;
  var _isOn = true;
  var _isShared = false;
  var _isDone = true;

  @override
  void dispose() {
    _name.dispose();
    _day.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    Widget inset(Widget child) => Padding(
      padding: EdgeInsets.symmetric(horizontal: look.margin),
      child: child,
    );
    return Field(
      bar: const _Bar(),
      action: PinnedAction('Save reminder', onPressed: () {}),
      children: [
        inset(_Labelled('What', field: TextField(controller: _name))),
        const SizedBox(height: 16),
        inset(
          _Labelled(
            'First day',
            field: TextField(
              controller: _day,
              decoration: const InputDecoration(
                errorText: 'June has 30 days. Pick another date.',
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        inset(
          SegmentedButton(
            showSelectedIcon: false,
            direction: isTextLarge(context) ? Axis.vertical : Axis.horizontal,
            segments: const [
              ButtonSegment(value: 'Daily', label: Text('Daily')),
              ButtonSegment(value: 'Weekly', label: Text('Weekly')),
            ],
            selected: {_repeat},
            onSelectionChanged: (chosen) =>
                setState(() => _repeat = chosen.first),
          ),
        ),
        const SizedBox(height: 8),
        SwitchListTile(
          title: const Text('Ring until I stop it'),
          value: _isOn,
          onChanged: (isOn) => setState(() => _isOn = isOn),
        ),
        const Divider(),
        SwitchListTile(
          title: const Text('Share with the house'),
          value: _isShared,
          onChanged: (isShared) => setState(() => _isShared = isShared),
        ),
        const Divider(),
        CheckboxListTile(
          // The row is what you tap, so the box can stand on the margin.
          contentPadding: EdgeInsets.only(
            left: look.margin,
            right: look.margin - _aroundBox,
          ),
          visualDensity: const VisualDensity(horizontal: -4),
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          title: const Text('Add it to today too'),
          value: _isDone,
          onChanged: (isDone) => setState(() => _isDone = isDone!),
        ),
        const Divider(),
        Padding(
          padding: EdgeInsets.fromLTRB(look.margin, 16, look.margin, 4),
          child: ExcludeSemantics(
            child: Text(
              'Loudness, ${(_loudness * 100).round()}%',
              style: look.body.copyWith(color: look.ink),
            ),
          ),
        ),
        Slider(
          value: _loudness,
          semanticFormatterCallback: (value) =>
              'Loudness ${(value * 100).round()}%',
          onChanged: (loudness) => setState(() => _loudness = loudness),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar();

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(look.margin, 4, look.margin, 10),
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.4,
        child: Row(
          children: [
            Expanded(
              child: Text(
                'New reminder',
                style: look.title.copyWith(color: look.ink),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.maybePop(context),
              child: const Text('Cancel'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Labelled extends StatelessWidget {
  const _Labelled(this.name, {required this.field});

  final String name;
  final Widget field;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Semantics(
      label: name,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: Text(name, style: look.label.copyWith(color: look.soft)),
          ),
          const SizedBox(height: 6),
          DefaultTextStyle.merge(style: look.body, child: field),
        ],
      ),
    );
  }
}

/// What a style shows when something failed, with its menu open or not.
class TroubleScreen extends StatefulWidget {
  const TroubleScreen({this.isMenuOpen = false, super.key});

  final bool isMenuOpen;

  @override
  State<TroubleScreen> createState() => _TroubleScreenState();
}

class _TroubleScreenState extends State<TroubleScreen> {
  @override
  void initState() {
    super.initState();
    if (!widget.isMenuOpen) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => _openMenu());
  }

  void _openMenu() => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => const _Menu(),
  );

  @override
  Widget build(BuildContext context) => Field(
    bar: const _Bar(),
    action: PinnedAction('More', onPressed: _openMenu),
    children: [
      Message(
        title: 'No connection',
        body:
            'Your reminders are safe on this phone. They will reach the '
            'others when you are back online.',
        action: 'Try again',
        onAction: () {},
      ),
    ],
  );
}

class _Menu extends StatelessWidget {
  const _Menu();

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    void close() => Navigator.pop(context);
    return SingleChildScrollView(
      padding: EdgeInsets.only(
        bottom: 16 + MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            leading: const Icon(Icons.schedule),
            title: const Text('Remind me later'),
            onTap: close,
          ),
          ListTile(
            leading: const Icon(Icons.edit_outlined),
            title: const Text('Change the day'),
            onTap: close,
          ),
          ListTile(
            leading: Icon(Icons.delete_outline, color: look.fault),
            title: Text(
              'Delete the reminder',
              style: look.body.copyWith(color: look.fault),
            ),
            onTap: close,
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(look.margin, 10, look.margin, 0),
            child: const FilledButton(onPressed: null, child: Text('Sending')),
          ),
        ],
      ),
    );
  }
}
