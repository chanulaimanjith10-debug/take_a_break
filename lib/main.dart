import 'package:material_ui/material_ui.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';
import 'theme/app_theme.dart';
import 'views/login_screen.dart';
import 'views/main_screen.dart';

// Start application
void main() async {

  // Prepare Flutter
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Run application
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

      // Check user authentication
      home: StreamBuilder<User?>(

        stream: FirebaseAuth.instance.authStateChanges(),

        builder: (context, snapshot) {

          // Wait for authentication state
          if (snapshot.connectionState == ConnectionState.waiting) {

            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(),
              ),
            );

          } else if (snapshot.hasError) {

            return const Scaffold(
              body: Center(
                child: Text('Unable to check login status.'),
              ),
            );

          } else if (snapshot.hasData) {

            // User is already logged in
            return const MainScreen();

          } else {

            // User is not logged in
            return const LoginScreen();

          }
        },
      ),
    );
  }
}