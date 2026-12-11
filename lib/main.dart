import 'package:material_ui/material_ui.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';
import 'theme/app_theme.dart';
import 'views/login_screen.dart';
import 'views/main_screen.dart';
import 'views/email_verification_screen.dart';
import 'services/database_service.dart';
import 'services/notification_service.dart';

// Start application
void main() async {

  // Prepare Flutter
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialize SQLite database
  final db = await DatabaseService.instance.database;

  // Check database tables
  final tables = await db.rawQuery(
    "SELECT name FROM sqlite_master WHERE type = 'table'",
  );

  // Display database information
  debugPrint('SQLite database initialized successfully');

  for (final table in tables) {
    debugPrint('Table: ${table['name']}');
  }

  // Initialize notification service
  await NotificationService.instance.initialize();

  debugPrint('Notification service initialized successfully');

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

      // Check user authentication and email verification
      home: StreamBuilder<User?>(

        stream: FirebaseAuth.instance.userChanges(),

        builder: (context, snapshot) {

          // Wait for authentication state
          if (snapshot.connectionState ==
              ConnectionState.waiting) {

            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(),
              ),
            );

          } else if (snapshot.hasError) {

            return const Scaffold(
              body: Center(
                child: Text(
                  'Unable to check login status.',
                ),
              ),
            );

          } else if (snapshot.hasData) {

            // Get current logged-in user
            User user = snapshot.data!;

            // Check email verification status
            if (user.emailVerified == true) {

              // Open main screen for verified users
              return const MainScreen();

            } else {

              // Open email verification screen
              return const EmailVerificationScreen();

            }

          } else {

            // User is not logged in
            return const LoginScreen();

          }
        },
      ),
    );
  }
}