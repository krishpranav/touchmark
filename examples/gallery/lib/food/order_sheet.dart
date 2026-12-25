import 'package:material_ui/material_ui.dart';

import '../look/parts.dart' show shadeOf;
import '../look/look.dart';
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
      data: Theme.of(context),
      child: _OrderSheet(order: order),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return ValueListenableBuilder(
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
              colors: [look.field.withValues(alpha: 0), look.field],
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
                  shadowColor: shadeOf(look.field),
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
}

class _OrderSheet extends StatelessWidget {
  const _OrderSheet({required this.order});

  final OrderStore order;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return ValueListenableBuilder(
      valueListenable: order,
      builder: (context, value, _) => SafeArea(
        minimum: const EdgeInsets.only(bottom: 20),
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(look.margin, 26, look.margin, 0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Your order', style: look.headline),
              const SizedBox(height: 14),
              if (value.isEmpty)
                Text(
                  'Nothing here yet.',
                  style: look.body.copyWith(color: look.soft),
                ),
              for (final line in value.lines)
                _OrderRow(line: line, onRemove: () => order.remove(line)),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(child: Text('Total', style: look.title)),
                  Text(pounds(value.pence), style: look.title),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                'Paying is not part of this example.',
                style: look.body.copyWith(color: look.soft),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrderRow extends StatelessWidget {
  const _OrderRow({required this.line, required this.onRemove});

  final OrderLine line;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: look.line)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${line.quantity} × ${line.dish.name}', style: look.title),
                if (line.choices.isNotEmpty)
                  Text(
                    line.choices,
                    style: look.body.copyWith(color: look.soft),
                  ),
              ],
            ),
          ),
          Text(pounds(line.pence), style: look.body.copyWith(color: look.soft)),
          IconButton(
            tooltip: 'Remove ${line.dish.name}',
            onPressed: onRemove,
            icon: const Icon(Icons.close_rounded),
          ),
        ],
      ),
    );
  }
}
