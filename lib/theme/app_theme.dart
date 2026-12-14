import 'package:material_ui/material_ui.dart';

class AppTheme {
  // Share the active theme with the application.
  static final mode = ValueNotifier<ThemeMode>(ThemeMode.system);

  static void applyMode(String savedMode) {
    if (savedMode == 'light') {
      mode.value = ThemeMode.light;
    } else if (savedMode == 'dark') {
      mode.value = ThemeMode.dark;
    } else {
      mode.value = ThemeMode.system;
    }
  }

  // Light mode colors.
  static const Color mainColor = Color(0xFF2E7D5B);
  static const Color lightColor = Color(0xFFE8F5E9);
  static const Color bgColor = Color(0xFFF5F8F6);
  static const Color textColor = Color(0xFF20352B);

  // Dark mode colors.
  static const Color darkMain = Color(0xFF81C9A3);
  static const Color darkBg = Color(0xFF121C17);
  static const Color darkCard = Color(0xFF20352B);
  static const Color darkText = Colors.white;

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: ColorScheme.fromSeed(
      seedColor: mainColor,
      brightness: Brightness.light,
    ),
    scaffoldBackgroundColor: bgColor,
    cardColor: Colors.white,
    appBarTheme: const AppBarTheme(
      backgroundColor: bgColor,
      foregroundColor: textColor,
      centerTitle: true,
      elevation: 0,
    ),
  );

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: ColorScheme.fromSeed(
      seedColor: darkMain,
      brightness: Brightness.dark,
    ),
    scaffoldBackgroundColor: darkBg,
    cardColor: darkCard,
    appBarTheme: const AppBarTheme(
      backgroundColor: darkBg,
      foregroundColor: darkText,
      centerTitle: true,
      elevation: 0,
    ),
  );
}