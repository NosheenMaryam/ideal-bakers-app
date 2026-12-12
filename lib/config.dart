// App settings in one place. Change these values when needed.
class AppConfig {
  // Delivery charge in Rs. (added only to "Delivery" orders, not "Pickup")
  static const int deliveryCharge = 150;

  // Bakery details (EDIT the phone number with your real one)
  static const String bakeryName = 'Ideal Bakers';
  static const String bakeryPhone = '0317-8130209';

  // Web push key (only needed for push notifications in Chrome).
  // Firebase Console -> Project settings -> Cloud Messaging -> Web Push
  // certificates -> Generate key pair -> paste the key here.
  // Leave it empty if you only test on an Android phone.
  static const String vapidKey = '';
}
