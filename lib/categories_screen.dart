import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'item_image.dart';
import 'items_screen.dart';
import 'models/menu_items.dart';
import 'services/menu_catalog.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final MenuCatalog catalog = Get.find<MenuCatalog>();

    // Screen width decides the number of columns (adaptive)
    final double width = MediaQuery.of(context).size.width;
    final int columns = width > 900 ? 4 : (width > 600 ? 3 : 2);

    return Scaffold(
      backgroundColor: const Color(0xFFFFF8E1),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFEB3B),
        iconTheme: const IconThemeData(color: Color(0xFF800000)),
        title: const Text(
          'All Categories',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF800000),
          ),
        ),
      ),
      body: Obx(() {
        final List<CategoryModel> cats = catalog.categories.toList();

        return Padding(
          padding: const EdgeInsets.all(16),
          child: GridView.builder(
            itemCount: cats.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemBuilder: (context, index) {
              final CategoryModel category = cats[index];

              return Card(
                elevation: 2,
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            ItemsScreen(category: category.name),
                      ),
                    );
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: CategoryImage(category: category)),
                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: Text(
                          category.name,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      }),
    );
  }
}
