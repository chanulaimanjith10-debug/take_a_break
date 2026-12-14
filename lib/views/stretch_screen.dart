import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../services/database_service.dart';

// Guided stretch screen
class StretchScreen extends StatefulWidget {

  const StretchScreen({super.key});

  @override
  State<StretchScreen> createState() => _StretchScreenState();
}

class _StretchScreenState extends State<StretchScreen> {

  // Store exercise names
  final List<String> exerciseNames = [

    'Neck Tilt Left',
    'Neck Tilt Right',
    'Shoulder Rolls',
    'Arm Stretch',

  ];

  // Store exercise instructions
  final List<String> exerciseInstructions = [

    'Gently tilt your head to the left.',
    'Gently tilt your head to the right.',
    'Slowly roll your shoulders.',
    'Gently stretch your arms forward.',

  ];

  // Store exercise durations
  final List<int> exerciseDurations = [

    15,
    15,
    20,
    20,

  ];

  // Timer variables
  int currentExercise = 0;
  int remainingSeconds = 15;

  Timer? timer;

  bool isRunning = false;
  bool isCompleted = false;
  bool hasStarted = false;

  // Database saving status
  bool isSaving = false;
  bool isSaved = false;

  // Keep the screen awake during exercises
  Future<void> setScreenAwake(bool enabled) async {

    try {

      if (enabled) {

        await WakelockPlus.enable();

      } else {

        await WakelockPlus.disable();

      }

    } catch (error) {

      debugPrint('Screen awake error: $error');

    }
  }

  // Start the exercise timer
  void startTimer() {

    if (isRunning || isCompleted || isSaving) {
      return;
    }

    setState(() {

      isRunning = true;
      hasStarted = true;

    });

    setScreenAwake(true);

    timer = Timer.periodic(

      const Duration(seconds: 1),

          (currentTimer) {

        if (!mounted) {

          currentTimer.cancel();

          return;
        }

        if (remainingSeconds > 1) {

          setState(() {

            remainingSeconds--;

          });

        } else {

          // Move to the next exercise
          if (currentExercise < exerciseNames.length - 1) {

            setState(() {

              currentExercise++;

              remainingSeconds =
              exerciseDurations[currentExercise];

            });

          } else {

            // Complete the stretching session
            currentTimer.cancel();

            setState(() {

              remainingSeconds = 0;
              isRunning = false;
              isCompleted = true;

            });

            setScreenAwake(false);

            // Save the completed session automatically
            saveStretchSession();

          }
        }
      },
    );
  }

  // Calculate total exercise duration
  int getTotalDuration() {

    int totalDuration = 0;

    for (int duration in exerciseDurations) {

      totalDuration = totalDuration + duration;

    }

    return totalDuration;

  }

  // Save the completed session to SQLite
  Future<void> saveStretchSession() async {

    if (!isCompleted || isSaving || isSaved) {
      return;
    }

    setState(() {

      isSaving = true;

    });

    try {

      int totalDuration = getTotalDuration();

      await DatabaseService.instance.addBreakLog(

        'Guided Stretch',
        totalDuration,

      );

      if (!mounted) {
        return;
      }

      setState(() {

        isSaved = true;

      });

      debugPrint(
        'Guided Stretch saved successfully: '
            '$totalDuration seconds',
      );

      ScaffoldMessenger.of(context).showSnackBar(

        const SnackBar(

          content: Text(
            'Stretch session saved successfully!',
          ),

        ),
      );

    } catch (error) {

      debugPrint('Stretch saving error: $error');

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(

        const SnackBar(

          content: Text(
            'Unable to save stretch session. Please retry.',
          ),

        ),
      );

    } finally {

      if (mounted) {

        setState(() {

          isSaving = false;

        });
      }
    }
  }

  // Pause the exercise timer
  void pauseTimer() {

    timer?.cancel();

    setScreenAwake(false);

    setState(() {

      isRunning = false;

    });
  }

