import 'package:get/get.dart';

import 'controllers/auth_controller.dart';
import 'controllers/notification_controller.dart';
import 'services/menu_catalog.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'home_screen.dart';
import 'onboarding.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    // If Firebase is not set up properly, show the reason instead of a white screen
    runApp(StartupErrorApp(error: e));
    return;
  }
  Get.put(MenuCatalog(), permanent: true); // the menu (live from Firestore)
  Get.put(AuthController(), permanent: true);
  Get.put(NotificationController(), permanent: true); // customer messages
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'The Ideal Bakers',
      theme: buildAppTheme(),
      home: const SplashScreen(),
    );
  }
}

class StartupErrorApp extends StatelessWidget {
  final Object error;

  const StartupErrorApp({super.key, required this.error});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Could not start the app.\n\nFirebase setup problem:\n$error',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    // After 3 seconds: logged in -> Home, otherwise -> Onboarding
    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;

      final bool loggedIn = Get.find<AuthController>().isLoggedIn;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) =>
              loggedIn ? const HomeScreen() : const OnboardingScreen(),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          color: Colors.yellow,
          image: DecorationImage(
            image: AssetImage('assets/splash_bg.png'),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Color(0xFFFFF176), // yellow shade blended with the image
              BlendMode.multiply,
            ),
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Image.asset('assets/logo.png', width: 200, fit: BoxFit.contain),
              const SizedBox(height: 20),
              const Text(
                'Ideal Bakers',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  fontStyle: FontStyle.italic,
                  color: Color(0xFF800000),
                  fontFamily: 'Pacifico',
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Freshness in Every Bite!',
                style: TextStyle(fontSize: 16, color: Colors.black),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
