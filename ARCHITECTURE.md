# App architecture (MVC + Repository)

    lib/
      models/         MODEL       data classes: MenuItem, CartItem, OrderModel, CakeRequest, AppNotification, UserModel
      screens (*.dart in lib/)  VIEW   what the user sees: home_screen, cart_screen, checkout_screen, login_screen ...
      controllers/    CONTROLLER  GetX controllers: AuthController (login/register/logout), NotificationController
      repositories/   REPOSITORY  ALL Firestore reads/writes live here: db_repository.dart
      services/       helpers: MenuCatalog (live menu), PushService (FCM), auth_helpers
      data/           the local menu (menu_data.dart)

Flow:  View (screen)  ->  Controller / Service  ->  Repository  ->  Firebase (Auth, Firestore, Messaging)

What is a Repository? A class that is the ONLY place that talks to the database. Screens never write
Firestore code. If the database changes (for example Firestore -> a REST API), only the repository changes.

Examples
- Cart screen calls `DbRepository.instance.addToCart(item, qty)`; it does not know about Firestore.
- Checkout calls `placeOrder(...)`; the repository checks prices, builds the order, saves it and clears the cart in one batch.
- AuthController (controller) uses Firebase Auth and calls the repository to save the profile.
