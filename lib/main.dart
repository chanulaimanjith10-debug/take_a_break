
import 'package:material_ui/material_ui.dart';
import 'theme/app_theme.dart';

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

// Home screen
class HomeScreen extends StatelessWidget {

  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      // Application title
      appBar: AppBar(
        title: const Text('Take a Break'),
      ),

      // Screen content
      body: const Center(
        child: Text(
          'Welcome to Take a Break!',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

    );
  }
}
