import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

import '../config.dart';
import '../utils.dart';
import '../data/menu_data.dart' as local;
import '../models/app_models.dart';
import '../models/menu_items.dart';
import '../services/menu_catalog.dart';

// REPOSITORY: all Firestore work is here, so the screens and controllers
// stay clean. Controllers/screens ask the repository; only the repository
// talks to Firestore.
//
// Collections (see FIRESTORE_STRUCTURE.md):
//   users/{uid}                 profile
//   users/{uid}/cart/{itemId}   cart of that user
//   orders/{orderId}            all orders (userId = owner)
//   cake_requests/{requestId}   custom cake requests (userId = owner)
//   categories/{id}, items/{id} the menu (anyone can read, admin can write)
//   admins/{uid}                documents of the bakery staff
class DbRepository {
  DbRepository._();

  static final DbRepository instance = DbRepository._();

  FirebaseFirestore get _fs => FirebaseFirestore.instance;

  String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  String get _requireUid {
    final String? id = _uid;
    if (id == null) throw Exception('Please login again.');
    return id;
  }

  String _now() => DateTime.now().toUtc().toIso8601String();

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _fs.collection('users').doc(uid);

  CollectionReference<Map<String, dynamic>> _cartCol(String uid) =>
      _userDoc(uid).collection('cart');

  // ---------------- PROFILE ----------------

  Future<void> createUserProfile({
    required String uid,
    required String name,
    required String email,
  }) {
    return _userDoc(uid).set({
      'name': name,
      'email': email,
      'phone': '',
      'address': '',
      'createdAt': _now(),
    }, SetOptions(merge: true));
  }

  Stream<Map<String, dynamic>> profileStream() {
    final String? uid = _uid;
    if (uid == null) return Stream.value(<String, dynamic>{});
    return _userDoc(uid)
        .snapshots()
        .map((snap) => snap.data() ?? <String, dynamic>{});
  }

  Future<Map<String, dynamic>> getProfile() async {
    final String? uid = _uid;
    if (uid == null) return <String, dynamic>{};
    final snap = await _userDoc(uid).get();
    return snap.data() ?? <String, dynamic>{};
  }

  Future<void> updateProfile({String? name, String? phone, String? address}) {
    final String uid = _requireUid;
    final Map<String, dynamic> data = {};
    if (name != null) data['name'] = name;
    if (phone != null) data['phone'] = phone;
    if (address != null) data['address'] = address;
    return _userDoc(uid).set(data, SetOptions(merge: true));
  }

  // true if this user is bakery staff (has a document in "admins")
  Future<bool> isAdmin() async {
    final String? uid = _uid;
    if (uid == null) return false;
    try {
      final snap = await _fs.collection('admins').doc(uid).get();
      return snap.exists;
    } catch (_) {
      return false;
    }
  }

  // ---------------- CART ----------------

  Stream<List<CartItem>> cartStream() {
    final String? uid = _uid;
    if (uid == null) return Stream.value(<CartItem>[]);
    return _cartCol(uid).snapshots().map((snap) {
      final List<CartItem> list = snap.docs
          .map((d) => CartItem.fromMap(d.id, d.data()))
          .toList();
      list.sort((a, b) => a.addedAt.compareTo(b.addedAt));
      return list;
    });
  }

  // Total number of pieces in the cart (for the red badge)
  Stream<int> cartCountStream() {
    return cartStream().map(
      (items) => items.fold<int>(0, (sum, i) => sum + i.quantity),
    );
  }

  // Add to cart. If the item is already there, increase its quantity.
  Future<void> addToCart(MenuItem item, int qty) async {
    if (!item.available) {
      throw Exception('${item.name} is currently unavailable.');
    }
    final String uid = _requireUid;
    final ref = _cartCol(uid).doc(item.id);

    await _fs.runTransaction((tx) async {
      final snap = await tx.get(ref);
      if (snap.exists) {
        final int current = (snap.data()?['quantity'] as num?)?.toInt() ?? 0;
        tx.update(ref, {'quantity': current + qty, 'price': item.price});
      } else {
        tx.set(ref, {
          'name': item.name,
          'category': item.category,
          'unit': item.unit,
          'imageUrl': item.imageUrl,
          'price': item.price,
          'quantity': qty,
          'addedAt': DateTime.now().millisecondsSinceEpoch,
        });
      }
    });
  }

  // Change quantity. 0 or less removes the item.
  Future<void> setQuantity(String itemId, int qty) async {
    final String uid = _requireUid;
    if (qty <= 0) {
      await _cartCol(uid).doc(itemId).delete();
    } else {
      await _cartCol(uid).doc(itemId).update({'quantity': qty});
    }
  }

