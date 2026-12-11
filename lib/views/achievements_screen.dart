import 'package:material_ui/material_ui.dart';
import '../services/database_service.dart';

class AchievementsScreen extends StatefulWidget {

  const AchievementsScreen({super.key});

  @override
  State<AchievementsScreen> createState() =>
      _AchievementsScreenState();
}

class _AchievementsScreenState
    extends State<AchievementsScreen> {

  // Store streak information
  int currentStreak = 0;
  int longestStreak = 0;
  int dailyGoal = 4;

  // Store weekly activity information
  List<int> weeklyCounts = List.filled(7, 0);

  // Store unlocked badges
  List<Map<String, dynamic>> unlockedBadges = [];

  bool isLoading = true;
  bool hasError = false;

  // Load achievements when screen opens
  @override
  void initState() {

    super.initState();

    loadAchievements();
  }

  // Get achievement information from database
  Future<void> loadAchievements() async {

    setState(() {

      isLoading = true;
      hasError = false;

    });

    try {

      final database = DatabaseService.instance;

      // Get current streak
      int current = await database.getCurrentStreak();

      // Get longest streak
      int longest = await database.getLongestStreak();

      // Get weekly break counts
      final counts = await database.getWeeklyBreakCounts();

      // Check and unlock milestone badges
      await database.checkMilestoneBadges();

      // Get saved badges
      final badges = await database.getUnlockedBadges();

      if (!mounted) {
        return;
      }

      // Update achievement information
      setState(() {

        currentStreak = current;
        longestStreak = longest;
        weeklyCounts = counts;
        unlockedBadges = badges;

      });

    } catch (error) {

      if (!mounted) {
        return;
      }

      setState(() {

        hasError = true;

      });

      debugPrint('Achievement loading error: $error');

    } finally {

      if (mounted) {

        setState(() {

          isLoading = false;

        });
      }
    }
  }

  // Check if selected badge is unlocked
  bool isBadgeUnlocked(String badgeName) {

    for (final badge in unlockedBadges) {

      if (badge['badge_name'] == badgeName) {

        return true;
      }
    }

    return false;
  }

  // Get number of milestone badges earned
  int getBadgeCount() {

    int count = 0;

    if (isBadgeUnlocked('Healthy Start')) {

      count++;
    }

    if (isBadgeUnlocked('Weekly Champion')) {

      count++;
    }

    if (isBadgeUnlocked('Habit Master')) {

      count++;
    }

    return count;
  }

  // Get day name for weekly activity
  String getDayName(int index) {

    DateTime today = DateTime.now();

    DateTime selectedDate = DateTime(
      today.year,
      today.month,
      today.day - (6 - index),
    );

    List<String> dayNames = [
      'Mon',
      'Tue',
      'Wed',
      'Thu',
      'Fri',
      'Sat',
      'Sun',
    ];

    return dayNames[selectedDate.weekday - 1];
  }

  // Get message based on current streak
  String getStreakMessage() {

    if (currentStreak == 0) {

      return 'Complete your daily goal to start a streak.';

    } else if (currentStreak < 3) {

      return 'Great start! Keep building healthy habits.';

    } else if (currentStreak < 7) {

      return 'You are doing great. Keep going!';

    } else {

      return 'Amazing consistency! Keep up the good work.';
    }
  }

  // Create current streak card
  Widget buildCurrentStreak() {

    final mainColor =
        Theme.of(context).colorScheme.primary;

    return Container(

      width: double.infinity,

      padding: const EdgeInsets.all(25),

      decoration: BoxDecoration(

        color: mainColor.withValues(alpha: 0.12),

        borderRadius: BorderRadius.circular(24),

      ),

      child: Column(

        children: [

          const Icon(

            Icons.local_fire_department_rounded,

            color: Colors.orange,

            size: 75,

          ),

          const SizedBox(height: 10),

          Text(

            '$currentStreak ${currentStreak == 1 ? 'Day' : 'Days'}',

            style: const TextStyle(

              fontSize: 38,

              fontWeight: FontWeight.bold,

            ),
          ),

          const SizedBox(height: 5),

          Text(

            'Current Streak',

            style: TextStyle(

              fontSize: 18,

              fontWeight: FontWeight.w600,

              color: mainColor,

            ),
          ),

          const SizedBox(height: 15),

          Text(

            getStreakMessage(),

            textAlign: TextAlign.center,

          ),

        ],
      ),
    );
  }

  // Create achievement summary card
  Widget buildSummaryCard(
      String title,
      String value,
      IconData icon,
      ) {

    final mainColor =
        Theme.of(context).colorScheme.primary;

    return Card(

      child: Padding(

        padding: const EdgeInsets.all(18),

        child: Column(

          children: [

            Icon(

              icon,

              color: mainColor,

              size: 32,

            ),

            const SizedBox(height: 12),

            Text(

              value,

              style: const TextStyle(

                fontSize: 24,

                fontWeight: FontWeight.bold,

              ),
            ),

            const SizedBox(height: 5),

            Text(

              title,

              textAlign: TextAlign.center,

              style: const TextStyle(
                fontSize: 13,
              ),

            ),

          ],
        ),
      ),
    );
  }

  // Create weekly goal activity card
  Widget buildWeeklyActivity() {

    final theme = Theme.of(context);

    final mainColor = theme.colorScheme.primary;

    return Card(

      child: Padding(

        padding: const EdgeInsets.all(16),

        child: Column(

          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            const Text(

              'Last 7 Days',

              style: TextStyle(

                fontSize: 19,

                fontWeight: FontWeight.bold,

              ),
            ),

            const SizedBox(height: 8),

            Text(
              'Complete $dailyGoal breaks each day.',
            ),

            const SizedBox(height: 22),

            // Display daily goal status
            Row(

              children: [

                for (int i = 0; i < 7; i++)

                  Expanded(

                    child: Column(

                      children: [

                        Text(

                          getDayName(i),

                          style: TextStyle(

                            fontSize: 11,

                            fontWeight: i == 6
                                ? FontWeight.bold
                                : FontWeight.normal,

                          ),
                        ),

                        const SizedBox(height: 10),

                        Container(

                          width: 32,

                          height: 32,

                          decoration: BoxDecoration(

                            shape: BoxShape.circle,

                            color: weeklyCounts[i] >= dailyGoal

                                ? mainColor

                                : mainColor.withValues(
                              alpha: 0.10,
                            ),

                          ),

                          child: Icon(

                            weeklyCounts[i] >= dailyGoal

                                ? Icons.check

                                : Icons.remove,

                            size: 18,

                            color: weeklyCounts[i] >= dailyGoal

                                ? theme.colorScheme.onPrimary

                                : mainColor,

                          ),
                        ),

                        const SizedBox(height: 8),

                        Text(

                          '${weeklyCounts[i]}/$dailyGoal',

                          style: const TextStyle(
                            fontSize: 11,
                          ),

                        ),

                      ],
                    ),
                  ),

              ],
            ),

            const SizedBox(height: 20),

            Row(

              children: [

                Icon(

                  Icons.check_circle,

                  color: mainColor,

                  size: 18,

                ),

                const SizedBox(width: 8),

                const Text(

                  'Daily goal completed',

                  style: TextStyle(fontSize: 12),

                ),

              ],
            ),

          ],
        ),
      ),
    );
  }

  // Create milestone badge card
  Widget buildBadgeCard(
      String badgeName,
      String description,
      int requiredDays,
      IconData badgeIcon,
      Color badgeColor,
      ) {

    bool unlocked = isBadgeUnlocked(badgeName);

    double progress;

    // Calculate badge progress
    if (unlocked || longestStreak >= requiredDays) {

      progress = 1.0;

    } else {

      progress = longestStreak / requiredDays;
    }

    int completedDays;

    if (unlocked || longestStreak >= requiredDays) {

      completedDays = requiredDays;

    } else {

      completedDays = longestStreak;
    }

    return Card(

      child: Padding(

        padding: const EdgeInsets.all(18),

        child: Column(

          children: [

            Row(

              children: [

                // Display badge icon
                Container(

                  width: 65,

                  height: 65,

                  decoration: BoxDecoration(

                    color: unlocked

                        ? badgeColor.withValues(alpha: 0.15)

                        : Colors.grey.withValues(alpha: 0.12),

                    borderRadius: BorderRadius.circular(18),

                  ),

                  child: Icon(

                    badgeIcon,

                    size: 36,

                    color: unlocked
                        ? badgeColor
                        : Colors.grey,

                  ),
                ),

                const SizedBox(width: 15),

                // Display badge information
                Expanded(

                  child: Column(

                    crossAxisAlignment:
                    CrossAxisAlignment.start,

                    children: [

                      Text(

                        badgeName,

                        style: const TextStyle(

                          fontSize: 17,

                          fontWeight: FontWeight.bold,

                        ),
                      ),

                      const SizedBox(height: 5),

                      Text(

                        description,

                        style: const TextStyle(
                          fontSize: 12,
                        ),

                      ),

                    ],
                  ),
                ),

                const SizedBox(width: 8),

                // Display badge unlock status
                Icon(

                  unlocked

                      ? Icons.check_circle

                      : Icons.lock_outline,

                  color: unlocked

                      ? Colors.green

                      : Colors.grey,

                ),

              ],
            ),

            const SizedBox(height: 18),

            // Display milestone progress
            LinearProgressIndicator(

              value: progress,

              minHeight: 7,

              borderRadius: BorderRadius.circular(10),

              color: unlocked

                  ? badgeColor

                  : Theme.of(context).colorScheme.primary,

            ),

            const SizedBox(height: 10),

            Row(

              mainAxisAlignment:
              MainAxisAlignment.spaceBetween,

              children: [

                Text(

                  '$completedDays/$requiredDays days',

                  style: const TextStyle(
                    fontSize: 12,
                  ),

                ),

                Text(

                  unlocked ? 'Unlocked' : 'Locked',

                  style: TextStyle(

                    color: unlocked
                        ? Colors.green
                        : Colors.grey,

                    fontWeight: FontWeight.bold,

                    fontSize: 12,

                  ),
                ),

              ],
            ),

          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    final mainColor =
        Theme.of(context).colorScheme.primary;

    return Scaffold(

      appBar: AppBar(

        title: const Text('Achievements'),

        centerTitle: true,

        actions: [

          IconButton(

            onPressed: isLoading
                ? null
                : loadAchievements,

            tooltip: 'Refresh Achievements',

            icon: const Icon(Icons.refresh),

          ),

        ],
      ),

      body: SafeArea(

        // Display loading indicator
        child: isLoading

            ? const Center(

          child: CircularProgressIndicator(),

        )

        // Display loading error
            : hasError

            ? Center(

          child: Column(

            mainAxisAlignment:
            MainAxisAlignment.center,

            children: [

              const Icon(

                Icons.error_outline,

                size: 45,

              ),

              const SizedBox(height: 15),

              const Text(
                'Unable to load achievements.',
              ),

              const SizedBox(height: 15),

              OutlinedButton(

                onPressed: loadAchievements,

                child: const Text('Try Again'),

              ),

            ],
          ),
        )

        // Display achievements dashboard
            : RefreshIndicator(

          onRefresh: loadAchievements,

          child: SingleChildScrollView(

            physics:
            const AlwaysScrollableScrollPhysics(),

            padding: const EdgeInsets.all(20),

            child: Column(

              crossAxisAlignment:
              CrossAxisAlignment.start,

              children: [

                // Display welcome section
                const Text(

                  'Streaks & Achievements',

                  style: TextStyle(

                    fontSize: 25,

                    fontWeight: FontWeight.bold,

                  ),
                ),

                const SizedBox(height: 8),

                const Text(

                  'Build healthy habits and celebrate '
                      'your progress.',

                ),

                const SizedBox(height: 24),

                // Display current streak
                buildCurrentStreak(),

                const SizedBox(height: 18),

                // Display achievement summary
                Row(

                  children: [

                    Expanded(

                      child: buildSummaryCard(

                        'Longest Streak',

                        '$longestStreak Days',

                        Icons.local_fire_department,

                      ),
                    ),

                    const SizedBox(width: 10),

                    Expanded(

                      child: buildSummaryCard(

                        'Badges Earned',

                        '${getBadgeCount()}/3',

                        Icons.emoji_events_outlined,

                      ),
                    ),

                  ],
                ),

                const SizedBox(height: 20),

                // Display weekly activity
                buildWeeklyActivity(),

                const SizedBox(height: 25),

                const Text(

                  'Milestone Badges',

                  style: TextStyle(

                    fontSize: 21,

                    fontWeight: FontWeight.bold,

                  ),
                ),

                const SizedBox(height: 8),

                const Text(

                  'Complete consecutive daily goals '
                      'to unlock badges.',

                ),

                const SizedBox(height: 18),

                // Display three-day badge
                buildBadgeCard(

                  'Healthy Start',

                  'Complete 3 consecutive daily goals.',

                  3,

                  Icons.eco_outlined,

                  Colors.green,

                ),

                const SizedBox(height: 12),

                // Display seven-day badge
                buildBadgeCard(

                  'Weekly Champion',

                  'Complete 7 consecutive daily goals.',

                  7,

                  Icons.workspace_premium,

                  Colors.orange,

                ),

                const SizedBox(height: 12),

                // Display fourteen-day badge
                buildBadgeCard(

                  'Habit Master',

                  'Complete 14 consecutive daily goals.',

                  14,

                  Icons.emoji_events,

                  Colors.purple,

                ),

                const SizedBox(height: 20),

                // Display encouragement message
                Container(

                  width: double.infinity,

                  padding: const EdgeInsets.all(18),

                  decoration: BoxDecoration(

                    color: mainColor.withValues(
                      alpha: 0.10,
                    ),

                    borderRadius:
                    BorderRadius.circular(18),

                  ),

                  child: Row(

                    children: [

                      Icon(

                        Icons.favorite_border,

                        color: mainColor,

                        size: 30,

                      ),

                      const SizedBox(width: 12),

                      const Expanded(

                        child: Text(

                          'Consistency is more important '
                              'than perfection. Keep going!',

                        ),
                      ),

                    ],
                  ),
                ),

                const SizedBox(height: 20),

              ],
            ),
          ),
        ),
      ),
    );
  }
}