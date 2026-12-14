
import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../services/notification_service.dart';

// Timer screen
class TimerScreen extends StatefulWidget {

  final ValueNotifier<int> remainingTime;
  final ValueNotifier<bool> timerRunning;

  const TimerScreen({
    super.key,
    required this.remainingTime,
    required this.timerRunning,
  });

  @override
  State<TimerScreen> createState() => TimerScreenState();
}

class TimerScreenState extends State<TimerScreen> {

  // Timer variables
  Timer? timer;

  DateTime? endTime;

  bool isProcessing = false;

  final NotificationService notificationService =
      NotificationService.instance;

  int selectedMinutes = 45;

  int remainingSeconds = 45 * 60;

  bool isRunning = false;

  final List<int> intervals = [20, 30, 45, 60];

  // Update shared timer information
  void updateTimerInformation() {

    widget.remainingTime.value = remainingSeconds;

    widget.timerRunning.value = isRunning;

  }

  // Update the screen and shared timer information
  @override
  void setState(VoidCallback fn) {

    super.setState(fn);

    updateTimerInformation();

  }

  // Select break interval
  Future<void> selectInterval(int minutes) async {

    if (isRunning || isProcessing) {
      return;
    }

    await resetTimer();

    if (!mounted) {
      return;
    }

    setState(() {

      selectedMinutes = minutes;

      remainingSeconds = minutes * 60;

    });
  }

  // Start countdown timer
  Future<void> startTimer() async {

    if (isRunning || isProcessing) {
      return;
    }

    setState(() {

      isProcessing = true;

    });

    try {

      final allowed =
      await notificationService.requestPermission();

      if (!mounted) {
        return;
      }

      if (remainingSeconds == 0) {

        remainingSeconds = selectedMinutes * 60;

      }

      if (allowed) {

        await notificationService.scheduleBreakReminder(
          remainingSeconds,
        );

      } else {

        ScaffoldMessenger.of(context).showSnackBar(

          const SnackBar(

            content: Text(
              'Notifications are disabled. Timer will still run.',
            ),

          ),
        );
      }

      if (!mounted) {

        await notificationService.cancelBreakReminder();

        return;
      }

      endTime = DateTime.now().add(

        Duration(seconds: remainingSeconds),

      );

      setState(() {

        isRunning = true;

      });

      timer = Timer.periodic(

        const Duration(seconds: 1),

            (currentTimer) {

          if (!mounted || endTime == null) {

            currentTimer.cancel();

            return;
          }

          int seconds = (
              endTime!.difference(DateTime.now())
                  .inMilliseconds / 1000
          ).ceil();

          if (seconds > 0) {

            setState(() {

              remainingSeconds = seconds;

            });

          } else {

            currentTimer.cancel();

            setState(() {

              remainingSeconds = 0;

              isRunning = false;

              endTime = null;

            });

            showBreakMessage();

          }
        },
      );

    } catch (error) {

      debugPrint('Timer error: $error');

      if (mounted) {

        ScaffoldMessenger.of(context).showSnackBar(

          const SnackBar(

            content: Text('Unable to start timer.'),

          ),
        );
      }

    } finally {

      if (mounted) {

        setState(() {

          isProcessing = false;

        });
      }
    }
  }

  // Pause countdown timer
  Future<void> pauseTimer() async {

    if (isProcessing) {
      return;
    }

    timer?.cancel();

    setState(() {

      if (endTime != null) {

        int seconds = (
            endTime!.difference(DateTime.now())
                .inMilliseconds / 1000
        ).ceil();

        if (seconds > 0) {

          remainingSeconds = seconds;

        } else {

          remainingSeconds = 0;

        }
      }

      isRunning = false;

      isProcessing = true;

      endTime = null;

    });

    try {

      await notificationService.cancelBreakReminder();

    } catch (error) {

      debugPrint('Notification cancel error: $error');

      if (mounted) {

        ScaffoldMessenger.of(context).showSnackBar(

          const SnackBar(

            content: Text('Unable to cancel reminder.'),

          ),
        );
      }

    } finally {

      if (mounted) {

        setState(() {

          isProcessing = false;

        });
      }
    }
  }

  // Reset countdown timer
  Future<void> resetTimer() async {

    if (isProcessing) {
      return;
    }

    timer?.cancel();

    setState(() {

      remainingSeconds = selectedMinutes * 60;

      isRunning = false;

      isProcessing = true;

      endTime = null;

    });

    try {

      await notificationService.cancelBreakReminder();

    } catch (error) {

      debugPrint('Notification cancel error: $error');

      if (mounted) {

        ScaffoldMessenger.of(context).showSnackBar(

          const SnackBar(

            content: Text('Unable to cancel reminder.'),

          ),
        );
      }

    } finally {

      if (mounted) {

        setState(() {

          isProcessing = false;

        });
      }
    }
  }

  // Format remaining time
  String formatTime() {

    int minutes = remainingSeconds ~/ 60;

    int seconds = remainingSeconds % 60;

    String minuteText =
    minutes.toString().padLeft(2, '0');

    String secondText =
    seconds.toString().padLeft(2, '0');

    return '$minuteText:$secondText';

  }

