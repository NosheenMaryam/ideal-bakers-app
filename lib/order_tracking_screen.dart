import 'dart:async';

import 'package:flutter/material.dart';

import 'models/app_models.dart';
import 'order_map.dart';
import 'repositories/db_repository.dart';
import 'theme.dart';
import 'utils.dart';
import 'widgets.dart';

// Friendly status line + estimated time. Refreshes every 30 seconds.
class _StatusHeadline extends StatefulWidget {
  final OrderModel order;
  const _StatusHeadline({required this.order});

  @override
  State<_StatusHeadline> createState() => _StatusHeadlineState();
}

class _StatusHeadlineState extends State<_StatusHeadline> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String? _etaText(OrderModel o) {
    if (isFinishedStatus(o.status) || o.etaAt <= 0) return null;
    if (o.status == 'Ready for Pickup') return null;
    final int left = ((o.etaAt - DateTime.now().millisecondsSinceEpoch) / 60000)
        .ceil();
    final String what = o.orderType == 'Delivery'
        ? 'Estimated delivery'
        : 'Estimated ready time';
    if (left <= 1) return '$what: any moment now';
    return '$what: about $left min (around ${formatClock(o.etaAt)})';
  }

  @override
  Widget build(BuildContext context) {
    final OrderModel o = widget.order;
    final String? eta = _etaText(o);
    return Card(
      color: AppColors.yellow.withAlpha(60),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              statusHeadline(o.status, o.orderType),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            if (eta != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.schedule, size: 18, color: AppColors.maroon),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      eta,
                      style: const TextStyle(color: AppColors.maroon),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// Shows one order. It updates live when the bakery changes the status.
class OrderTrackingScreen extends StatelessWidget {
  final String orderId;

  const OrderTrackingScreen({super.key, required this.orderId});

  Future<void> _cancel(BuildContext context) async {
    final bool ok = await confirmDialog(
      context,
      title: 'Cancel order?',
      message: 'Do you really want to cancel this order?',
      yesLabel: 'Yes, cancel',
      noLabel: 'No',
    );
    if (!ok || !context.mounted) return;
    try {
      await DbRepository.instance.cancelOrder(orderId);
    } catch (e) {
      if (context.mounted) {
        showMsg(context, 'Could not cancel the order. Please try again.');
      }
    }
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(label, style: const TextStyle(color: Colors.black54)),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Widget _amountRow(String label, int amount, {bool big = false}) {
    final TextStyle style = TextStyle(
      fontSize: big ? 18 : 15,
      fontWeight: big ? FontWeight.bold : FontWeight.normal,
      color: big ? AppColors.maroon : Colors.black87,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(amount == 0 && !big ? 'Free' : 'Rs. $amount', style: style),
        ],
      ),
    );
  }

  // The 4 step timeline
  Widget _timeline(List<String> steps, int current) {
    return Column(
      children: [
        for (int i = 0; i < steps.length; i++)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: i <= current
                        ? AppColors.maroon
                        : Colors.grey.shade300,
                    child: Icon(
                      i <= current ? Icons.check : Icons.circle,
                      size: 14,
                      color: Colors.white,
                    ),
                  ),
                  if (i < steps.length - 1)
                    Container(
                      width: 3,
                      height: 32,
                      color: i < current
                          ? AppColors.maroon
                          : Colors.grey.shade300,
                    ),
                ],
              ),
              const SizedBox(width: 14),
              Padding(
                padding: const EdgeInsets.only(top: 3),
                child: Text(
                  steps[i],
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: i == current
                        ? FontWeight.bold
                        : FontWeight.normal,
                    color: i <= current ? Colors.black : Colors.black45,
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppBar bar = AppBar(title: Text('Order #${orderCode(orderId)}'));

    return StreamBuilder<OrderModel?>(
      stream: DbRepository.instance.orderStream(orderId),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            appBar: bar,
            body: ErrorState(error: snapshot.error),
          );
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            appBar: bar,
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        final OrderModel? order = snapshot.data;
        if (order == null) {
          return Scaffold(
            appBar: bar,
            body: const EmptyState(
              icon: Icons.search_off,
              title: 'Order not found',
            ),
          );
        }

        final List<String> steps = statusSteps(order.orderType);
        final bool cancelled = order.status == 'Cancelled';
        int current = steps.indexOf(order.status);
        if (current < 0) current = 0;

        return Scaffold(
          appBar: bar,
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _StatusHeadline(order: order),
              const SizedBox(height: 12),
              // Status card
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: cancelled
                      ? const Row(
                          children: [
                            Icon(Icons.cancel, color: Colors.red),
                            SizedBox(width: 10),
                            Text(
                              'This order was cancelled',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.red,
                              ),
                            ),
                          ],
                        )
                      : _timeline(steps, current),
                ),
              ),
              const SizedBox(height: 12),

              // Map (OpenStreetMap, no key needed)
              if (!cancelled) ...[
                OrderMapCard(order: order),
                const SizedBox(height: 12),
              ],

              // Details card
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Order details',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _row('Placed on', formatDate(order.createdAt)),
                      _row('Type', order.orderType),
                      _row('Address', order.address),
                      _row('Phone', order.phone),
                      _row(
                        'Payment',
                        order.paymentStatus == 'Paid'
                            ? 'Cash: Paid'
                            : (order.orderType == 'Delivery'
                                  ? 'Cash on Delivery: pay when you receive'
                                  : 'Pay at Pickup'),
                      ),
                      const Divider(),
                      for (final item in order.items)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text('${item.name} × ${item.quantity}'),
                              ),
                              Text('Rs. ${item.lineTotal}'),
                            ],
                          ),
                        ),
                      const Divider(),
                      _amountRow('Subtotal', order.subtotal),
                      _amountRow('Delivery charge', order.deliveryCharge),
                      const Divider(),
                      _amountRow('Total', order.total, big: true),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // The customer can cancel only while the order is just placed
              if (order.status == 'Placed')
                OutlinedButton.icon(
                  onPressed: () => _cancel(context),
                  icon: const Icon(Icons.cancel_outlined),
                  label: const Text('Cancel order'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
