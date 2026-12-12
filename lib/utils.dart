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
