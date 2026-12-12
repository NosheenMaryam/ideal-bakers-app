import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'cake_requests_screen.dart';
import 'cart_screen.dart';
import 'controllers/notification_controller.dart';
import 'categories_screen.dart';
import 'custom_cake_screen.dart';
import 'notifications_screen.dart';
import 'orders_screen.dart';
import 'profile_screen.dart';
import 'services/auth_helpers.dart';
import 'repositories/db_repository.dart';
import 'theme.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  // Close the drawer first, then open the screen
  void _go(BuildContext context, Widget page) {
    final NavigatorState nav = Navigator.of(context);
    nav.pop();
    nav.push(MaterialPageRoute(builder: (context) => page));
  }

  // One row of the drawer
  Widget _item(
    IconData icon,
    String title,
    VoidCallback onTap, {
    Widget? trailing,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.black87),
      title: Text(title, style: const TextStyle(fontSize: 16)),
      trailing: trailing,
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    final User? user = FirebaseAuth.instance.currentUser;
    final String name = (user?.displayName?.isNotEmpty ?? false)
        ? user!.displayName!
        : 'Ideal Bakers Customer';

    return Drawer(
      backgroundColor: AppColors.ivory,
      child: Column(
        children: [
          // Red header
          Container(
            width: double.infinity,
            color: AppColors.red,
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: SafeArea(
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: AppColors.yellow,
                    child: Text(
                      name[0].toUpperCase(),
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: AppColors.red,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user?.email ?? '',
                    style: const TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ),
          ),

          // Menu rows
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(top: 8),
              children: [
                _item(
                  Icons.home_outlined,
                  'Home',
                  () => Navigator.pop(context),
                ),
                _item(
                  Icons.restaurant_menu,
                  'Menu',
                  () => _go(context, const CategoriesScreen()),
                ),
                _item(
                  Icons.cake_outlined,
                  'Customize Cake',
                  () => _go(context, const CustomCakeScreen()),
                ),
                _item(
                  Icons.shopping_cart_outlined,
                  'My Cart',
                  () => _go(context, const CartScreen()),
                  trailing: StreamBuilder<int>(
                    stream: DbRepository.instance.cartCountStream(),
                    builder: (context, snapshot) {
                      final int count = snapshot.data ?? 0;
                      if (count == 0) return const SizedBox.shrink();
                      return CircleAvatar(
                        radius: 12,
                        backgroundColor: AppColors.red,
                        child: Text(
                          '$count',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                _item(
                  Icons.notifications_none,
                  'Notifications',
                  () => _go(context, const NotificationsScreen()),
                  trailing: Obx(() {
                    final int count =
                        Get.find<NotificationController>().unread.value;
                    if (count == 0) return const SizedBox.shrink();
                    return CircleAvatar(
                      radius: 12,
                      backgroundColor: AppColors.red,
                      child: Text(
                        '$count',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                    );
                  }),
                ),
                _item(
                  Icons.receipt_long_outlined,
                  'Order History',
                  () => _go(context, const OrdersScreen()),
                ),
                _item(
                  Icons.history,
                  'My Cake Requests',
                  () => _go(context, const CakeRequestsScreen()),
                ),
                _item(
                  Icons.person_outline,
                  'Profile & Settings',
                  () => _go(context, const ProfileScreen()),
                ),
              ],
            ),
          ),

          // Logout at the bottom
          const Divider(height: 1),
          SafeArea(
            top: false,
            child: ListTile(
              leading: const Icon(Icons.logout, color: AppColors.red),
              title: const Text(
                'Logout',
                style: TextStyle(
                  color: AppColors.red,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              onTap: () => confirmAndLogout(context),
            ),
          ),
        ],
      ),
    );
  }
}
