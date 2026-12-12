import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../data/menu_data.dart' as local;
import '../models/menu_items.dart';

// Holds the menu (categories + items) for the whole app.
// It listens to Firestore live. If Firestore has no menu yet, it shows the
// local menu from lib/data/menu_data.dart, so the app is never empty.
class MenuCatalog extends GetxController {
  final RxList<MenuItem> items = <MenuItem>[].obs;
  final RxList<CategoryModel> categories = <CategoryModel>[].obs;

  List<MenuItem> _cloudItems = [];
  List<CategoryModel> _cloudCategories = [];
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _itemsSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _categoriesSub;

  @override
  void onInit() {
    super.onInit();
    _refresh(); // start with the local menu

    final FirebaseFirestore fs = FirebaseFirestore.instance;

    _itemsSub = fs.collection('items').snapshots().listen((snap) {
      _cloudItems = snap.docs
          .map((d) => MenuItem.fromMap(d.id, d.data()))
          .toList();
      _refresh();
    }, onError: (e) => debugPrint('Could not load items: $e'));

    _categoriesSub = fs.collection('categories').snapshots().listen((snap) {
      _cloudCategories = snap.docs
          .map((d) => CategoryModel.fromMap(d.id, d.data()))
          .toList();
      _refresh();
    }, onError: (e) => debugPrint('Could not load categories: $e'));
  }

  @override
  void onClose() {
    _itemsSub?.cancel();
    _categoriesSub?.cancel();
    super.onClose();
  }

  void _refresh() {
    // Items
    if (_cloudItems.isNotEmpty) {
      final List<MenuItem> list = List<MenuItem>.from(_cloudItems);
      list.sort((a, b) => a.name.compareTo(b.name));
      items.assignAll(list);
    } else {
      items.assignAll(local.menuItems);
    }

    // Categories
    if (_cloudCategories.isNotEmpty) {
      final List<CategoryModel> list = List<CategoryModel>.from(
        _cloudCategories,
      );
      list.sort((a, b) {
        final int byOrder = a.order.compareTo(b.order);
        return byOrder != 0 ? byOrder : a.name.compareTo(b.name);
      });
      categories.assignAll(list);
    } else if (_cloudItems.isNotEmpty) {
      // Items exist but no categories: make categories from the items
      final List<String> names = [];
      for (final i in _cloudItems) {
        if (!names.contains(i.category)) names.add(i.category);
      }
      names.sort();
      categories.assignAll([
        for (int n = 0; n < names.length; n++)
          CategoryModel(id: names[n], name: names[n], order: n),
      ]);
    } else {
      categories.assignAll([
        for (int n = 0; n < local.categories.length; n++)
          CategoryModel(
            id: _slug(local.categories[n]),
            name: local.categories[n],
            order: n,
          ),
      ]);
    }
  }

  static String _slug(String s) => s
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
      .replaceAll(RegExp(r'^_+|_+$'), '');

  // ---------- helpers for the screens ----------

  List<MenuItem> itemsOf(String category) =>
      items.where((i) => i.category == category).toList();

  CategoryModel? categoryByName(String name) {
    for (final c in categories) {
      if (c.name == name) return c;
    }
    return null;
  }

  MenuItem? findById(String id) {
    for (final i in items) {
      if (i.id == id) return i;
    }
    return null;
  }

  MenuItem? findByName(String name) {
    for (final i in items) {
      if (i.name == name) return i;
    }
    return null;
  }
}
