import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../look/look.dart';
import '../../look/parts.dart';
import 'issue.dart';

/// The front page: the name of the paper stands in the sky of the lead photo.
class FrontScreen extends StatelessWidget {
  const FrontScreen({required this.onRead, super.key});

  final ValueChanged<Story> onRead;

  static const _night = Color(0xFF10282B); // What reads on the ice.

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return AnnotatedRegion(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: ListView(
          padding: EdgeInsets.zero,
          children: [
            const _Cover(ink: _night),
            _Lead(Issue.lead, onTap: () => onRead(Issue.lead)),
            for (final story in Issue.more) ...[
              Divider(indent: look.margin, endIndent: look.margin),
              _Short(story, onTap: () => onRead(story)),
            ],
            const SizedBox(height: 24),
          ],
        ),
        bottomNavigationBar: const _Tabs(),
      ),
    );
  }
}

class _Cover extends StatelessWidget {
  const _Cover({required this.ink});

  final Color ink;

  static const _horizon = .605; // Where the skaters are in the photo.
  static const _proportion = 1.08;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final width = MediaQuery.sizeOf(context).width;
    return SizedBox(
      height: width * _proportion,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            Issue.lead.photo!,
            fit: BoxFit.cover,
            alignment: const FractionalOffset(.5, _horizon),
            semanticLabel: 'Skaters, very small, on a frozen green lake',
          ),
          Positioned(
            left: look.margin,
            right: look.margin,
            top: MediaQuery.paddingOf(context).top + 8,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Poster('Slow Roads', style: look.figure.copyWith(color: ink)),
                const SizedBox(height: 6),
                Text(
                  'Winter, number 31',
                  style: look.label.copyWith(color: ink),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Lead extends StatelessWidget {
  const _Lead(this.story, {required this.onTap});

  final Story story;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.fromLTRB(look.margin, 18, look.margin, 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Balanced(
              story.headline,
              scaler: headlineScaler(context),
              style: look.headline.copyWith(color: look.ink),
            ),
            const SizedBox(height: 12),
            Balanced(
              story.standfirst,
              style: look.body.copyWith(color: look.ink),
            ),
          ],
        ),
      ),
    );
  }
}

/// A smaller story: words on the left, its photo standing tall on the right.
class _Short extends StatelessWidget {
  const _Short(this.story, {required this.onTap});

  final Story story;
  final VoidCallback onTap;

  static const _photo = Size.square(112);

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Balanced(
          story.headline,
          scaler: headlineScaler(context),
          style: look.title.copyWith(color: look.ink),
        ),
        const SizedBox(height: 8),
        Text(story.standfirst, style: look.label.copyWith(color: look.soft)),
      ],
    );
    final photo = Image.asset(
      story.photo!,
      width: _photo.width,
      height: _photo.height,
      fit: BoxFit.cover,
      alignment: const Alignment(0, .82),
      excludeFromSemantics: true,
    );
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: look.margin, vertical: 20),
        child: isTextLarge(context)
            ? words
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: words),
                  const SizedBox(width: 20),
                  photo,
                ],
              ),
      ),
    );
  }
}

class _Tabs extends StatelessWidget {
  const _Tabs();

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: look.field,
        border: Border(top: look.rule),
      ),
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.4,
        child: NavigationBar(
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.article_outlined),
              selectedIcon: Icon(Icons.article),
              label: 'This week',
            ),
            NavigationDestination(
              icon: Icon(Icons.layers_outlined),
              label: 'Issues',
            ),
            NavigationDestination(
              icon: Icon(Icons.bookmark_outline),
              label: 'Saved',
            ),
          ],
        ),
      ),
    );
  }
}
