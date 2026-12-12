// One item of the menu (a cake, a burger...). It can come from the local
// list (lib/data/menu_data.dart) or from the Firestore "items" collection.
class MenuItem {
  final String name;
  final String category;
  final int price;
  final String unit; // piece, Kg, Pound ...
  final String description;
  final String imageUrl; // link of the picture (empty = use the asset picture)
  final bool available; // false = "sold out", cannot be ordered
  final bool popular; // true = shown in Popular Items on Home
  final String? _id;

  const MenuItem(
    this.name,
    this.category,
    this.price,
    this.unit,
    this.description, {
    this.imageUrl = '',
    this.available = true,
    this.popular = false,
    String? id,
  }) : _id = id;

  // Document id in Firestore (and id in the cart)
  String get id => _id ?? slug;

  // "Rs. 1100 / Kg"  or  "Rs. 220" for a single piece
  String get priceText => unit == 'piece' ? 'Rs. $price' : 'Rs. $price / $unit';

  // Name made safe for ids and file names: "Fruit Cake (L)" -> "fruit_cake_l"
  String get slug => name
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
      .replaceAll(RegExp(r'^_+|_+$'), '');

  // Photo path: "Fruit Cake (L)" -> assets/items/item_fruit_cake_l.jpg
  String get imagePath => 'assets/items/item_$slug.jpg';

  factory MenuItem.fromMap(String id, Map<String, dynamic> d) {
    return MenuItem(
      (d['name'] ?? '').toString(),
      (d['category'] ?? '').toString(),
      d['price'] is num ? (d['price'] as num).toInt() : 0,
      (d['unit'] ?? 'piece').toString(),
      (d['description'] ?? '').toString(),
      imageUrl: (d['imageUrl'] ?? '').toString(),
      available: d['available'] != false,
      popular: d['popular'] == true,
      id: id,
    );
  }

  Map<String, dynamic> toMap() => {
    'name': name,
    'category': category,
    'price': price,
    'unit': unit,
    'description': description,
    'imageUrl': imageUrl,
    'available': available,
    'popular': popular,
  };
}

// One category of the menu (Sweets, Burger...)
class CategoryModel {
  final String id;
  final String name;
  final String imageUrl; // empty = use the asset picture of this category
  final int order; // position on the screen (small number first)

  const CategoryModel({
    required this.id,
    required this.name,
    this.imageUrl = '',
    this.order = 0,
  });

  factory CategoryModel.fromMap(String id, Map<String, dynamic> d) {
    return CategoryModel(
      id: id,
      name: (d['name'] ?? '').toString(),
      imageUrl: (d['imageUrl'] ?? '').toString(),
      order: d['order'] is num ? (d['order'] as num).toInt() : 0,
    );
  }

  Map<String, dynamic> toMap() => {
    'name': name,
    'imageUrl': imageUrl,
    'order': order,
  };
}
