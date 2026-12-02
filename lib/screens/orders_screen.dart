import 'package:flutter/material.dart';
import '../models/order.dart';
import '../state/app_state.dart';
import '../widgets/status_chip.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  Future<void> _confirmCancel(
      BuildContext context, AppState state, Order o) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel order?'),
        content: Text(
            'Order #${o.id.substring(0, 5).toUpperCase()} will be deleted.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Cancel order'),
          ),
        ],
      ),
    );
    if (yes != true) return;
    try {
      await state.cancelOrder(o);
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not cancel: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) => Scaffold(
        appBar: AppBar(title: const Text('My Orders')),
        body: state.orders.isEmpty
            ? const Center(child: Text('No orders yet'))
            : ListView.builder(
                itemCount: state.orders.length,
                itemBuilder: (context, i) {
                  final o = state.orders[i];
                  return Card(
                    margin:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                    'Order #${o.id.substring(0, 5).toUpperCase()} • ID ${o.studentId}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium),
                              ),
                              StatusChip(status: o.status),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text('Placed at ${_time(o.placedAt)}',
                              style: TextStyle(color: Colors.grey.shade600)),
                          const SizedBox(height: 6),
                          for (final l in o.lines)
                            Text('${l.qty}x ${l.item.name}'),
                          const SizedBox(height: 6),
                          Text(
                              'Total: ₱${o.total.toStringAsFixed(0)} (pay on pickup)'),
                          if (o.status == OrderStatus.pending)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                TextButton(
                                  onPressed: () =>
                                      _confirmCancel(context, state, o),
                                  child: const Text('Cancel order'),
                                ),
                                TextButton(
                                  onPressed: () => state.markReady(o),
                                  child: const Text('Mark as Ready (staff demo)'),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}

String _time(DateTime d) {
  final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final m = d.minute.toString().padLeft(2, '0');
  final ap = d.hour >= 12 ? 'PM' : 'AM';
  return '$h:$m $ap';
}