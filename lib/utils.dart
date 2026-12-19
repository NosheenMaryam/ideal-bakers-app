import 'package:flutter/material.dart';

// "13 Nov 2026, 3:48 PM"
String formatDate(String iso) {
  if (iso.isEmpty) return '-';
  try {
    final DateTime d = DateTime.parse(iso).toLocal();
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final int hour12 = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final String minute = d.minute.toString().padLeft(2, '0');
    final String ampm = d.hour >= 12 ? 'PM' : 'AM';
    return '${d.day} ${months[d.month - 1]} ${d.year}, $hour12:$minute $ampm';
  } catch (_) {
    return '-';
  }
}

// "13 Nov 2026"
String formatDateOnly(String iso) => formatDate(iso).split(',').first;

// Short order number shown to the customer, e.g. "K3F9QZ"
String orderCode(String id) {
  return id.length <= 6 ? id.toUpperCase() : id.substring(0, 6).toUpperCase();
}

// The 4 steps of an order (third name depends on Delivery / Pickup)
List<String> statusSteps(String orderType) => [
  'Placed',
  'Preparing',
  orderType == 'Delivery' ? 'Out for Delivery' : 'Ready for Pickup',
  'Delivered',
];

bool isFinishedStatus(String status) =>
    status == 'Delivered' || status == 'Cancelled';

Color statusColor(String status) {
  switch (status) {
    case 'Delivered':
    case 'Completed':
      return Colors.green;
    case 'Preparing':
    case 'Quoted':
      return Colors.orange;
    case 'Out for Delivery':
    case 'Ready for Pickup':
    case 'Ready':
    case 'Accepted':
      return Colors.blue;
    case 'Cancelled':
    case 'Declined':
    case 'Rejected':
      return Colors.red;
    default:
      return const Color(0xFF800000);
  }
}

// ---------- Estimated time ----------

// Smart estimate (in minutes) shown to the customer when the bakery has not
// answered yet. The bakery can still set its own time from the website.
// Delivery takes longer than pickup, more items take longer, and the meal
// rush hours (lunch / dinner) add a little.
int estimateMinutes({required String orderType, required int itemCount}) {
  int minutes = orderType == 'Delivery' ? 45 : 20;
  if (itemCount > 3) minutes += (itemCount - 3).clamp(0, 10).toInt() * 3;
  final int h = DateTime.now().hour;
  if ((h >= 12 && h < 15) || (h >= 19 && h < 22)) minutes += 10;
  return ((minutes + 4) ~/ 5) * 5; // round to 5 minutes
}

// "4:35 PM"
String formatClock(int millis) {
  final DateTime d = DateTime.fromMillisecondsSinceEpoch(millis);
  final int hour12 = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final String minute = d.minute.toString().padLeft(2, '0');
  return '$hour12:$minute ${d.hour >= 12 ? 'PM' : 'AM'}';
}

// Friendly line for the order status screen
String statusHeadline(String status, String orderType) {
  final bool delivery = orderType == 'Delivery';
  switch (status) {
    case 'Placed':
      return 'Order received. Waiting for the bakery to accept it.';
    case 'Preparing':
      return 'Your order is accepted and being prepared.';
    case 'Out for Delivery':
      return 'Your order is on the way!';
    case 'Ready for Pickup':
      return 'Your order is ready. Please collect it from the bakery.';
    case 'Delivered':
      return delivery ? 'Delivered. Enjoy!' : 'Picked up. Enjoy!';
    case 'Cancelled':
      return 'This order was cancelled.';
    default:
      return status;
  }
}
