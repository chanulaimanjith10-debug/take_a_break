import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../services/database_service.dart';
import 'eye_rest_screen.dart';
import 'stretch_screen.dart';

class HomeScreen extends StatefulWidget {
  final ValueNotifier<int> remainingTime;
  final ValueNotifier<bool> timerRunning;
  final Future<void> Function() onStartTimer;

  const HomeScreen({
    super.key,
    required this.remainingTime,
    required this.timerRunning,
    required this.onStartTimer,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final database = DatabaseService.instance;

  String userName = 'there';
  int todayBreakCount = 0;
  int dailyGoal = 4;

  bool isLoading = true;
  bool hasError = false;
  bool wasRouteCurrent = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Refresh after returning from Settings or a quick break.
    final isRouteCurrent = ModalRoute.isCurrentOf(context) ?? true;

    if (isRouteCurrent && !wasRouteCurrent) {
      loadHomeData();
    }

    wasRouteCurrent = isRouteCurrent;
  }

  // Load the user name, today's break count and the saved goal.
  Future<void> loadHomeData() async {
    setState(() {
      isLoading = true;
      hasError = false;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;
      final name = user?.displayName?.trim();
      final breakCount = await database.getTodayBreakCount();
      final settings = await database.getUserSettings();
      final savedGoal = settings['daily_goal'];

      if (!mounted) return;

      setState(() {
        if (name != null && name.isNotEmpty) {
          userName = name;
        } else {
          userName = 'there';
        }

        todayBreakCount = breakCount;

        if (savedGoal is int && savedGoal > 0) {
          dailyGoal = savedGoal;
        } else {
          dailyGoal = 4;
        }
      });
    } catch (error) {
      debugPrint('Unable to load home data: $error');

      if (mounted) {
        setState(() => hasError = true);
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  // Format the shared timer as minutes and seconds.
  String formatTime(int remainingSeconds) {
    final minutes = (remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (remainingSeconds % 60).toString().padLeft(2, '0');

    return '$minutes:$seconds';
  }

  // Keep the progress bar between zero and one.
  double getGoalProgress() {
    if (todayBreakCount >= dailyGoal) {
      return 1.0;
    } else {
      return todayBreakCount / dailyGoal;
    }
  }

  String getGoalMessage() {
    final remainingBreaks = dailyGoal - todayBreakCount;

    if (remainingBreaks <= 0) {
      return 'Great job! Daily goal completed.';
    } else if (remainingBreaks == 1) {
      return 'One more break to reach your goal!';
    } else {
      return 'Complete $remainingBreaks more breaks today.';
    }
  }

  void openEyeRest() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const EyeRestScreen()),
    );
  }

  void openStretch() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const StretchScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (hasError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48),
            const SizedBox(height: 16),
            const Text('Unable to load home data.'),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: loadHomeData,
              child: const Text('Try Again'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: loadHomeData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hello, $userName!',
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Small breaks, healthier days.',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 24),
            buildTimerCard(),
            const SizedBox(height: 26),
            const Text(
              'Quick Breaks',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: buildQuickBreakCard(
                    title: 'Eye Rest',
                    subtitle: '20 seconds',
                    icon: Icons.visibility_outlined,
                    onTap: openEyeRest,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: buildQuickBreakCard(
                    title: 'Stretch',
                    subtitle: 'Guided exercise',
                    icon: Icons.accessibility_new,
                    onTap: openStretch,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 26),
            const Text(
              'Daily Goal',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),
            buildDailyGoalCard(),
          ],
        ),
      ),
    );
  }

  // Show the shared countdown and timer button.
  Widget buildTimerCard() {
    final theme = Theme.of(context);
    final mainColor = theme.colorScheme.primary;

    return Card(
      color: theme.cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Text(
              'Next Break',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: mainColor, width: 8),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ValueListenableBuilder<int>(
                    valueListenable: widget.remainingTime,
                    builder: (context, seconds, child) {
                      return Text(
                        formatTime(seconds),
                        style: const TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.bold,
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 4),
                  ValueListenableBuilder<bool>(
                    valueListenable: widget.timerRunning,
                    builder: (context, running, child) {
                      return Text(
                        running ? 'Timer running' : 'Focus time',
                        style: const TextStyle(fontSize: 14),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            ValueListenableBuilder<bool>(
              valueListenable: widget.timerRunning,
              builder: (context, running, child) {
                return SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton.icon(
                    onPressed: widget.onStartTimer,
                    icon: Icon(
                      running ? Icons.timer_outlined : Icons.play_arrow,
                    ),
                    label: Text(running ? 'View Timer' : 'Start Timer'),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // Use the same card layout for both quick breaks.
  Widget buildQuickBreakCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);

    return Card(
      color: theme.cardColor,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: theme.colorScheme.primary, size: 30),
              const SizedBox(height: 14),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              Text(subtitle, style: const TextStyle(fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }

  // Show today's progress against the goal saved in Settings.
  Widget buildDailyGoalCard() {
    final theme = Theme.of(context);
    final mainColor = theme.colorScheme.primary;

    return Card(
      color: theme.cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.flag_outlined, color: mainColor, size: 26),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Breaks Completed',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  '$todayBreakCount / $dailyGoal',
                  style: TextStyle(
                    color: mainColor,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: getGoalProgress(),
              minHeight: 8,
              borderRadius: BorderRadius.circular(10),
              color: mainColor,
            ),
            const SizedBox(height: 12),
            Text(
              getGoalMessage(),
              style: const TextStyle(fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}