  // Reset the stretching session
  void resetTimer() {

    if (isSaving) {
      return;
    }

    timer?.cancel();

    setScreenAwake(false);

    setState(() {

      currentExercise = 0;

      remainingSeconds = exerciseDurations[0];

      isRunning = false;
      isCompleted = false;
      hasStarted = false;

      isSaving = false;
      isSaved = false;

    });
  }

  // Handle the main timer button
  void handleTimerButton() {

    if (isSaving) {

      return;

    } else if (isCompleted && !isSaved) {

      saveStretchSession();

    } else if (isCompleted) {

      resetTimer();

      startTimer();

    } else if (isRunning) {

      pauseTimer();

    } else {

      startTimer();

    }
  }

  // Get the timer button text
  String getButtonText() {

    if (isSaving) {

      return 'Saving...';

    } else if (isCompleted && !isSaved) {

      return 'Retry Save';

    } else if (isCompleted) {

      return 'Start Again';

    } else if (isRunning) {

      return 'Pause';

    } else if (hasStarted) {

      return 'Resume';

    } else {

      return 'Start Stretch';

    }
  }

  // Get the timer button icon
  IconData getButtonIcon() {

    if (isSaving) {

      return Icons.hourglass_empty;

    } else if (isCompleted && !isSaved) {

      return Icons.save_outlined;

    } else if (isCompleted) {

      return Icons.replay_rounded;

    } else if (isRunning) {

      return Icons.pause_rounded;

    } else {

      return Icons.play_arrow_rounded;

    }
  }

  // Get the completion message
  String getCompletionMessage() {

    if (isSaving) {

      return 'Saving your stretching session...';

    } else if (isSaved) {

      return 'Your stretching session has been saved to History.';

    } else {

      return 'Unable to save your session. Please select Retry Save.';

    }
  }

  // Release timer resources
  @override
  void dispose() {

    timer?.cancel();

    setScreenAwake(false);

    super.dispose();

  }

