import 'package:material_ui/material_ui.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/database_service.dart';
import 'achievements_screen.dart';

class ProgressScreen extends StatefulWidget {

  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() =>
      _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {

  // Store daily activity information
  int todayBreakCount = 0;
  int todayActiveSeconds = 0;
  int dailyGoal = 4;

  // Store weekly activity information
  List<int> weeklyBreakCounts = List.filled(7, 0);
  List<int> weeklyActiveSeconds = List.filled(7, 0);

  // Store break type information
  Map<String, int> breakBreakdown = {};

  bool isLoading = true;
  bool hasError = false;
  bool showActiveTime = false;

  // Load activity information when screen opens
  @override
  void initState() {

    super.initState();

    loadActivityData();
  }

  // Get activity information from database
  Future<void> loadActivityData() async {

    setState(() {

      isLoading = true;
      hasError = false;

    });

    try {

      final database = DatabaseService.instance;

      // Get today's activity information
      final breakCount =
      await database.getTodayBreakCount();

      final activeSeconds =
      await database.getTodayActiveSeconds();

      // Get weekly activity information
      final weeklyCounts =
      await database.getWeeklyBreakCounts();

      final weeklySeconds =
      await database.getWeeklyActiveSeconds();

      // Get break type information
      final breakdown =
      await database.getTodayBreakBreakdown();

      if (!mounted) {
        return;
      }

      // Update activity information
      setState(() {

        todayBreakCount = breakCount;
        todayActiveSeconds = activeSeconds;

        weeklyBreakCounts = weeklyCounts;
        weeklyActiveSeconds = weeklySeconds;

        breakBreakdown = breakdown;

      });

    } catch (error) {

      if (!mounted) {
        return;
      }

      setState(() {

        hasError = true;

      });

      debugPrint('Activity loading error: $error');

    } finally {

      if (mounted) {

        setState(() {

          isLoading = false;

        });
      }
    }
  }

  // Format duration into minutes and seconds
  String formatDuration(int seconds) {

    int minutes = seconds ~/ 60;
    int remainingSeconds = seconds % 60;

    if (minutes == 0) {

      return '${remainingSeconds}s';

    } else {

      return '${minutes}m ${remainingSeconds}s';
    }
  }

  // Get day name for chart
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

  // Calculate total weekly breaks
  int getWeeklyTotal() {

    int total = 0;

    for (final count in weeklyBreakCounts) {

      total = total + count;
    }

    return total;
  }

  // Calculate total weekly active duration
  int getWeeklyActiveTotal() {

    int total = 0;

    for (final seconds in weeklyActiveSeconds) {

      total = total + seconds;
    }

    return total;
  }

  // Calculate daily goal progress
  double getGoalProgress() {

    if (todayBreakCount >= dailyGoal) {

      return 1.0;

    } else {

      return todayBreakCount / dailyGoal;
    }
  }

  // Get daily goal message
  String getGoalMessage() {

    if (todayBreakCount >= dailyGoal) {

      return 'Daily goal achieved! Well done.';

    } else {

      int remaining = dailyGoal - todayBreakCount;

      return '$remaining more break(s) to reach your goal.';
    }
  }

  // Get selected chart values
  List<int> getChartValues() {

    if (showActiveTime) {

      return weeklyActiveSeconds;

    } else {

      return weeklyBreakCounts;
    }
  }

  // Calculate maximum chart value
  double getChartMaximum() {

    int maximum = 0;

    for (final value in getChartValues()) {

      if (value > maximum) {

        maximum = value;
      }
    }

    if (showActiveTime) {

      if (maximum < 60) {

        return 60.0;

      } else {

        return ((maximum / 60).ceil() * 60).toDouble();
      }

    } else {

      if (maximum < 4) {

        return 4.0;

      } else {

        return ((maximum / 4).ceil() * 4).toDouble();
      }
    }
  }

  // Create weekly activity bars
  List<BarChartGroupData> createChartBars(
      Color mainColor,
      ) {

    List<BarChartGroupData> bars = [];

    List<int> values = getChartValues();

    for (int i = 0; i < values.length; i++) {

      bars.add(

        BarChartGroupData(

          x: i,

          barRods: [

            BarChartRodData(

              toY: values[i].toDouble(),

              width: 18,

              color: i == 6
                  ? mainColor
                  : mainColor.withValues(alpha: 0.45),

              borderRadius: const BorderRadius.vertical(

                top: Radius.circular(6),

              ),
            ),

          ],
        ),
      );
    }

    return bars;
  }

  // Create activity summary card
  Widget buildSummaryCard(
      String title,
      String value,
      IconData icon,
      ) {

    final theme = Theme.of(context);

    final mainColor = theme.colorScheme.primary;

    return Container(

      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(

        color: mainColor.withValues(alpha: 0.10),

        borderRadius: BorderRadius.circular(20),

      ),

      child: Column(

        crossAxisAlignment: CrossAxisAlignment.start,

        children: [

          Icon(
            icon,
            color: mainColor,
            size: 30,
          ),

          const SizedBox(height: 15),

          Text(
            value,
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
            ),
          ),

        ],
      ),
    );
  }

