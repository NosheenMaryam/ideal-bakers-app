import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'item_detail_screen.dart';
import 'item_image.dart';
import 'models/menu_items.dart';
import 'services/menu_catalog.dart';
import 'theme.dart';
import 'widgets.dart';

// Search the whole menu by item name, category or description
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final String q = _query.trim().toLowerCase();
    final List<MenuItem> results = q.isEmpty
        ? []
        : Get.find<MenuCatalog>().items
              .where(
                (i) =>
                    i.name.toLowerCase().contains(q) ||
                    i.category.toLowerCase().contains(q) ||
                    i.description.toLowerCase().contains(q),
              )
              .toList();

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          autofocus: true,
          onChanged: (v) => setState(() => _query = v),
          decoration: const InputDecoration(
            hintText: 'Search for your favorite treats...',
            border: InputBorder.none,
          ),
        ),
      ),
      body: q.isEmpty
          ? const EmptyState(
              icon: Icons.search,
              title: 'Search the menu',
              subtitle: 'Try "cake", "burger" or "jalebi".',
            )
          : results.isEmpty
          ? EmptyState(
              icon: Icons.search_off,
              title: 'Nothing found for "$_query"',
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: results.length,
              itemBuilder: (context, index) {
                final MenuItem item = results[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(12),
                    leading: ClipOval(
                      child: ItemImage(item: item, width: 56, height: 56),
                    ),
                    title: Text(
                      item.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(item.category),
                    trailing: Text(
                      item.priceText,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.maroon,
                      ),
                    ),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ItemDetailScreen(item: item),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
