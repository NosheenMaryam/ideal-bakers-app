import 'package:flutter/material.dart';

import 'login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller =
      PageController(); //to control the flow of onboarding
  int _currentPage = 0;

  // Slides ka data (sahi order mein)
  final List<Map<String, String>> _pages = [
    {
      'image': 'assets/onboarding_3.png',
      'title': 'Browse Our Full Menu',
      'subtitle':
          'Cakes, sweets, shawarma, ice cream and more, all in one place.',
    },
    {
      'image': 'assets/onboarding_2.png',
      'title': 'Delivery or Pickup',
      'subtitle': 'Choose what suits you and order in a few taps.',
    },
    {
      'image': 'assets/onboarding_1.png',
      'title': 'Track Your Order',
      'subtitle': 'See every step from preparing to delivered.',
    },
  ];

  @override
  void dispose() {
    // flutter automatically calls it when i call gotohome
    _controller.dispose();
    super.dispose();
  }

  void _goToHome() {
    // to get started
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isLast = _currentPage == _pages.length - 1;

    return Scaffold(
      backgroundColor: const Color(0xFFFFEFB0), // image ke yellow jaisa
      body: SafeArea(
        // phone pe status bar mei na ghusse
        child: Column(
          children: [
            // Skip button
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _goToHome,
                child: const Text(
                  'Skip',
                  style: TextStyle(color: Color(0xFF800000), fontSize: 16),
                ),
              ),
            ),

            // Slides
            Expanded(
              child: PageView.builder(
                //ui bne ga to move horizontally
                controller: _controller,
                itemCount: _pages.length, //count page no
                //update page no
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },

                //jo builder item builder ko call kr raha tha usko context diya gaya
                itemBuilder: (context, index) {
                  final page = _pages[index]; //index k hisaab se page khule ga (list mei se b 0,1,2 kr k call ho ga)
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                    ), //dono side pe 24 pixels ki padding
                    child: Column(
                      children: [
                        Expanded(
                          child: Center(
                            child: ClipRRect(
                              // image ki border ko round krta hai
                              borderRadius: BorderRadius.circular(
                                24,
                              ), //clipreact ka hi attributte hai
                              child: Image.asset(page['image']!), //page['image'] current page ke map se image ka path leta hai.   ! Dart ko batata hai ke is value ko null nahi samjho
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          page['title']!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF800000),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          page['subtitle']!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  );
                },
              ),
            ),

            // Dots
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_pages.length, (index) {
                //dots ki list bnata hai no of pages k acc
                final bool active = _currentPage == index; //agr curent page aur dot ka index same hai toh active kr do
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: active
                      ? 24
                      : 8, // active dot ki width 24 aur baki ki 8
                  height: 8,
                  decoration: BoxDecoration(
                    color: active
                        ? const Color(0xFF800000)
                        : const Color(0x66800000),
                    borderRadius: BorderRadius.circular(4),
                  ),
                );
              }),
            ),

            // Next / Get Started button
            Padding(
              padding: const EdgeInsets.all(24),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    if (isLast) {
                      _goToHome();
                    } else {
                      _controller.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF800000),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    isLast ? 'Get Started' : 'Next',
                    style: const TextStyle(fontSize: 18, color: Colors.white),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
