import 'package:flutter/material.dart';

class AppColors {
  static const Color maroon = Color(0xFF800000);
  static const Color red = Color(0xFFB71C1C);
  static const Color yellow = Color(0xFFFFEB3B);
  static const Color cream = Color(0xFFFFF8E1); // screen background
  static const Color ivory = Color(
    0xFFFFFCF2,
  ); // cards, drawer, dialogs (warm, not pure white)
  static const Color gold = Color(0xFFC9A24B); // accent
  static const Color line = Color(0xFFEFDDA8); // soft borders and dividers
  static const Color wine = Color(0xFF4A0A12); // dark brand color (snack bars)
}

// ONE theme for the whole app. Change the colors above or the settings
// below and every screen follows. (Screens only need their own color when
// they want something special.)
ThemeData buildAppTheme() {
  final ColorScheme scheme = ColorScheme.fromSeed(
    seedColor: AppColors.maroon,
    primary: AppColors.maroon,
    surface: AppColors.ivory,
  );

  final RoundedRectangleBorder cardShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(16),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.cream,

    // Top bar
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.yellow,
      foregroundColor: AppColors.maroon,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      iconTheme: IconThemeData(color: AppColors.maroon),
      titleTextStyle: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: AppColors.maroon,
      ),
    ),

    // Cards: warm ivory with a soft maroon shadow (not plain white)
    cardTheme: CardThemeData(
      color: AppColors.ivory,
      surfaceTintColor: Colors.transparent,
      shadowColor: const Color(0x33800000),
      elevation: 1.5,
      shape: cardShape,
    ),

    // Side menu, popups and bottom sheets
    drawerTheme: const DrawerThemeData(
      backgroundColor: AppColors.ivory,
      surfaceTintColor: Colors.transparent,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.ivory,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.ivory,
      surfaceTintColor: Colors.transparent,
    ),

    // Buttons
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.maroon,
        foregroundColor: Colors.white,
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.maroon,
        side: const BorderSide(color: AppColors.gold),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: AppColors.maroon),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.maroon,
      foregroundColor: Colors.white,
    ),

    // Chips (Delivery / Pickup, filters, cake options)
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.ivory,
      selectedColor: AppColors.yellow,
      side: const BorderSide(color: AppColors.line),
      labelStyle: const TextStyle(color: Colors.black87),
    ),

    dividerTheme: const DividerThemeData(color: AppColors.line, space: 24),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.maroon,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.wine,
      contentTextStyle: const TextStyle(color: Colors.white),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}

// Small message at the bottom of the screen
void showMsg(BuildContext context, String text) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(SnackBar(content: Text(text)));
}