  // Build the guided stretch screen
  @override
  Widget build(BuildContext context) {

    final mainColor = Theme.of(context).colorScheme.primary;

    return PopScope(

      canPop: !isSaving,

      child: Scaffold(

        appBar: AppBar(

          title: const Text('Guided Stretch'),

          centerTitle: true,

        ),

        body: SafeArea(

          child: SingleChildScrollView(

            padding: const EdgeInsets.all(24),

            child: Column(

              children: [

                const SizedBox(height: 20),

                // Display exercise number
                Text(

                  'Exercise ${currentExercise + 1} '
                      'of ${exerciseNames.length}',

                  style: TextStyle(

                    fontSize: 16,
                    color: mainColor,
                    fontWeight: FontWeight.bold,

                  ),
                ),

                const SizedBox(height: 25),

                // Display exercise icon
                Container(

                  width: 140,
                  height: 140,

                  decoration: BoxDecoration(

                    color: mainColor.withValues(alpha: 0.10),

                    borderRadius: BorderRadius.circular(30),

                  ),

                  child: Icon(

                    isCompleted
                        ? Icons.check_circle_outline_rounded
                        : Icons.accessibility_new_rounded,

                    size: 85,
                    color: mainColor,

                  ),
                ),

                const SizedBox(height: 20),

                // Display exercise name
                Text(

                  isCompleted
                      ? 'Well Done!'
                      : exerciseNames[currentExercise],

                  textAlign: TextAlign.center,

                  style: const TextStyle(

                    fontSize: 26,
                    fontWeight: FontWeight.bold,

                  ),
                ),

                const SizedBox(height: 10),

                // Display exercise instructions
                Text(

                  isCompleted
                      ? 'You have completed your stretching session.'
                      : exerciseInstructions[currentExercise],

                  textAlign: TextAlign.center,

                  style: const TextStyle(

                    fontSize: 16,

                  ),
                ),

                const SizedBox(height: 35),

                // Display circular countdown timer
                SizedBox(

                  width: 220,
                  height: 220,

                  child: Stack(

                    alignment: Alignment.center,

                    children: [

                      SizedBox(

                        width: 220,
                        height: 220,

                        child: CircularProgressIndicator(

                          value: remainingSeconds /
                              exerciseDurations[currentExercise],

                          strokeWidth: 12,

                          color: mainColor,

                          backgroundColor:
                          mainColor.withValues(alpha: 0.15),

                        ),
                      ),

                      Column(

                        mainAxisAlignment:
                        MainAxisAlignment.center,

                        children: [

                          Text(

                            '00:${remainingSeconds.toString().padLeft(2, '0')}',

                            style: const TextStyle(

                              fontSize: 48,
                              fontWeight: FontWeight.bold,

                            ),
                          ),

                          Text(

                            isCompleted
                                ? 'Completed'
                                : 'Seconds Left',

                          ),

                        ],
                      ),

                    ],
                  ),
                ),

                const SizedBox(height: 35),

                // Display start, pause and resume button
                SizedBox(

                  width: double.infinity,
                  height: 55,

                  child: FilledButton.icon(

                    onPressed:
                    isSaving ? null : handleTimerButton,

                    icon: Icon(

                      getButtonIcon(),

                    ),

                    label: Text(

                      getButtonText(),

                      style: const TextStyle(

                        fontSize: 17,

                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                // Display reset button
                SizedBox(

                  width: double.infinity,
                  height: 50,

                  child: OutlinedButton.icon(

                    onPressed:
                    isSaving || (isCompleted && !isSaved)
                        ? null
                        : resetTimer,

                    icon: const Icon(

                      Icons.refresh_rounded,

                    ),

                    label: const Text(

                      'Reset',

                      style: TextStyle(

                        fontSize: 16,

                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Display screen awake status
                Container(

                  width: double.infinity,

                  padding: const EdgeInsets.all(16),

                  decoration: BoxDecoration(

                    color: mainColor.withValues(alpha: 0.08),

                    borderRadius: BorderRadius.circular(16),

                  ),

                  child: Row(

                    children: [

                      Icon(

                        Icons.phone_android_rounded,

                        color: mainColor,
                        size: 28,

                      ),

                      const SizedBox(width: 12),

                      const Expanded(

                        child: Text(

                          'Keep Screen Awake',

                          style: TextStyle(

                            fontSize: 15,
                            fontWeight: FontWeight.w500,

                          ),
                        ),
                      ),

                      Text(

                        isRunning ? 'ON' : 'OFF',

                        style: TextStyle(

                          fontWeight: FontWeight.bold,

                          color: isRunning
                              ? mainColor
                              : Colors.grey,

                        ),
                      ),

                    ],
                  ),
                ),

                const SizedBox(height: 25),

                // Display session completion information
                if (isCompleted)

                  Container(

                    width: double.infinity,

                    padding: const EdgeInsets.all(20),

                    decoration: BoxDecoration(

                      color: mainColor.withValues(alpha: 0.10),

                      borderRadius: BorderRadius.circular(16),

                    ),

                    child: Column(

                      children: [

                        Icon(

                          isSaved
                              ? Icons.emoji_events_rounded
                              : Icons.info_outline,

                          size: 45,

                          color: mainColor,

                        ),

                        const SizedBox(height: 10),

                        const Text(

                          'Stretching Session Completed!',

                          textAlign: TextAlign.center,

                          style: TextStyle(

                            fontSize: 18,
                            fontWeight: FontWeight.bold,

                          ),
                        ),

                        const SizedBox(height: 8),

                        Text(

                          'Total Duration: ${getTotalDuration()} seconds',

                          textAlign: TextAlign.center,

                        ),

                        const SizedBox(height: 8),

                        // Display database saving status
                        Text(

                          getCompletionMessage(),

                          textAlign: TextAlign.center,

                        ),

                        const SizedBox(height: 16),

                        // Return after saving the session
                        if (isSaved)

                          SizedBox(

                            width: double.infinity,

                            child: FilledButton.icon(

                              onPressed: () {

                                Navigator.pop(context);

                              },

                              icon: const Icon(
                                Icons.check_circle_outline,
                              ),

                              label: const Text('Done'),

                            ),
                          ),

                      ],
                    ),
                  ),

              ],
            ),
          ),
        ),
      ),
    );
  }
}