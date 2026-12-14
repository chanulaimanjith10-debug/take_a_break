import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import 'firebase_options.dart';
import 'services/database_service.dart';
import 'services/history_sync_service.dart';
import 'services/notification_service.dart';
import 'services/settings_sync_service.dart';
import 'services/routine_badge_sync_service.dart';
import 'theme/app_theme.dart';
import 'views/email_verification_screen.dart';
import 'views/login_screen.dart';
import 'views/main_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await DatabaseService.instance.database;
  await NotificationService.instance.initialize();

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final StreamSubscription<User?> authSubscription;

  Timer? historySyncTimer;
  User? currentUser;
  String? settingsUserId;

  int settingsRequest = 0;

  bool checkingAuth = true;
  bool loadingSettings = false;
  bool authError = false;

  @override
  void initState() {
    super.initState();

    // Listen for login, logout and email verification changes.
    authSubscription = FirebaseAuth.instance.userChanges().listen(
      updateUser,
      onError: (Object error) {
        if (!mounted) return;

        setState(() {
          checkingAuth = false;
          authError = true;
        });
      },
    );
  }

  // Restore settings before opening the signed-in user's Home screen.
  Future<void> updateUser(User? user) async {
    if (!mounted) return;

    String? userId;

    if (user != null && user.emailVerified) {
      userId = user.uid;
    }

    final accountChanged = settingsUserId != userId;

    setState(() {
      currentUser = user;
      checkingAuth = false;
      authError = false;

      if (accountChanged) {
        settingsUserId = userId;
        loadingSettings = userId != null;
      }
    });

    if (!accountChanged) return;

    final request = ++settingsRequest;
    AppTheme.applyMode('system');

    historySyncTimer?.cancel();
    if (userId == null) return;

    final historySync = HistorySyncService.instance.sync();
    final routineBadgeSync = RoutineBadgeSyncService.instance.sync();
    historySyncTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      unawaited(HistorySyncService.instance.sync());
      unawaited(RoutineBadgeSyncService.instance.sync());
      unawaited(SettingsSyncService.instance.syncSettings());
    });

    // Give Firestore time to restore settings before reading SQLite.
    final synced = await SettingsSyncService.instance.syncSettings().timeout(
      const Duration(seconds: 5),
      onTimeout: () => false,
    );

    if (!mounted || request != settingsRequest) return;

    if (!synced) {
      debugPrint('Using settings from this device.');
    }

    String savedMode = 'system';

    try {
      final settings = await DatabaseService.instance.getUserSettings();
      savedMode = settings['theme_mode'] as String;
    } catch (error) {
      debugPrint('Unable to load the saved theme: $error');
    }

    // Ignore this result if the account changed while loading settings.
    if (!mounted || request != settingsRequest) return;

    await Future.wait([historySync, routineBadgeSync])
        .timeout(const Duration(seconds: 5), onTimeout: () => <void>[]);
    if (!mounted || request != settingsRequest) return;

    AppTheme.applyMode(savedMode);

    setState(() {
      loadingSettings = false;
    });
  }

  @override
  void dispose() {
    historySyncTimer?.cancel();
    authSubscription.cancel();
    super.dispose();
  }

  Widget buildHome() {
    if (authError) {
      return const Scaffold(
        body: Center(child: Text('Unable to check login status.')),
      );
    }

    if (checkingAuth || loadingSettings) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final user = currentUser;

    if (user == null) {
      return const LoginScreen();
    }

    if (!user.emailVerified) {
      return const EmailVerificationScreen();
    }

    return MainScreen(key: ValueKey(user.uid));
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: AppTheme.mode,
      builder: (context, mode, child) {
        return MaterialApp(
          title: 'Take a Break',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: mode,
          home: buildHome(),
        );
      },
    );
  }
}
