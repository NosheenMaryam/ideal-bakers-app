import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'item_detail_screen.dart';
import 'item_image.dart';
import 'models/menu_items.dart';
import 'services/menu_catalog.dart';
import 'widgets.dart';

class ItemsScreen extends StatelessWidget {
  final String category;

  const ItemsScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    final MenuCatalog catalog = Get.find<MenuCatalog>();

    return Scaffold(
      backgroundColor: const Color(0xFFFFF8E1),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFEB3B),
        iconTheme: const IconThemeData(color: Color(0xFF800000)),
        title: Text(
          category,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF800000),
          ),
        ),
      ),
      body: Obx(() {
        // Only the items of this category
        final List<MenuItem> items = catalog.items
            .where((item) => item.category == category)
            .toList();

        if (items.isEmpty) {
          return const EmptyState(
            icon: Icons.restaurant_menu,
            title: 'No items in this category yet',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final MenuItem item = items[index];

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Opacity(
                opacity: item.available ? 1 : 0.5,
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),
                  leading: ClipOval(
                    child: ItemImage(item: item, width: 56, height: 56),
                  ),
                  title: Text(
                    item.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(item.description),
                  trailing: Text(
                    item.available ? item.priceText : 'Sold out',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: item.available
                          ? const Color(0xFF800000)
                          : Colors.red,
                    ),
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ItemDetailScreen(item: item),
                      ),
                    );
                  },
                ),
              ),
            );
          },
        );
      }),
    );
  }
}