  Future<void> removeFromCart(String itemId) {
    return _cartCol(_requireUid).doc(itemId).delete();
  }

  Future<void> clearCart() async {
    final String uid = _requireUid;
    final snap = await _cartCol(uid).get();
    final batch = _fs.batch();
    for (final doc in snap.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  // ---------------- ORDERS ----------------

  // Saves the order and empties the cart in ONE step (both happen or none).
  // The price is checked again against the menu in the database, and sold
  // out items are refused. Returns the new order id.
  Future<String> placeOrder({
    required String orderType,
    required String address,
    required String phone,
    double? lat,
    double? lng,
  }) async {
    final String uid = _requireUid;
    final cartSnap = await _cartCol(uid).get();
    if (cartSnap.docs.isEmpty) throw Exception('Your cart is empty.');

    final List<Map<String, dynamic>> lines = [];
    int subtotal = 0;

    for (final doc in cartSnap.docs) {
      final CartItem c = CartItem.fromMap(doc.id, doc.data());
      int price = c.price;
      String imageUrl = c.imageUrl;

      // Look at the current menu item (price may have changed)
      final live = await _fs.collection('items').doc(c.id).get();
      if (live.exists) {
        final Map<String, dynamic> d = live.data() ?? {};
        if (d['available'] == false) {
          throw Exception(
            '"${c.name}" is currently unavailable. Please remove it from your cart.',
          );
        }
        if (d['price'] is num) price = (d['price'] as num).toInt();
        if ((d['imageUrl'] ?? '').toString().isNotEmpty) {
          imageUrl = d['imageUrl'].toString();
        }
      }

      subtotal += price * c.quantity;
      lines.add({
        'itemId': c.id,
        'name': c.name,
        'category': c.category,
        'unit': c.unit,
        'imageUrl': imageUrl,
        'price': price,
        'quantity': c.quantity,
      });
    }

    final int delivery = orderType == 'Delivery' ? AppConfig.deliveryCharge : 0;

    // Automatic estimate, so the customer gets a time even when nobody at the
    // bakery is online yet. The bakery can replace it from the website.
    final int itemCount = lines.fold<int>(
      0,
      (s, l) => s + (l['quantity'] as int),
    );
    final int etaMinutes = estimateMinutes(
      orderType: orderType,
      itemCount: itemCount,
    );
    final int etaAt = DateTime.now().millisecondsSinceEpoch + etaMinutes * 60000;
    final String etaWord = orderType == 'Delivery'
        ? 'delivered in about $etaMinutes min'
        : 'ready for pickup in about $etaMinutes min';
    final User? user = FirebaseAuth.instance.currentUser;

    final orderRef = _fs.collection('orders').doc();
    final batch = _fs.batch();

    batch.set(orderRef, {
      'userId': uid,
      'customerName': user?.displayName ?? '',
      'customerEmail': user?.email ?? '',
      'items': lines,
      'subtotal': subtotal,
      'deliveryCharge': delivery,
      'total': subtotal + delivery,
      'orderType': orderType,
      'address': address,
      'phone': phone,
      'paymentMethod': 'Cash',
      'paymentStatus': 'Unpaid',
      'status': 'Placed',
      'etaMinutes': etaMinutes,
      'etaAt': etaAt,
      if (lat != null && lng != null) 'lat': lat,
      if (lat != null && lng != null) 'lng': lng,
      'createdAt': FieldValue.serverTimestamp(),
    });
    for (final doc in cartSnap.docs) {
      batch.delete(doc.reference);
    }
    // "Order received" message for the customer (the bakery sends the next ones)
    batch.set(_fs.collection('notifications').doc(), {
      'userId': uid,
      'type': 'order',
      'refId': orderRef.id,
      'title': 'Order received',
      'body':
          'We received your order #${orderCode(orderRef.id)} (Rs. ${subtotal + delivery}). It will be $etaWord. The bakery will confirm shortly.',
      'read': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
    await batch.commit();
    return orderRef.id;
  }

  // All orders of the logged in user (newest first).
  // We sort here in the app, so no extra Firestore index is needed.
  Stream<List<OrderModel>> ordersStream() {
    final String? uid = _uid;
    if (uid == null) return Stream.value(<OrderModel>[]);
    return _fs
        .collection('orders')
        .where('userId', isEqualTo: uid)
        .snapshots()
        .map((snap) {
          final List<OrderModel> list = snap.docs
              .map((d) => OrderModel.fromMap(d.id, d.data()))
              .toList();
          list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return list;
        });
  }

  // One order, live (status changes appear without refreshing)
  Stream<OrderModel?> orderStream(String orderId) {
    return _fs.collection('orders').doc(orderId).snapshots().map((snap) {
      final Map<String, dynamic>? d = snap.data();
      return d == null ? null : OrderModel.fromMap(snap.id, d);
    });
  }

  // The customer can only cancel, and only while the order is "Placed".
  // All other status changes are made by the bakery (admin website).
  Future<void> cancelOrder(String orderId) {
    return _fs.collection('orders').doc(orderId).update({
      'status': 'Cancelled',
    });
  }

  // Put the items of an old order back in the cart (today's menu price).
  // Returns the names of items that could not be added (sold out).
  Future<List<String>> reorder(OrderModel order) async {
    final MenuCatalog catalog = Get.find<MenuCatalog>();
    final List<String> skipped = [];

    for (final line in order.items) {
      MenuItem item = line.menuItem;
      final MenuItem? current =
          (line.itemId.isNotEmpty ? catalog.findById(line.itemId) : null) ??
          catalog.findByName(line.name);
      if (current != null) item = current;

      if (!item.available) {
        skipped.add(line.name);
        continue;
      }
      await addToCart(item, line.quantity);
    }
    return skipped;
  }

  // ---------------- CAKE REQUESTS ----------------

  Future<void> addCakeRequest({
    required String name,
    required String phone,
    required String flavor,
    required String size,
    required String shape,
    required String message,
    required String details,
    required String imageBase64,
    required String neededDate,
    String fulfillment = 'Pickup',
    String pickupTime = '',
    String address = '',
  }) async {
    await _fs.collection('cake_requests').add({
      'userId': _requireUid,
      'name': name,
      'phone': phone,
      'flavor': flavor,
      'size': size,
      'shape': shape,
      'message': message,
      'details': details,
      'imageBase64': imageBase64,
      'neededDate': neededDate,
      'fulfillment': fulfillment,
      'pickupTime': pickupTime,
      'address': address,
      'readyNote': '',
      'status': 'Pending',
      'quotedPrice': 0,
      'adminNote': '',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<CakeRequest>> cakeRequestsStream() {
    final String? uid = _uid;
    if (uid == null) return Stream.value(<CakeRequest>[]);
    return _fs
        .collection('cake_requests')
        .where('userId', isEqualTo: uid)
        .snapshots()
        .map((snap) {
          final List<CakeRequest> list = snap.docs
              .map((d) => CakeRequest.fromMap(d.id, d.data()))
              .toList();
          list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return list;
        });
  }

  // Customer actions: Pending -> Cancelled, Quoted -> Accepted / Declined
  Future<void> updateCakeRequestStatus(String id, String status) {
    return _fs.collection('cake_requests').doc(id).update({'status': status});
  }

  // ---------------- NOTIFICATIONS ----------------

  Future<void> markNotificationRead(String id) {
    return _fs.collection('notifications').doc(id).update({'read': true});
  }

  Future<void> markAllNotificationsRead(List<AppNotification> items) async {
    final batch = _fs.batch();
    for (final n in items.where((n) => !n.read)) {
      batch.update(_fs.collection('notifications').doc(n.id), {'read': true});
    }
    await batch.commit();
  }

  Future<void> deleteNotification(String id) {
    return _fs.collection('notifications').doc(id).delete();
  }

  // Phone push: remember / forget the device token of this user.
  // The website server reads these tokens to send the push message.
  Future<void> saveFcmToken(String token) {
    return _userDoc(_requireUid).set({
      'fcmTokens': FieldValue.arrayUnion([token]),
    }, SetOptions(merge: true));
  }

  Future<void> removeFcmToken(String token) {
    return _userDoc(_requireUid).set({
      'fcmTokens': FieldValue.arrayRemove([token]),
    }, SetOptions(merge: true));
  }

  // ---------------- MENU (admin only) ----------------

  // Copies the local menu (lib/data/menu_data.dart) to Firestore.
  // Only works for admins. Safe to run again (it overwrites the same docs).
  Future<int> uploadLocalMenu() async {
    final batch = _fs.batch();

    for (int n = 0; n < local.categories.length; n++) {
      final String name = local.categories[n];
      final MenuItem helper = MenuItem(name, name, 0, 'piece', '');
      batch.set(
        _fs.collection('categories').doc(helper.slug),
        CategoryModel(id: helper.slug, name: name, order: n).toMap(),
      );
    }
    for (final item in local.menuItems) {
      batch.set(_fs.collection('items').doc(item.id), item.toMap());
    }
    await batch.commit();
    return local.menuItems.length;
  }
}
