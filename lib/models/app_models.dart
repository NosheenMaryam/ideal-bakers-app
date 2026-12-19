import 'package:cloud_firestore/cloud_firestore.dart';

import 'menu_items.dart';

int _int(dynamic v) => v is num ? v.toInt() : 0;
String _str(dynamic v) => v?.toString() ?? '';

// Firestore time (server time) -> ISO text. Missing = now (just created).
String _time(dynamic v) {
  if (v is Timestamp) return v.toDate().toUtc().toIso8601String();
  if (v is String && v.isNotEmpty) return v;
  return DateTime.now().toUtc().toIso8601String();
}

// One line in the cart
class CartItem {
  final String id; // same as MenuItem.id
  final String name;
  final String category;
  final String unit;
  final String imageUrl;
  final int price;
  final int quantity;
  final int addedAt;

  const CartItem({
    required this.id,
    required this.name,
    required this.category,
    required this.unit,
    required this.imageUrl,
    required this.price,
    required this.quantity,
    required this.addedAt,
  });

  int get lineTotal => price * quantity;

  // Used to show the item photo and price text
  MenuItem get menuItem =>
      MenuItem(name, category, price, unit, '', imageUrl: imageUrl, id: id);

  factory CartItem.fromMap(String id, Map<String, dynamic> d) {
    return CartItem(
      id: id,
      name: _str(d['name']),
      category: _str(d['category']),
      unit: _str(d['unit']),
      imageUrl: _str(d['imageUrl']),
      price: _int(d['price']),
      quantity: _int(d['quantity']),
      addedAt: _int(d['addedAt']),
    );
  }
}

// One item inside a placed order
class OrderLine {
  final String itemId;
  final String name;
  final String category;
  final String unit;
  final String imageUrl;
  final int price;
  final int quantity;

  const OrderLine({
    required this.itemId,
    required this.name,
    required this.category,
    required this.unit,
    required this.imageUrl,
    required this.price,
    required this.quantity,
  });

  int get lineTotal => price * quantity;

  MenuItem get menuItem => MenuItem(
    name,
    category,
    price,
    unit,
    '',
    imageUrl: imageUrl,
    id: itemId.isEmpty ? null : itemId,
  );

  factory OrderLine.fromMap(Map<String, dynamic> d) {
    return OrderLine(
      itemId: _str(d['itemId']),
      name: _str(d['name']),
      category: _str(d['category']),
      unit: _str(d['unit']),
      imageUrl: _str(d['imageUrl']),
      price: _int(d['price']),
      quantity: _int(d['quantity']),
    );
  }
}

class OrderModel {
  final String id;
  final String status;
  final String orderType; // Delivery or Pickup
  final String address;
  final String phone;
  final String customerName;
  final String customerEmail;
  final int subtotal; // price of the items
  final int deliveryCharge;
  final int total; // subtotal + deliveryCharge
  final String createdAt; // ISO text
  final String paymentMethod; // Cash
  final String paymentStatus; // Unpaid / Paid
  final List<OrderLine> items;
  final int etaAt; // estimated time (ms since 1970), 0 = none
  final double lat; // delivery pin (0 = not shared)
  final double lng;
  final int etaMinutes;

  const OrderModel({
    required this.id,
    required this.status,
    required this.orderType,
    required this.address,
    required this.phone,
    required this.customerName,
    required this.customerEmail,
    required this.subtotal,
    required this.deliveryCharge,
    required this.total,
    required this.createdAt,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.items,
    this.etaAt = 0,
    this.etaMinutes = 0,
    this.lat = 0,
    this.lng = 0,
  });

  // "Black Forest Cake × 2, Puri × 1"
  String get summary =>
      items.map((i) => '${i.name} × ${i.quantity}').join(', ');

  factory OrderModel.fromMap(String id, Map<String, dynamic> d) {
    final List<dynamic> raw = (d['items'] as List<dynamic>?) ?? [];
    final int total = _int(d['total']);
    return OrderModel(
      id: id,
      status: _str(d['status']),
      orderType: _str(d['orderType']),
      address: _str(d['address']),
      phone: _str(d['phone']),
      customerName: _str(d['customerName']),
      customerEmail: _str(d['customerEmail']),
      subtotal: d.containsKey('subtotal') ? _int(d['subtotal']) : total,
      deliveryCharge: _int(d['deliveryCharge']),
      total: total,
      createdAt: _time(d['createdAt']),
      paymentMethod: _str(d['paymentMethod']),
      paymentStatus: _str(d['paymentStatus']),
      items: raw
          .map((e) => OrderLine.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList(),
      etaAt: _int(d['etaAt']),
      etaMinutes: _int(d['etaMinutes']),
      lat: double.tryParse('${d['lat']}') ?? 0,
      lng: double.tryParse('${d['lng']}') ?? 0,
    );
  }
}

class CakeRequest {
  final String id;
  final String name;
  final String phone;
  final String flavor;
  final String size;
  final String shape;
  final String message;
  final String details;
  final String imageBase64; // empty if no picture
  final String neededDate;
  final String createdAt;
  final String status;
  final int quotedPrice; // set by the bakery (0 = not set yet)
  final String adminNote; // note from the bakery
  final String fulfillment; // Pickup or Delivery
  final String pickupTime; // time the customer prefers, e.g. 5:30 PM
  final String address; // only for Delivery
  final String readyNote; // from the bakery, e.g. "Ready from 6 PM"

  const CakeRequest({
    required this.id,
    required this.name,
    required this.phone,
    required this.flavor,
    required this.size,
    required this.shape,
    required this.message,
    required this.details,
    required this.imageBase64,
    required this.neededDate,
    required this.createdAt,
    required this.status,
    required this.quotedPrice,
    required this.adminNote,
    this.fulfillment = 'Pickup',
    this.pickupTime = '',
    this.address = '',
    this.readyNote = '',
  });

  factory CakeRequest.fromMap(String id, Map<String, dynamic> d) {
    return CakeRequest(
      id: id,
      name: _str(d['name']),
      phone: _str(d['phone']),
      flavor: _str(d['flavor']),
      size: _str(d['size']),
      shape: _str(d['shape']),
      message: _str(d['message']),
      details: _str(d['details']),
      imageBase64: _str(d['imageBase64']),
      neededDate: _str(d['neededDate']),
      createdAt: _time(d['createdAt']),
      status: _str(d['status']),
      quotedPrice: _int(d['quotedPrice']),
      adminNote: _str(d['adminNote']),
      fulfillment: _str(d['fulfillment']).isEmpty
          ? 'Pickup'
          : _str(d['fulfillment']),
      pickupTime: _str(d['pickupTime']),
      address: _str(d['address']),
      readyNote: _str(d['readyNote']),
    );
  }
}

// One message for the customer (order status, cake price...)
class AppNotification {
  final String id;
  final String type; // order or cake
  final String refId; // order id or cake request id
  final String title;
  final String body;
  final bool read;
  final String createdAt;

  const AppNotification({
    required this.id,
    required this.type,
    required this.refId,
    required this.title,
    required this.body,
    required this.read,
    required this.createdAt,
  });

  factory AppNotification.fromMap(String id, Map<String, dynamic> d) {
    return AppNotification(
      id: id,
      type: _str(d['type']),
      refId: _str(d['refId']),
      title: _str(d['title']),
      body: _str(d['body']),
      read: d['read'] == true,
      createdAt: _time(d['createdAt']),
    );
  }
}
