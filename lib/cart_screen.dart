import 'package:flutter/material.dart';

import 'checkout_screen.dart';
import 'config.dart';
import 'item_image.dart';
import 'models/app_models.dart';
import 'repositories/db_repository.dart';
import 'theme.dart';
import 'widgets.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  Future<void> _run(BuildContext context, Future<void> Function() job) async {
    try {
      await job();
    } catch (e) {
      if (context.mounted) showMsg(context, 'Could not update cart: $e');
    }
  }

  Future<void> _clear(BuildContext context) async {
    final bool ok = await confirmDialog(
      context,
      title: 'Clear cart?',
      message: 'All items will be removed from your cart.',
      yesLabel: 'Yes, clear',
    );
    if (ok && context.mounted) {
      await _run(context, () => DbRepository.instance.clearCart());
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<CartItem>>(
      stream: DbRepository.instance.cartStream(),
      builder: (context, snapshot) {
        final List<CartItem> lines = snapshot.data ?? [];
        final int total = lines.fold<int>(0, (sum, l) => sum + l.lineTotal);

        Widget body;
        if (snapshot.hasError) {
          body = ErrorState(error: snapshot.error);
        } else if (!snapshot.hasData) {
          body = const Center(child: CircularProgressIndicator());
        } else if (lines.isEmpty) {
          body = const EmptyState(
            icon: Icons.shopping_cart_outlined,
            title: 'Your cart is empty',
            subtitle: 'Add something tasty from the menu.',
          );
        } else {
          body = Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: lines.length,
                  itemBuilder: (context, index) {
                    final CartItem line = lines[index];
                    return _CartCard(
                      line: line,
                      onQty: (q) => _run(
                        context,
                        () => DbRepository.instance.setQuantity(line.id, q),
                      ),
                      onRemove: () => _run(
                        context,
                        () => DbRepository.instance.removeFromCart(line.id),
                      ),
                    );
                  },
                ),
              ),

              // Total + button
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: AppColors.ivory,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: SafeArea(
                  top: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Subtotal',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Rs. $total',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppColors.maroon,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Delivery charge (Rs. ${AppConfig.deliveryCharge}) is added at checkout for delivery orders.',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const CheckoutScreen(),
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.maroon,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text(
                            'Proceed to Checkout',
                            style: TextStyle(fontSize: 18, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Your Cart'),
            actions: [
              if (lines.isNotEmpty)
                IconButton(
                  tooltip: 'Clear cart',
                  icon: const Icon(Icons.delete_sweep_outlined),
                  onPressed: () => _clear(context),
                ),
            ],
          ),
          body: body,
        );
      },
    );
  }
}

class _CartCard extends StatelessWidget {
  final CartItem line;
  final ValueChanged<int> onQty;
  final VoidCallback onRemove;

  const _CartCard({
    required this.line,
    required this.onQty,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: ItemImage(item: line.menuItem, width: 70, height: 70),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    line.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    line.menuItem.priceText,
                    style: const TextStyle(color: Colors.black54, fontSize: 13),
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline),
                        onPressed: () => onQty(line.quantity - 1),
                      ),
                      Text(
                        '${line.quantity}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline),
                        onPressed: () => onQty(line.quantity + 1),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              children: [
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: onRemove,
                ),
                Text(
                  'Rs. ${line.lineTotal}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.maroon,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
