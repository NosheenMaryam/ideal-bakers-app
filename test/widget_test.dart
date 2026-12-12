import 'package:flutter_test/flutter_test.dart';
import 'package:idealapp/models/menu_items.dart';
import 'package:idealapp/utils.dart';

// Simple tests that do not need Firebase. Run with: flutter test
void main() {
  test('Order steps change with order type', () {
    expect(statusSteps('Delivery')[2], 'Out for Delivery');
    expect(statusSteps('Pickup')[2], 'Ready for Pickup');
  });

  test('Order code is the first 6 letters in capitals', () {
    expect(orderCode('abcdef123456'), 'ABCDEF');
  });

  test('Finished statuses', () {
    expect(isFinishedStatus('Delivered'), true);
    expect(isFinishedStatus('Cancelled'), true);
    expect(isFinishedStatus('Placed'), false);
  });

  test('MenuItem slug, id and image path', () {
    const item = MenuItem('Fruit Cake (L)', 'Dry Cake', 450, 'piece', '');
    expect(item.slug, 'fruit_cake_l');
    expect(item.id, 'fruit_cake_l');
    expect(item.imagePath, 'assets/items/item_fruit_cake_l.jpg');
  });

  test('MenuItem from database map', () {
    final item = MenuItem.fromMap('abc', {
      'name': 'Pizza',
      'category': 'Pizza',
      'price': 1200,
      'available': false,
    });
    expect(item.id, 'abc');
    expect(item.price, 1200);
    expect(item.available, false);
  });
}
