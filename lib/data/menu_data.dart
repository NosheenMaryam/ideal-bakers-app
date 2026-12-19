import 'package:flutter/material.dart';
import 'package:idealapp/models/menu_items.dart';

// 13 categories (menu ke mutabiq)
// categories batati hai Home par kaunse tiles hon.
// Har item ke andar 'Sweets' likha hai. Wo batata hai ye item kis category ka hai.

const List<String> categories = [
  'Sweets',
  'Dry Cake',
  'Rusk + Bread',
  'Butter Biscuits',
  'Fresh Cream Cake',
  'Cupcakes',
  'Ice Cream and Coffee',
  'Shawarma',
  'Burger',
  'Doodh',
  'Donuts',
  'Halwa',
  'Jalebi',
  'Halwa Puri',
];

/// Har category ki photo ka path
const Map<String, String> categoryImages = {
  'Sweets': 'assets/categories/sweets.png',
  'Dry Cake': 'assets/categories/drycake.png',
  'Rusk + Bread': 'assets/categories/rusk-bread.png',
  'Butter Biscuits': 'assets/categories/butter-biscuit.png',
  'Fresh Cream Cake': 'assets/categories/fresh-cream-cake.png',
  'Cupcakes': 'assets/categories/cupcakes.png',
  'Ice Cream and Coffee': 'assets/categories/icecream-and-coffee.png',
  'Shawarma': 'assets/categories/shawarma.png',
  'Burger': 'assets/categories/burger.png',
  'Doodh': 'assets/categories/milk.png',
  'Donuts': 'assets/categories/donut.png',
  'Halwa': 'assets/categories/halwa.png',
  'Jalebi': 'assets/categories/jalebi.png',
  'Halwa Puri': 'assets/categories/halwa-puri.png',
};