  // Create weekly activity chart
  Widget buildWeeklyChart() {

    final theme = Theme.of(context);

    final mainColor = theme.colorScheme.primary;

    double maximum = getChartMaximum();

    return Card(

      child: Padding(

        padding: const EdgeInsets.all(18),

        child: Column(

          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            const Text(

              'Weekly Activity',

              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 6),

            const Text('Activity over the last 7 days'),

            const SizedBox(height: 18),

            // Select chart information
            Row(

              children: [

                Expanded(

                  child: ChoiceChip(

                    label: const Text('Breaks'),

                    selected: !showActiveTime,

                    onSelected: (selected) {

                      setState(() {

                        showActiveTime = false;

                      });
                    },
                  ),
                ),

                const SizedBox(width: 10),

                Expanded(

                  child: ChoiceChip(

                    label: const Text('Active Time'),

                    selected: showActiveTime,

                    onSelected: (selected) {

                      setState(() {

                        showActiveTime = true;

                      });
                    },
                  ),
                ),

              ],
            ),

            const SizedBox(height: 20),

            Text(

              showActiveTime
                  ? 'Active duration (seconds)'
                  : 'Completed breaks',

              style: const TextStyle(fontSize: 13),

            ),

            const SizedBox(height: 15),

            // Display weekly bar chart
            SizedBox(

              height: 220,

              child: BarChart(

                BarChartData(

                  minY: 0,

                  maxY: maximum,

                  alignment:
                  BarChartAlignment.spaceAround,

                  barGroups: createChartBars(mainColor),

                  // Display chart grid lines
                  gridData: FlGridData(

                    show: true,

                    drawVerticalLine: false,

                    horizontalInterval: maximum / 4,

                  ),

                  // Hide chart border
                  borderData: FlBorderData(
                    show: false,
                  ),

                  // Display chart axis labels
                  titlesData: FlTitlesData(

                    topTitles: const AxisTitles(

                      sideTitles: SideTitles(
                        showTitles: false,
                      ),

                    ),

                    rightTitles: const AxisTitles(

                      sideTitles: SideTitles(
                        showTitles: false,
                      ),

                    ),

                    leftTitles: AxisTitles(

                      sideTitles: SideTitles(

                        showTitles: true,

                        reservedSize: 38,

                        interval: maximum / 4,

                        getTitlesWidget: (value, meta) {

                          return Text(

                            value.toInt().toString(),

                            style: const TextStyle(
                              fontSize: 11,
                            ),
                          );
                        },
                      ),
                    ),

                    bottomTitles: AxisTitles(

                      sideTitles: SideTitles(

                        showTitles: true,

                        reservedSize: 30,

                        interval: 1,

                        getTitlesWidget: (value, meta) {

                          int index = value.toInt();

                          if (index < 0 || index > 6) {

                            return const SizedBox.shrink();
                          }

                          return Padding(

                            padding:
                            const EdgeInsets.only(top: 8),

                            child: Text(

                              getDayName(index),

                              style: TextStyle(

                                fontSize: 11,

                                fontWeight: index == 6
                                    ? FontWeight.bold
                                    : FontWeight.normal,

                              ),
                            ),
                          );
                        },
                      ),
                    ),

                  ),

                  // Enable chart touch information
                  barTouchData: BarTouchData(

                    enabled: true,

                    touchTooltipData: BarTouchTooltipData(

                      getTooltipItem: (
                          group,
                          groupIndex,
                          rod,
                          rodIndex,
                          ) {

                        String value;

                        if (showActiveTime) {

                          value = formatDuration(
                            rod.toY.toInt(),
                          );

                        } else {

                          value =
                          '${rod.toY.toInt()} breaks';
                        }

                        return BarTooltipItem(

                          '${getDayName(group.x)}\n$value',

                          const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 15),

            const Divider(),

            const SizedBox(height: 10),

            // Display weekly activity total
            Row(

              children: [

                const Expanded(

                  child: Text('Weekly Total'),

                ),

                Text(

                  showActiveTime
                      ? formatDuration(getWeeklyActiveTotal())
                      : '${getWeeklyTotal()} breaks',

                  style: TextStyle(

                    color: mainColor,

                    fontWeight: FontWeight.bold,

                  ),
                ),

              ],
            ),

          ],
        ),
      ),
    );
  }

  // Create daily goal card
  Widget buildDailyGoal() {

    final mainColor =
        Theme.of(context).colorScheme.primary;

    return Card(

      child: Padding(

        padding: const EdgeInsets.all(18),

        child: Column(

          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            Row(

              children: [

                Icon(
                  Icons.flag_outlined,
                  color: mainColor,
                ),

                const SizedBox(width: 10),

                const Expanded(

                  child: Text(

                    'Daily Goal',

                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                Text(

                  '$todayBreakCount/$dailyGoal',

                  style: TextStyle(
                    color: mainColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),

              ],
            ),

            const SizedBox(height: 20),

            // Display daily goal progress
            LinearProgressIndicator(

              value: getGoalProgress(),

              minHeight: 10,

              borderRadius: BorderRadius.circular(10),

              backgroundColor:
              mainColor.withValues(alpha: 0.12),

            ),

            const SizedBox(height: 15),

            Text(

              getGoalMessage(),

              style: TextStyle(
                color: mainColor,
              ),
            ),

          ],
        ),
      ),
    );
  }

  // Open achievements screen
  Future<void> openAchievements() async {

    await Navigator.push(

      context,

      MaterialPageRoute(

        builder: (context) => const AchievementsScreen(),

      ),
    );

    if (!mounted) {
      return;
    }

    // Refresh activity information
    await loadActivityData();
  }

  // Create achievements navigation card
  Widget buildAchievementsCard() {

    final mainColor =
        Theme.of(context).colorScheme.primary;

    return Card(

      clipBehavior: Clip.antiAlias,

      child: InkWell(

        onTap: openAchievements,

        child: Padding(

          padding: const EdgeInsets.all(18),

          child: Row(

            children: [

              // Display achievement icon
              Container(

                width: 60,
                height: 60,

                decoration: BoxDecoration(

                  color: mainColor.withValues(alpha: 0.12),

                  borderRadius: BorderRadius.circular(16),

                ),

                child: const Icon(

                  Icons.emoji_events_rounded,

                  color: Colors.orange,

                  size: 35,

                ),
              ),

              const SizedBox(width: 15),

              // Display achievement information
              const Expanded(

                child: Column(

                  crossAxisAlignment:
                  CrossAxisAlignment.start,

                  children: [

                    Text(

                      'Streaks & Achievements',

                      style: TextStyle(

                        fontSize: 17,

                        fontWeight: FontWeight.bold,

                      ),
                    ),

                    SizedBox(height: 6),

                    Text(

                      'View your streaks and milestone badges.',

                      style: TextStyle(fontSize: 12),

                    ),

                  ],
                ),
              ),

              // Display navigation arrow
              Icon(

                Icons.arrow_forward_ios_rounded,

                color: mainColor,

                size: 18,

              ),

            ],
          ),
        ),
      ),
    );
  }

  // Get icon for each break type
  IconData getBreakIcon(String breakType) {

    if (breakType == 'Guided Stretch') {

      return Icons.accessibility_new;

    } else if (breakType == 'Eye Rest') {

      return Icons.visibility_outlined;

    } else if (breakType == 'Custom Routine') {

      return Icons.fitness_center;

    } else {

      return Icons.timer_outlined;
    }
  }

  // Create break type information row
  Widget buildBreakRow(
      String breakType,
      int count,
      ) {

    final mainColor =
        Theme.of(context).colorScheme.primary;

    return Padding(

      padding: const EdgeInsets.symmetric(vertical: 10),

      child: Row(

        children: [

          Container(

            width: 45,
            height: 45,

            decoration: BoxDecoration(

              color: mainColor.withValues(alpha: 0.10),

              borderRadius: BorderRadius.circular(12),

            ),

            child: Icon(
              getBreakIcon(breakType),
              color: mainColor,
            ),
          ),

          const SizedBox(width: 12),

          Expanded(

            child: Text(breakType),

          ),

          Text(

            count.toString(),

            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

        ],
      ),
    );
  }

  // Create break breakdown card
  Widget buildBreakBreakdown() {

    return Card(

      child: Padding(

        padding: const EdgeInsets.all(18),

        child: Column(

          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            const Text(

              'Break Breakdown',

              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 6),

            const Text('Today\'s completed activities'),

            const SizedBox(height: 15),

            // Display each break type
            for (final entry in breakBreakdown.entries)

              buildBreakRow(
                entry.key,
                entry.value,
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

    // Display loading indicator
    if (isLoading) {

      return const Center(

        child: CircularProgressIndicator(),

      );
    }

    // Display loading error
    if (hasError) {

      return Center(

        child: Column(

          mainAxisAlignment: MainAxisAlignment.center,

          children: [

            const Icon(
              Icons.error_outline,
              size: 45,
            ),

            const SizedBox(height: 15),

            const Text('Unable to load activity data.'),

            const SizedBox(height: 15),

            OutlinedButton(

              onPressed: loadActivityData,

              child: const Text('Try Again'),

            ),

          ],
        ),
      );
    }

    // Display activity dashboard
    return RefreshIndicator(

      onRefresh: loadActivityData,

      child: SingleChildScrollView(

        physics: const AlwaysScrollableScrollPhysics(),

        padding: const EdgeInsets.all(20),

        child: Column(

          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            // Display welcome section
            Row(

              children: [

                const Expanded(

                  child: Text(

                    'Your Activity',

                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                IconButton(

                  onPressed: loadActivityData,

                  tooltip: 'Refresh Activity',

                  icon: Icon(
                    Icons.refresh,
                    color: mainColor,
                  ),
                ),

              ],
            ),

            const SizedBox(height: 5),

            const Text(
              'Small steps towards healthier days.',
            ),

            const SizedBox(height: 24),

            // Display daily activity summary
            Row(

              children: [

                Expanded(

                  child: buildSummaryCard(

                    'Today\'s Breaks',

                    todayBreakCount.toString(),

                    Icons.check_circle_outline,

                  ),
                ),

                const SizedBox(width: 12),

                Expanded(

                  child: buildSummaryCard(

                    'Active Duration',

                    formatDuration(todayActiveSeconds),

                    Icons.timer_outlined,

                  ),
                ),

              ],
            ),

            const SizedBox(height: 20),

            // Display weekly activity chart
            buildWeeklyChart(),

            const SizedBox(height: 20),

            // Display daily goal information
            buildDailyGoal(),

            const SizedBox(height: 20),

            // Display achievements navigation card
            buildAchievementsCard(),

            const SizedBox(height: 20),

            // Display break type information
            buildBreakBreakdown(),

            const SizedBox(height: 20),

            // Display activity encouragement
            Container(

              width: double.infinity,

              padding: const EdgeInsets.all(18),

              decoration: BoxDecoration(

                color: mainColor.withValues(alpha: 0.10),

                borderRadius: BorderRadius.circular(18),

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

                      'Every little break makes a difference. '
                          'Keep building healthy habits!',

                    ),
                  ),

                ],
              ),
            ),

            const SizedBox(height: 20),

          ],
        ),
      ),
    );
  }
}