# Ideal Bakers: run steps

1. Open this folder in Android Studio (File -> Open).
2. Terminal in this folder:
       flutter clean
       flutter pub get
3. Firebase is already connected to project `idealapp-bf8ab` (lib/firebase_options.dart,
   android/app/google-services.json). Only if you change project:
       flutterfire configure --project=<your-project-id> --platforms=android,web
4. Follow "One-time setup in the Firebase console" in FIRESTORE_STRUCTURE.md
   (Email/Password, Firestore database, publish firestore.rules, make yourself admin).
5. Edit lib/config.dart: bakeryPhone (and deliveryCharge if you want).
6. Run:  flutter run -d chrome --web-port 5000   (or the green Run button)
