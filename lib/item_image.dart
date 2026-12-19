import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'data/menu_data.dart' as local;
import 'models/menu_items.dart';
import 'services/menu_catalog.dart';

// Picture of a menu item.
// 1) the link saved in the database  2) the picture in assets/items
// 3) the picture of its category  4) a plain icon
class ItemImage extends StatelessWidget {
  final MenuItem item;
  final double? width;
  final double? height;

  const ItemImage({super.key, required this.item, this.width, this.height});

  Widget _categoryFallback() {
    final CategoryModel? c = Get.find<MenuCatalog>().categoryByName(
      item.category,
    );
    if (c == null) return _placeholder(width, height);
    return CategoryImage(category: c, width: width, height: height);
  }

  // Pixel size to decode at. Decoding at the real on-screen size (x device
  // pixel ratio) keeps pictures sharp and uses less memory. Null = full size.
  int? _px(BuildContext context, double? logical) {
    if (logical == null || logical.isInfinite || logical <= 0) return null;
    return (logical * MediaQuery.of(context).devicePixelRatio).round();
  }

  Widget _asset(BuildContext context) {
    return Image.asset(
      item.imagePath,
      width: width,
      height: height,
      fit: BoxFit.cover,
      cacheWidth: _px(context, width),
      filterQuality: FilterQuality.high,
      gaplessPlayback: true,
      errorBuilder: (context, error, stackTrace) => _categoryFallback(),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (item.imageUrl.isNotEmpty) {
      return Image.network(
        item.imageUrl,
        width: width,
        height: height,
        fit: BoxFit.cover,
        cacheWidth: _px(context, width),
        filterQuality: FilterQuality.high,
        gaplessPlayback: true,
        errorBuilder: (context, error, stackTrace) => _asset(context),
      );
    }
    return _asset(context);
  }
}

// Picture of a category (database link, or the picture in assets/categories)
class CategoryImage extends StatelessWidget {
  final CategoryModel category;
  final double? width;
  final double? height;

  const CategoryImage({
    super.key,
    required this.category,
    this.width,
    this.height,
  });

  Widget _asset() {
    final String? path = local.categoryImages[category.name];
    if (path == null) return _placeholder(width, height);
    return Image.asset(
      path,
      width: width,
      height: height,
      fit: BoxFit.cover,
      filterQuality: FilterQuality.high,
      gaplessPlayback: true,
      errorBuilder: (context, error, stackTrace) => _placeholder(width, height),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (category.imageUrl.isNotEmpty) {
      return Image.network(
        category.imageUrl,
        width: width,
        height: height,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.high,
        gaplessPlayback: true,
        errorBuilder: (context, error, stackTrace) => _asset(),
      );
    }
    return _asset();
  }
}

Widget _placeholder(double? width, double? height) {
  return Container(
    width: width,
    height: height,
    color: const Color(0xFFFFE082),
    child: const Icon(Icons.bakery_dining, color: Color(0xFF800000)),
  );
}
