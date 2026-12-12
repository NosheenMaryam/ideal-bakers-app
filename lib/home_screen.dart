import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:idealapp/models/menu_items.dart';

import 'app_drawer.dart';
import 'cart_screen.dart';
import 'categories_screen.dart';
import 'custom_cake_screen.dart';
import 'item_detail_screen.dart';
import 'item_image.dart';
import 'items_screen.dart';
import 'notifications_screen.dart';
import 'orders_screen.dart';
import 'profile_screen.dart';
import 'search_screen.dart';
import 'repositories/db_repository.dart';
import 'services/menu_catalog.dart';
import 'theme.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  // Popular items (client se poochh ke badal lena)
  static const List<String> _popularNames = [
    'BBQ Chicken Shawarma',
    'Chocolate Hazelnut Donuts',
    'Anda Shami Burger',
    'Black Forest Cake',
  ];

  void _open(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => page));
  }

  // Heading aur "See All"
  Widget _sectionHeader(String title, VoidCallback onSeeAll) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        TextButton(
          onPressed: onSeeAll,
          child: const Text(
            'See All',
            style: TextStyle(
              color: Color(0xFF800000),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  // Lal banner
  Widget _mainBanner(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFB71C1C), Color(0xFFE53935)],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Fresh Bakes\nHappy Moods',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Good food, good vibes!',
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 14),
                ElevatedButton(
                  onPressed: () => _open(context, const CategoriesScreen()),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF800000),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: const Text('Order Now →'),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          const Icon(Icons.cake, size: 90, color: Colors.white),
        ],
      ),
    );
  }

  // Chhota "Customize Your Cake" card
  Widget _cakeBanner(BuildContext context) {
    return InkWell(
      onTap: () => _open(context, const CustomCakeScreen()),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.ivory,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF800000)),
        ),
        child: Row(
          children: [
            const CircleAvatar(
              radius: 22,
              backgroundColor: Color(0xFFFFEB3B),
              child: Icon(Icons.cake_outlined, color: Color(0xFF800000)),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Customize Your Cake',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Send us your design and pre-order',
                    style: TextStyle(fontSize: 13, color: Colors.black54),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Color(0xFF800000)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final MenuCatalog catalog = Get.find<MenuCatalog>();

    // Obx: the screen updates by itself when the menu changes in the database
    return Obx(() {
      final List<CategoryModel> cats = catalog.categories.toList();
      List<MenuItem> popularItems = catalog.items
          .where((i) => i.popular || _popularNames.contains(i.name))
          .toList();
      if (popularItems.isEmpty) {
        popularItems = catalog.items.take(6).toList();
      }

      return Scaffold(
        backgroundColor: const Color(0xFFFFF8E1),
        drawer: const AppDrawer(),
        appBar: AppBar(
          backgroundColor: const Color(0xFFFFEB3B),
          elevation: 0,
          centerTitle: true,
          iconTheme: const IconThemeData(color: Color(0xFF800000)),
          title: const Text(
            'The Ideal Bakers',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontStyle: FontStyle.italic,
              color: Color(0xFF800000),
            ),
          ),
          actions: [
            const NotificationBell(),
            StreamBuilder<int>(
              stream: DbRepository.instance.cartCountStream(),
              builder: (context, snapshot) {
                final int count = snapshot.data ?? 0;
                return Stack(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.shopping_cart_outlined),
                      onPressed: () => _open(context, const CartScreen()),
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
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(64),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: TextField(
                readOnly: true,
                onTap: () => _open(context, const SearchScreen()),
                decoration: InputDecoration(
                  hintText: 'Search for your favorite treats...',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: AppColors.ivory,
                  contentPadding: EdgeInsets.zero,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _mainBanner(context),
              const SizedBox(height: 16),
              _cakeBanner(context),
              const SizedBox(height: 20),

              // Categories
              _sectionHeader(
                'Categories',
                () => _open(context, const CategoriesScreen()),
              ),
              SizedBox(
                height: 120,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: cats.length,
                  itemBuilder: (context, index) {
                    final String category = cats[index].name;
                    return GestureDetector(
                      onTap: () =>
                          _open(context, ItemsScreen(category: category)),
                      child: Container(
                        width: 84,
                        margin: const EdgeInsets.only(right: 10),
                        child: Column(
                          children: [
                            ClipOval(
                              child: CategoryImage(
                                category: cats[index],
                                width: 60,
                                height: 60,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              category,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),

              // Popular items
              _sectionHeader(
                'Popular Items',
                () => _open(context, const CategoriesScreen()),
              ),
              SizedBox(
                height: 190,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: popularItems.length,
                  itemBuilder: (context, index) {
                    final MenuItem item = popularItems[index];
                    return Container(
                      width: 160,
                      margin: const EdgeInsets.only(right: 12),
                      child: Card(
                        clipBehavior: Clip.antiAlias,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: InkWell(
                          onTap: () =>
                              _open(context, ItemDetailScreen(item: item)),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                height: 100,
                                width: double.infinity,
                                child: ItemImage(item: item),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(10),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      item.priceText,
                                      style: const TextStyle(
                                        color: Color(0xFF800000),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),

        // Bottom bar: Home, Menu, Orders, Profile
        bottomNavigationBar: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          child: BottomNavigationBar(
            currentIndex: 0,
            type: BottomNavigationBarType.fixed,
            backgroundColor: const Color(0xFFB71C1C),
            selectedItemColor: Colors.white,
            unselectedItemColor: Colors.white70,
            selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
            onTap: (index) {
              if (index == 1) {
                _open(context, const CategoriesScreen());
              } else if (index == 2) {
                _open(context, const OrdersScreen());
              } else if (index == 3) {
                _open(context, const ProfileScreen());
              }
            },
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
              BottomNavigationBarItem(
                icon: Icon(Icons.restaurant_menu),
                label: 'Menu',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.assignment_outlined),
                label: 'Orders',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person_outline),
                label: 'Profile',
              ),
            ],
          ),
        ),
      );
    });
  }
}
