import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'controllers/notification_controller.dart';
import 'models/app_models.dart';
import 'repositories/db_repository.dart';
import 'theme.dart';
import 'utils.dart';
import 'widgets.dart';

// Bell icon with the number of unread messages (used on Home)
class NotificationBell extends StatelessWidget {
  const NotificationBell({super.key});

  @override
  Widget build(BuildContext context) {
    final NotificationController c = Get.find<NotificationController>();
    return Obx(() {
      final int count = c.unread.value;
      return Stack(
        children: [
          IconButton(
            tooltip: 'Notifications',
            icon: const Icon(Icons.notifications_none),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const NotificationsScreen(),
              ),
            ),
          ),
          if (count > 0)
            Positioned(
              right: 6,
              top: 6,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '$count',
                  style: const TextStyle(color: Colors.white, fontSize: 10),
                ),
              ),
            ),
        ],
      );
    });
  }
}

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  IconData _icon(AppNotification n) {
    if (n.type == 'cake') return Icons.cake_outlined;
    if (n.type == 'stock') return Icons.inventory_2_outlined;
    final String t = n.title.toLowerCase();
    if (t.contains('accepted')) return Icons.thumb_up_alt_outlined;
    if (t.contains('way')) return Icons.delivery_dining;
    if (t.contains('delivered')) return Icons.check_circle_outline;
    if (t.contains('cancel')) return Icons.cancel_outlined;
    if (t.contains('pickup')) return Icons.storefront_outlined;
    if (t.contains('prepar')) return Icons.local_fire_department_outlined;
    return Icons.receipt_long_outlined;
  }

  @override
  Widget build(BuildContext context) {
    final NotificationController c = Get.find<NotificationController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          Obx(
            () => c.unread.value == 0
                ? const SizedBox.shrink()
                : TextButton(
                    onPressed: () async {
                      try {
                        await DbRepository.instance.markAllNotificationsRead(
                          c.items.toList(),
                        );
                      } catch (e) {
                        if (context.mounted) {
                          showMsg(context, 'Could not update: $e');
                        }
                      }
                    },
                    child: const Text('Mark all read'),
                  ),
          ),
        ],
      ),
      body: Obx(() {
        final List<AppNotification> list = c.items.toList();
        if (list.isEmpty) {
          return const EmptyState(
            icon: Icons.notifications_none,
            title: 'No notifications yet',
            subtitle: 'Updates about your orders will appear here.',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: list.length,
          itemBuilder: (context, index) {
            final AppNotification n = list[index];

            return Dismissible(
              key: ValueKey(n.id),
              direction: DismissDirection.endToStart,
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 20),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.red.shade100,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.delete_outline, color: Colors.red),
              ),
              onDismissed: (_) {
                DbRepository.instance
                    .deleteNotification(n.id)
                    .catchError((e) => debugPrint('Could not delete: $e'));
              },
              child: Card(
                margin: const EdgeInsets.only(bottom: 12),
                color: n.read ? AppColors.ivory : const Color(0xFFFFF3CD),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),
                  leading: CircleAvatar(
                    backgroundColor: AppColors.maroon,
                    child: Icon(_icon(n), color: Colors.white),
                  ),
                  title: Text(
                    n.title,
                    style: TextStyle(
                      fontWeight: n.read ? FontWeight.w500 : FontWeight.bold,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text('${n.body}\n${formatDate(n.createdAt)}'),
                  ),
                  isThreeLine: true,
                  onTap: () => c.open(n),
                ),
              ),
            );
          },
        );
      }),
    );
  }
}
