import 'package:material_ui/material_ui.dart';

import 'larder.dart';
import 'menu.dart';
import 'order.dart';

/// Shows up with the first bowl and keeps count.
class OrderBar extends StatelessWidget {
  const OrderBar({super.key, required this.order});

  final OrderStore order;

  void _open(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => Theme(
      data: Larder.theme,
      child: _OrderSheet(order: order),
    ),
  );

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: order,
    builder: (context, value, _) => AnimatedSlide(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      offset: Offset(0, value.isEmpty ? 1.2 : 0),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Larder.yolk.withValues(alpha: 0), Larder.yolk],
            stops: const [0, .62],
          ),
        ),
        child: SafeArea(
          top: false,
          minimum: const EdgeInsets.only(bottom: 14),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 24, 12, 0),
            child: FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(62),
                elevation: 12,
                shadowColor: Larder.bowlShadow,
              ),
              onPressed: value.isEmpty ? null : () => _open(context),
              child: Row(
                children: [
                  const Expanded(child: Text('View order')),
                  Text(value.bowls == 1 ? '1 bowl' : '${value.bowls} bowls'),
                  const SizedBox(width: 18),
                  Text(pounds(value.pence)),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _OrderSheet extends StatelessWidget {
  const _OrderSheet({required this.order});

  final OrderStore order;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: order,
    builder: (context, value, _) => SafeArea(
      minimum: const EdgeInsets.only(bottom: 20),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Larder.margin, 26, Larder.margin, 0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Your order', style: Larder.name),
            const SizedBox(height: 14),
            if (value.isEmpty)
              const Text('Nothing here yet.', style: Larder.body),
            for (final line in value.lines)
              _OrderRow(line: line, onRemove: () => order.remove(line)),
            const SizedBox(height: 18),
            Row(
              children: [
                const Expanded(child: Text('Total', style: Larder.title)),
                Text(pounds(value.pence), style: Larder.title),
              ],
            ),
            const SizedBox(height: 10),
            const Text(
              'Paying is not part of this example.',
              style: Larder.body,
            ),
          ],
        ),
      ),
    ),
  );
}

class _OrderRow extends StatelessWidget {
  const _OrderRow({required this.line, required this.onRemove});

  final OrderLine line;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 10),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: Larder.hairline)),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${line.quantity} × ${line.dish.name}', style: Larder.title),
              if (line.choices.isNotEmpty)
                Text(line.choices, style: Larder.body),
            ],
          ),
        ),
        Text(pounds(line.pence), style: Larder.body),
        IconButton(
          tooltip: 'Remove ${line.dish.name}',
          onPressed: onRemove,
          icon: const Icon(Icons.close_rounded),
        ),
      ],
    ),
  );
}
