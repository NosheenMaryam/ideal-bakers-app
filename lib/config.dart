// App settings in one place. Change these values when needed.
class AppConfig {
  // Delivery charge in Rs. (added only to "Delivery" orders, not "Pickup")
  static const int deliveryCharge = 150;

  // Bakery details (EDIT the phone number with your real one)
  static const String bakeryName = 'Ideal Bakers';
  static const String bakeryPhone = '0317-8130209';

  // Where the bakery is, for the order tracking map (OpenStreetMap, no key).
  // Open Google Maps -> long press the bakery -> copy the two numbers.
  // Leave 0 / 0 to hide the bakery pin on the map.
  // City used to find typed addresses (and as the map centre if not found)
  static const String city = 'Sahiwal';
  static const double cityLat = 30.6682;
  static const double cityLng = 73.1114;

  static const double bakeryLat = 0;
  static const double bakeryLng = 0;

  // Web push key (only needed for push notifications in Chrome).
  // Firebase Console -> Project settings -> Cloud Messaging -> Web Push
  // certificates -> Generate key pair -> paste the key here.
  // Leave it empty if you only test on an Android phone.
  static const String vapidKey = '';
}
