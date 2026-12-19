# What changed in this version (app)

- Menu: 7 real cakes (Fresh Cream Cake category, Rs. 1,800-2,000 per Pound) and a new "Cupcakes" category (Rs. 350). Photos in assets/items and assets/categories. Edit prices in lib/data/menu_data.dart or from the admin website.
- "View Cart" bar: disappears after 5 seconds, and is cleared when the cart opens (cart_screen.dart, item_detail_screen.dart).
- Sharper pictures: item_image.dart decodes at the real size, high filter quality, no flicker when quantity changes; cart rows keep their identity (cart_screen.dart).
- Custom cake: Pickup (with preferred time) or Delivery (with address). Statuses Ready / Out for Delivery are shown (custom_cake_screen.dart, cake_requests_screen.dart).
- Order tracking: friendly status line, estimated time (auto, the bakery can replace it) and a no-key OpenStreetMap map (order_tracking_screen.dart, order_map.dart). Set AppConfig.bakeryLat / bakeryLng in lib/config.dart to show the bakery pin.
- Checkout shows the estimated time. The order is saved with etaMinutes and etaAt (utils.dart estimateMinutes).
- Profile & Settings redesigned (profile_screen.dart).
- Notifications screen knows the new "stock" messages.
- New packages in pubspec.yaml: flutter_map, latlong2, http. Run `flutter pub get`.
