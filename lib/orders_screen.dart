import 'package:flutter/material.dart';

import 'cart_screen.dart';
import 'models/app_models.dart';
import 'order_tracking_screen.dart';
import 'repositories/db_repository.dart';
import 'theme.dart';
import 'utils.dart';
import 'widgets.dart';

// Order history: live list of all orders of the logged in user
class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  String _filter = 'All'; // All, Active, Completed

  // REORDER: put old items in the cart, then open the cart
  Future<void> _reorder(OrderModel order) async {
    try {
      final List<String> skipped = await DbRepository.instance.reorder(order);
      if (!mounted) return;
      if (skipped.isNotEmpty) {
        showMsg(context, 'Not available right now: ${skipped.join(', ')}');
      }
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const CartScreen()),
      );
    } catch (e) {
      if (mounted) showMsg(context, 'Could not reorder: $e');
    }
  }

  void _open(OrderModel order) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => OrderTrackingScreen(orderId: order.id),
      ),
    );
  }

  Widget _filterChip(String label) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: _filter == label,
        selectedColor: AppColors.yellow,
        onSelected: (_) => setState(() => _filter = label),
      ),
    );
  }

  Widget _orderCard(OrderModel o) {
    final Color color = statusColor(o.status);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _open(o),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Order #${orderCode(o.id)}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'Rs. ${o.total}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.maroon,
                    ),
                  ),
                ],
              ),
              Text(
                formatDate(o.createdAt),
                style: const TextStyle(color: Colors.black54, fontSize: 13),
              ),
              const SizedBox(height: 6),
              Text(o.summary, maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 10),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: color.withAlpha(30),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      o.status,
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    o.orderType,
                    style: const TextStyle(color: Colors.black54),
                  ),
                  const Spacer(),
                  OutlinedButton.icon(
                    onPressed: () => _reorder(o),
                    icon: const Icon(Icons.replay, size: 18),
                    label: const Text('Reorder'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.maroon,
                      shape: const StadiumBorder(),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Order History')),
      body: StreamBuilder<List<OrderModel>>(
        stream: DbRepository.instance.ordersStream(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return ErrorState(error: snapshot.error);
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final List<OrderModel> all = snapshot.data!;
          if (all.isEmpty) {
            return const EmptyState(
              icon: Icons.receipt_long,
              title: 'No orders yet',
              subtitle: 'Your placed orders will appear here.',
            );
          }

          final List<OrderModel> shown = all.where((o) {
            if (_filter == 'Active') return !isFinishedStatus(o.status);
            if (_filter == 'Completed') return isFinishedStatus(o.status);
            return true;
          }).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Row(
                  children: [
                    _filterChip('All'),
                    _filterChip('Active'),
                    _filterChip('Completed'),
                  ],
                ),
              ),
              Expanded(
                child: shown.isEmpty
                    ? EmptyState(
                        icon: Icons.receipt_long,
                        title: 'No ${_filter.toLowerCase()} orders',
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: shown.length,
                        itemBuilder: (context, index) =>
                            _orderCard(shown[index]),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
