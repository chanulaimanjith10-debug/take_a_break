import 'package:material_ui/material_ui.dart';
import 'theme/app_theme.dart';
import 'views/main_screen.dart';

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

      // Application name
      title: 'Take a Break',

      // Remove debug banner
      debugShowCheckedModeBanner: false,

      // Light and dark themes
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,

      // Open main screen
      home: const MainScreen(),

    );
  }
}
