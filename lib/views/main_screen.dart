import 'package:material_ui/material_ui.dart';

import '../services/database_service.dart';
import 'history_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'progress_screen.dart';
import 'routines_screen.dart';
import 'settings_screen.dart';
import 'timer_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selectedIndex = 0;

  // Share the countdown with the Home screen.
  final remainingTime = ValueNotifier<int>(45 * 60);
  final timerRunning = ValueNotifier<bool>(false);

  final timerKey = GlobalKey<TimerScreenState>();
  final historyKey = GlobalKey<HistoryScreenState>();

  int? savedBreakInterval;
  int? pendingBreakInterval;

  late final List<Widget> screens;

  final titles = [
    'Take a Break',
    'Timer',
    'Routines',
    'History',
    'Progress',
  ];

  @override
  void initState() {
    super.initState();

    screens = [
      HomeScreen(
        remainingTime: remainingTime,
        timerRunning: timerRunning,
        onStartTimer: startTimerFromHome,
      ),
      TimerScreen(
        key: timerKey,
        remainingTime: remainingTime,
        timerRunning: timerRunning,
      ),
      const RoutinesScreen(),
      HistoryScreen(key: historyKey),
      const ProgressScreen(),
    ];

    // Load the setting after the Timer screen is ready.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        loadBreakInterval();
      }
    });
  }

  // Read the saved interval from SQLite.
  Future<void> loadBreakInterval() async {
    try {
      final settings = await DatabaseService.instance.getUserSettings();

      if (!mounted) return;

      final minutes = settings['break_interval'];

      if (minutes is int && minutes > 0 && minutes != savedBreakInterval) {
        savedBreakInterval = minutes;
        pendingBreakInterval = minutes;
      }

      await applySavedBreakInterval();
    } catch (error) {
      debugPrint('Unable to load the break interval: $error');
    }
  }

  // Wait until the timer is ready for a new interval.
  Future<void> applySavedBreakInterval() async {
    final minutes = pendingBreakInterval;
    final timerState = timerKey.currentState;

    if (minutes == null || timerState == null) return;
    if (timerState.isRunning || timerState.isProcessing) return;

    final fullDuration = timerState.selectedMinutes * 60;
    final secondsLeft = timerState.remainingSeconds;

    // Keep the remaining time when the timer is paused.
    if (secondsLeft > 0 && secondsLeft < fullDuration) return;

    if (!timerState.intervals.contains(minutes)) {
      timerState.intervals.add(minutes);
      timerState.intervals.sort();
    }

    pendingBreakInterval = null;

    if (timerState.selectedMinutes != minutes) {
      await timerState.selectInterval(minutes);
    }
  }

  Future<void> changeScreen(int index) async {
    setState(() {
      selectedIndex = index;
    });

    if (index == 1) {
      await applySavedBreakInterval();
    } else if (index == 3) {
      historyKey.currentState?.loadBreakLogs();
    }
  }

  // Open and start the Timer from the Home screen.
  Future<void> startTimerFromHome() async {
    await changeScreen(1);

    if (!mounted) return;

    final timerState = timerKey.currentState;

    if (timerState != null && !timerState.isRunning) {
      await timerState.startTimer();
    }
  }

  void openProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ProfileScreen()),
    );
  }

  // Reload the saved interval after closing Settings.
  Future<void> openSettings() async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => const SettingsScreen()),
    );

    if (mounted) {
      await loadBreakInterval();
    }
  }

  @override
  void dispose() {
    remainingTime.dispose();
    timerRunning.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(titles[selectedIndex]),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle_outlined),
            tooltip: 'Profile',
            onPressed: openProfile,
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Settings',
            onPressed: openSettings,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: IndexedStack(
        index: selectedIndex,
        children: screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: changeScreen,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.timer_outlined),
            selectedIcon: Icon(Icons.timer),
            label: 'Timer',
          ),
          NavigationDestination(
            icon: Icon(Icons.list_alt_outlined),
            selectedIcon: Icon(Icons.list_alt),
            label: 'Routines',
          ),
          NavigationDestination(
            icon: Icon(Icons.history),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Progress',
          ),
        ],
      ),
    );
  }
}