// The local menu: shown until the menu is uploaded to Firestore
// (Profile -> "Admin: upload menu to database"). 39 items.
const List<MenuItem> menuItems = [
  // Sweets
  MenuItem(
    'Mix Sweet',
    'Sweets',
    1100,
    'Kg',
    'A mix of our traditional sweets.',
  ),
  MenuItem('Moti Chor Ladu', 'Sweets', 1200, 'Kg', 'Classic moti choor ladu.'),
  MenuItem('Rasmalai Cup', 'Sweets', 230, 'piece', 'Rasmalai served in a cup.'),

  // Dry Cake
  MenuItem('Almond Cake', 'Dry Cake', 750, 'Pound', 'Dry cake with almonds.'),
  MenuItem('Fruit Cake (L)', 'Dry Cake', 450, 'piece', 'Large fruit cake.'),

  // Rusk + Bread
  MenuItem(
    'Almond Rusk Packet',
    'Rusk + Bread',
    220,
    'piece',
    'Rusk with almonds.',
  ),
  MenuItem(
    'Milky Bread (L)',
    'Rusk + Bread',
    190,
    'piece',
    'Large milky bread.',
  ),
  MenuItem('Sheermal', 'Rusk + Bread', 100, 'piece', 'Traditional sheermal.'),

  // Butter Biscuits
  MenuItem(
    'Special Butter Biscuit',
    'Butter Biscuits',
    1700,
    'Kg',
    'Our special butter biscuits.',
  ),
  MenuItem(
    'Soft Cake Slice',
    'Butter Biscuits',
    1200,
    'Kg',
    'Soft cake slices.',
  ),

  // Fresh Cream Cake
  MenuItem(
    'Black Forest Cake',
    'Fresh Cream Cake',
    600,
    'Pound',
    'Fresh cream black forest cake.',
  ),
  MenuItem(
    'Vanilla Pastry',
    'Fresh Cream Cake',
    110,
    'piece',
    'Fresh cream vanilla pastry.',
  ),
  MenuItem(
    'Molten Lava Cake',
    'Fresh Cream Cake',
    280,
    'piece',
    'Warm chocolate cake with a soft centre.',
  ),

  MenuItem(
    'Lotus Biscoff Cake',
    'Fresh Cream Cake',
    2000,
    'Pound',
    'Caramel biscoff cake with crushed biscuit sides. Price per 1 Pound.',
    popular: true,
  ),
  MenuItem(
    'Oreo Chocolate Cake',
    'Fresh Cream Cake',
    1900,
    'Pound',
    'Chocolate cake topped with Oreo cookies and cream. Price per 1 Pound.',
    popular: true,
  ),
  MenuItem(
    'Chocolate Nut Fudge Cake',
    'Fresh Cream Cake',
    2000,
    'Pound',
    'Rich chocolate fudge cake with crunchy nuts. Price per 1 Pound.',
    popular: false,
  ),
  MenuItem(
    'Chocolate Truffle Cake',
    'Fresh Cream Cake',
    1900,
    'Pound',
    'Soft cocoa truffle cake with chocolate cream. Price per 1 Pound.',
    popular: false,
  ),
  MenuItem(
    'Chocolate Wave Cake',
    'Fresh Cream Cake',
    1800,
    'Pound',
    'Chocolate cream cake with a wavy chocolate top. Price per 1 Pound.',
    popular: false,
  ),
  MenuItem(
    'Chocolate Ganache Cake',
    'Fresh Cream Cake',
    1800,
    'Pound',
    'Chocolate cream cake with a smooth ganache top. Price per 1 Pound.',
    popular: false,
  ),
  MenuItem(
    'Dark Chocolate Glaze Cake',
    'Fresh Cream Cake',
    2000,
    'Pound',
    'Dark chocolate glazed cake. Price per 1 Pound.',
    popular: false,
  ),

  // Cupcakes
  MenuItem(
    'Chocolate Cupcake',
    'Cupcakes',
    350,
    'piece',
    'Chocolate cupcake with chocolate cream and drizzle.',
    popular: true,
  ),

  // Ice Cream and Coffee
  MenuItem(
    'Cold Coffee',
    'Ice Cream and Coffee',
    350,
    'piece',
    'Chilled cold coffee.',
  ),
  MenuItem(
    'Oreo Ice Cream Shake',
    'Ice Cream and Coffee',
    350,
    'piece',
    'Ice cream shake with Oreo.',
  ),
  MenuItem(
    'Regular Cone',
    'Ice Cream and Coffee',
    90,
    'piece',
    'Classic ice cream, cone or cup.',
  ),
  MenuItem(
    'Ice Cream Box (S)',
    'Ice Cream and Coffee',
    300,
    'piece',
    'Small ice cream box.',
  ),

  // Shawarma
  MenuItem(
    'BBQ Chicken Shawarma',
    'Shawarma',
    220,
    'piece',
    'Shawarma with BBQ chicken.',
  ),
  MenuItem(
    'Zinger Paratha Roll',
    'Shawarma',
    300,
    'piece',
    'Zinger filling in a paratha roll.',
  ),
  MenuItem(
    'Malai Boti Wrapster',
    'Shawarma',
    270,
    'piece',
    'Malai boti wrapster.',
  ),

  // Burger
  MenuItem(
    'Anda Shami Burger',
    'Burger',
    190,
    'piece',
    'Shami burger with egg.',
  ),
  MenuItem(
    'Lapeta Cheese Burger',
    'Burger',
    290,
    'piece',
    'Lapeta burger with cheese.',
  ),

  // Doodh
  MenuItem('Doodh Bottle', 'Doodh', 130, 'piece', 'Milk in a bottle.'),

  // Donuts
  MenuItem(
    'Chocolate Hazelnut Donuts',
    'Donuts',
    350,
    '6 pcs',
    'Pack of 6 chocolate hazelnut donuts.',
  ),

  // Halwa
  MenuItem('Gajar Halwa', 'Halwa', 1400, 'Kg', 'Traditional carrot halwa.'),
  MenuItem('Daal Halwa', 'Halwa', 1400, 'Kg', 'Traditional daal halwa.'),

  // Jalebi
  MenuItem('Grato Jalebi', 'Jalebi', 1600, 'Kg', 'Jalebi, sold per Kg.'),
  MenuItem('Sugar Free Jalebi', 'Jalebi', 2000, 'Kg', 'Sugar free jalebi.'),

  // Halwa Puri (sirf Friday, Saturday, Sunday)
  MenuItem(
    'Halwa Puri Platter',
    'Halwa Puri',
    250,
    'piece',
    '2 Puri, Channay, Alu Bhujia, Halwa, Achar, Meetha Pura. Available Fri, Sat, Sun only.',
  ),
  MenuItem('Puri', 'Halwa Puri', 100, 'piece', 'Available Fri, Sat, Sun only.'),
  MenuItem(
    'Lassi',
    'Halwa Puri',
    150,
    'piece',
    'Available Fri, Sat, Sun only.',
  ),
];