  // Get timer button text
  String getButtonText() {

    if (isProcessing) {

      return 'Please wait...';

    } else if (isRunning) {

      return 'Pause Timer';

    } else if (remainingSeconds == 0) {

      return 'Start Again';

    } else if (
    remainingSeconds < selectedMinutes * 60) {

      return 'Resume Timer';

    } else {

      return 'Start Timer';

    }
  }

  // Display break reminder
  void showBreakMessage() {

    if (!mounted) {
      return;
    }

    showDialog<void>(

      context: context,

      builder: (dialogContext) {

        return AlertDialog(

          icon: Icon(

            Icons.notifications_active_outlined,

            size: 42,

            color: Theme.of(context).colorScheme.primary,

          ),

          title: const Text(
            'Time for a Break!',
          ),

          content: const Text(
            'Take a short break, stretch your body '
                'and relax your eyes.',
          ),

          actions: [

            TextButton(

              onPressed: () {

                Navigator.pop(dialogContext);

              },

              child: const Text('Done'),

            ),

          ],

        );
      },
    );
  }

  // Release timer resources
  @override
  void dispose() {

    timer?.cancel();

    super.dispose();

  }

  // Build timer screen
  @override
  Widget build(BuildContext context) {

    final theme = Theme.of(context);

    final mainColor = theme.colorScheme.primary;

    double progress =
        remainingSeconds / (selectedMinutes * 60);

    return SingleChildScrollView(

      padding: const EdgeInsets.all(20),

      child: Column(

        crossAxisAlignment: CrossAxisAlignment.start,

        children: [

          // Display screen heading
          const Text(

            'Break Timer',

            style: TextStyle(

              fontSize: 26,

              fontWeight: FontWeight.bold,

            ),
          ),

          const SizedBox(height: 6),

          const Text(
            'Stay focused. Take regular breaks.',
          ),

          const SizedBox(height: 28),

          // Display break interval selection
          const Text(

            'Break Interval',

            style: TextStyle(

              fontSize: 18,

              fontWeight: FontWeight.bold,

            ),
          ),

          const SizedBox(height: 14),

          Wrap(

            spacing: 10,

            runSpacing: 10,

            children: [

              for (final minutes in intervals)

                ChoiceChip(

                  label: Text('$minutes min'),

                  selected: selectedMinutes == minutes,

                  onSelected: isRunning || isProcessing

                      ? null

                      : (selected) {

                    if (selected) {

                      selectInterval(minutes);

                    }
                  },
                ),

            ],
          ),

          const SizedBox(height: 36),

          // Display circular countdown timer
          Center(

            child: SizedBox(

              width: 240,

              height: 240,

              child: Stack(

                alignment: Alignment.center,

                children: [

                  SizedBox(

                    width: 240,

                    height: 240,

                    child: CircularProgressIndicator(

                      value: progress,

                      strokeWidth: 9,

                      color: mainColor,

                      backgroundColor:
                      theme.colorScheme.surfaceContainerHighest,

                    ),
                  ),

                  Column(

                    mainAxisAlignment:
                    MainAxisAlignment.center,

                    children: [

                      Text(

                        formatTime(),

                        style: const TextStyle(

                          fontSize: 46,

                          fontWeight: FontWeight.bold,

                        ),
                      ),

                      const SizedBox(height: 8),

                      const Text(

                        'Focus time',

                        style: TextStyle(

                          fontSize: 15,

                        ),
                      ),

                    ],
                  ),

                ],
              ),
            ),
          ),

          const SizedBox(height: 36),

          // Display start, pause and resume button
          SizedBox(

            width: double.infinity,

            height: 52,

            child: FilledButton.icon(

              onPressed: isProcessing

                  ? null

                  : () {

                if (isRunning) {

                  pauseTimer();

                } else {

                  startTimer();

                }
              },

              icon: Icon(

                isRunning

                    ? Icons.pause

                    : Icons.play_arrow,

              ),

              label: Text(
                getButtonText(),
              ),

            ),
          ),

          const SizedBox(height: 12),

          // Display reset button
          SizedBox(

            width: double.infinity,

            height: 48,

            child: OutlinedButton.icon(

              onPressed:
              isProcessing ? null : resetTimer,

              icon: const Icon(Icons.refresh),

              label: const Text('Reset'),

            ),
          ),

          const SizedBox(height: 28),

          // Display healthy reminder card
          Card(

            child: Padding(

              padding: const EdgeInsets.all(16),

              child: Row(

                children: [

                  Icon(

                    Icons.info_outline,

                    color: mainColor,

                    size: 28,

                  ),

                  const SizedBox(width: 14),

                  const Expanded(

                    child: Column(

                      crossAxisAlignment:
                      CrossAxisAlignment.start,

                      children: [

                        Text(

                          'Healthy reminder',

                          style: TextStyle(

                            fontWeight: FontWeight.bold,

                          ),
                        ),

                        SizedBox(height: 6),

                        Text(
                          'Take a short break when '
                              'the timer ends.',
                        ),

                      ],
                    ),
                  ),

                ],
              ),
            ),
          ),

        ],
      ),
    );
  }
}
