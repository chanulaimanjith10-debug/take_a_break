
import 'package:material_ui/material_ui.dart';
import 'theme/app_theme.dart';
import 'views/home_screen.dart';

// Start application
void main() {
  runApp(const MyApp());
}

// Main application
class MyApp extends StatelessWidget {

  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {

    return MaterialApp(

      title: 'Take a Break',

      debugShowCheckedModeBanner: false,

      // Light and dark themes
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,

      // Open home screen
      home: const HomeScreen(),

    );
  }
}
