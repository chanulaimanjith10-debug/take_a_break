import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../services/database_service.dart';

class CustomRoutineTimerScreen extends StatefulWidget {

  // Store selected routine information
  final Map<String, dynamic> routine;

  const CustomRoutineTimerScreen({
    super.key,
    required this.routine,
  });

  @override
  State<CustomRoutineTimerScreen> createState() =>
      _CustomRoutineTimerScreenState();
}

class _CustomRoutineTimerScreenState
    extends State<CustomRoutineTimerScreen> {

  // Store routine exercises
  List<Map<String, dynamic>> exercises = [];

  Timer? timer;

  int currentExercise = 0;
  int remainingSeconds = 0;

  bool isLoading = true;
  bool hasError = false;
  bool isRunning = false;
  bool hasStarted = false;
  bool isCompleted = false;
  bool isSaving = false;
  bool isSaved = false;

  // Load exercises when screen opens
  @override
  void initState() {

    super.initState();

    loadExercises();
  }

  // Show message to user
  void showMessage(String message) {

    ScaffoldMessenger.of(context).showSnackBar(

      SnackBar(
        content: Text(message),
      ),

    );
  }

  // Get exercises from database
  Future<void> loadExercises() async {

    setState(() {

      isLoading = true;
      hasError = false;

    });

    try {

      final savedExercises =
      await DatabaseService.instance.getRoutineSteps(
        widget.routine['id'].toString(),
      );

      if (!mounted) {
        return;
      }

      // Check if routine has exercises
      if (savedExercises.isEmpty) {

        setState(() {

          exercises = [];
          remainingSeconds = 0;

        });

      } else {

        setState(() {

          exercises = savedExercises;

          currentExercise = 0;

          remainingSeconds =
          exercises[0]['duration'] as int;

        });
      }

    } catch (error) {

      if (!mounted) {
        return;
      }

      setState(() {

        hasError = true;

      });

      debugPrint('Load exercises error: $error');

    } finally {

      if (mounted) {

        setState(() {

          isLoading = false;

        });
      }
    }
  }

  // Calculate total routine duration
  int getTotalDuration() {

    int total = 0;

    for (final exercise in exercises) {

      total = total + (exercise['duration'] as int);
    }

    return total;
  }

  // Calculate completed exercise duration
  int getCompletedDuration() {

    if (isCompleted) {

      return getTotalDuration();
    }

    int completedDuration = 0;

    for (int i = 0; i < currentExercise; i++) {

      completedDuration =
          completedDuration +
              (exercises[i]['duration'] as int);
    }

    if (exercises.isNotEmpty) {

      completedDuration =
          completedDuration +
              (exercises[currentExercise]['duration'] as int) -
              remainingSeconds;
    }

    return completedDuration;
  }

  // Calculate overall routine progress
  double getRoutineProgress() {

    int totalDuration = getTotalDuration();

    if (totalDuration == 0) {

      return 0.0;

    } else {

      return getCompletedDuration() / totalDuration;
    }
  }

  // Keep screen awake during exercise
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

  // Format seconds into minutes and seconds
  String formatTime(int seconds) {

    int minutes = seconds ~/ 60;

    int remaining = seconds % 60;

    String minuteText =
    minutes.toString().padLeft(2, '0');

    String secondText =
    remaining.toString().padLeft(2, '0');

    return '$minuteText:$secondText';
  }

  // Start or resume routine timer
  void startTimer() {

    if (isRunning ||
        isCompleted ||
        isSaving ||
        exercises.isEmpty) {

      return;
    }

    setState(() {

      isRunning = true;
      hasStarted = true;

    });

    setScreenAwake(true);

    // Run countdown every second
    timer = Timer.periodic(

      const Duration(seconds: 1),

          (currentTimer) {

        if (!mounted) {

          currentTimer.cancel();
          return;
        }

        // Reduce remaining time
        if (remainingSeconds > 1) {

          setState(() {

            remainingSeconds--;

          });

        } else {

          // Move to next exercise
          if (currentExercise < exercises.length - 1) {

            setState(() {

              currentExercise++;

              remainingSeconds =
              exercises[currentExercise]['duration']
              as int;

            });

          } else {

            // Complete the routine
            currentTimer.cancel();

            setState(() {

              remainingSeconds = 0;
              isRunning = false;
              isCompleted = true;

            });

            setScreenAwake(false);

            completeRoutine();
          }
        }
      },
    );
  }

  // Pause routine timer
  void pauseTimer() {

    timer?.cancel();

    setScreenAwake(false);

    setState(() {

      isRunning = false;

    });
  }

  // Reset routine timer
  void resetTimer() {

    if (isSaving || exercises.isEmpty) {
      return;
    }

    timer?.cancel();

    setScreenAwake(false);

    setState(() {

      currentExercise = 0;

      remainingSeconds =
      exercises[0]['duration'] as int;

      isRunning = false;
      hasStarted = false;
      isCompleted = false;
      isSaved = false;

    });
  }

  // Save completed routine to history
  Future<void> completeRoutine() async {

    if (!isCompleted || isSaving || isSaved) {
      return;
    }

    setState(() {

      isSaving = true;

    });

    try {

      // Save completed session
      await DatabaseService.instance.addBreakLog(

        'Custom Routine',

        getTotalDuration(),

      );

      if (!mounted) {
        return;
      }

      setState(() {

        isSaved = true;

      });

      // Play completion alert
      try {

        await SystemSound.play(
          SystemSoundType.alert,
        );

      } catch (error) {

        debugPrint('Sound error: $error');
      }

      if (!mounted) {
        return;
      }

      // Show routine completion message
      await showDialog<void>(

        context: context,

        barrierDismissible: false,

        builder: (dialogContext) {

          return AlertDialog(

            icon: const Icon(
              Icons.check_circle_outline,
              color: Colors.green,
              size: 50,
            ),

            title: const Text(
              'Routine Completed!',
            ),

            content: Text(

              'Well done! You completed '
                  '${widget.routine['routine_name']}.\n\n'
                  'Your session has been saved to history.',

            ),

            actions: [

              FilledButton(

                onPressed: () {

                  Navigator.pop(dialogContext);

                },

                child: const Text('Done'),

              ),

            ],
          );
        },
      );

    } catch (error) {

      if (!mounted) {
        return;
      }

      debugPrint('Save routine error: $error');

      showMessage(
        'Unable to save routine. Please try again.',
      );

    } finally {

      if (mounted) {

        setState(() {

          isSaving = false;

        });
      }
    }
  }

  // Handle main timer button
  void handleTimerButton() {

    if (isSaving) {
      return;
    }

    if (isCompleted) {

      if (isSaved) {

        resetTimer();

        startTimer();

      } else {

        completeRoutine();
      }

    } else if (isRunning) {

      pauseTimer();

    } else {

      startTimer();
    }
  }

  // Get main button text
  String getButtonText() {

    if (isSaving) {

      if (isSaved) {

        return 'Routine Completed';

      } else {

        return 'Saving Session...';
      }

    } else if (isCompleted) {

      if (isSaved) {

        return 'Start Again';

      } else {

        return 'Retry Save';
      }

    } else if (isRunning) {

      return 'Pause';

    } else if (hasStarted) {

      return 'Resume';

    } else {

      return 'Start Routine';
    }
  }

  // Get main button icon
  IconData getButtonIcon() {

    if (isCompleted) {

      if (isSaved) {

        return Icons.replay;

      } else {

        return Icons.save_outlined;
      }

    } else if (isRunning) {

      return Icons.pause;

    } else {

      return Icons.play_arrow_rounded;
    }
  }

  // Stop timer when screen closes
  @override
  void dispose() {

    timer?.cancel();

    setScreenAwake(false);

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    final theme = Theme.of(context);

    final mainColor = theme.colorScheme.primary;

    return PopScope(

      canPop: !isSaving,

      child: Scaffold(

        appBar: AppBar(

          title: Text(
            widget.routine['routine_name'].toString(),
          ),

          centerTitle: true,

        ),

        body: SafeArea(

          // Display loading indicator
          child: isLoading

              ? const Center(
            child: CircularProgressIndicator(),
          )

          // Display database error
              : hasError

              ? Center(

            child: Column(

              mainAxisAlignment:
              MainAxisAlignment.center,

              children: [

                const Text(
                  'Unable to load exercises.',
                ),

                const SizedBox(height: 15),

                OutlinedButton(

                  onPressed: loadExercises,

                  child: const Text('Try Again'),

                ),

              ],
            ),
          )

          // Display empty routine message
              : exercises.isEmpty

              ? const Center(

            child: Text(
              'No exercises available.',
            ),

          )

              : SingleChildScrollView(

            padding: const EdgeInsets.all(24),

            child: Column(

              children: [

                // Display current exercise number
                Text(

                  isCompleted

                      ? 'All exercises completed'

                      : 'Exercise '
                      '${currentExercise + 1} '
                      'of ${exercises.length}',

                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(height: 15),

                // Display overall routine progress
                LinearProgressIndicator(

                  value: getRoutineProgress(),

                  minHeight: 8,

                  borderRadius:
                  BorderRadius.circular(10),

                ),

                const SizedBox(height: 30),

                // Display exercise icon
                Container(

                  width: 110,
                  height: 110,

                  decoration: BoxDecoration(

                    color: mainColor.withValues(
                      alpha: 0.12,
                    ),

                    shape: BoxShape.circle,

                  ),

                  child: Icon(

                    isCompleted

                        ? Icons.check_circle_outline

                        : Icons.accessibility_new,

                    size: 65,

                    color: mainColor,

                  ),
                ),

                const SizedBox(height: 20),

                // Display current exercise name
                Text(

                  isCompleted

                      ? 'Well Done!'

                      : exercises[currentExercise]
                  ['exercise_name']
                      .toString(),

                  textAlign: TextAlign.center,

                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                // Display exercise instruction
                Text(

                  isCompleted

                      ? 'You completed your routine.'

                      : 'Perform the exercise gently.',

                  textAlign: TextAlign.center,

                ),

                const SizedBox(height: 30),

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

                        child:
                        CircularProgressIndicator(

                          value: isCompleted

                              ? 0.0

                              : remainingSeconds /
                              (exercises[
                              currentExercise]
                              ['duration']
                              as int),

                          strokeWidth: 10,

                          backgroundColor:
                          mainColor.withValues(
                            alpha: 0.12,
                          ),

                          color: mainColor,

                          strokeCap: StrokeCap.round,

                        ),
                      ),

                      Column(

                        mainAxisAlignment:
                        MainAxisAlignment.center,

                        children: [

                          // Display remaining time
                          Text(

                            formatTime(
                              remainingSeconds,
                            ),

                            style: const TextStyle(
                              fontSize: 48,
                              fontWeight:
                              FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 5),

                          const Text(
                            'Remaining time',
                          ),

                        ],
                      ),

                    ],
                  ),
                ),

                const SizedBox(height: 35),

                // Display start and pause button
                SizedBox(

                  width: double.infinity,

                  height: 55,

                  child: FilledButton.icon(

                    onPressed: isSaving

                        ? null

                        : handleTimerButton,

                    icon: Icon(getButtonIcon()),

                    label: Text(

                      getButtonText(),

                      style: const TextStyle(
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Display reset button
                SizedBox(

                  width: double.infinity,

                  height: 52,

                  child: OutlinedButton.icon(

                    onPressed: isSaving

                        ? null

                        : resetTimer,

                    icon: const Icon(
                      Icons.restart_alt,
                    ),

                    label: const Text('Reset'),

                  ),
                ),

                const SizedBox(height: 20),

                // Display screen awake information
                Row(

                  mainAxisAlignment:
                  MainAxisAlignment.center,

                  children: [

                    Icon(

                      isRunning

                          ? Icons.visibility_outlined

                          : Icons.visibility_off_outlined,

                      color: mainColor,

                      size: 20,

                    ),

                    const SizedBox(width: 8),

                    Text(

                      isRunning

                          ? 'Screen awake: ON'

                          : 'Screen awake: OFF',

                    ),

                  ],
                ),

                const SizedBox(height: 25),

                // Display routine information
                Card(

                  child: Padding(

                    padding: const EdgeInsets.all(18),

                    child: Column(

                      crossAxisAlignment:
                      CrossAxisAlignment.start,

                      children: [

                        Row(

                          children: [

                            Icon(
                              Icons.fitness_center,
                              color: mainColor,
                            ),

                            const SizedBox(width: 10),

                            const Text(

                              'Routine Information',

                              style: TextStyle(
                                fontSize: 17,
                                fontWeight:
                                FontWeight.bold,
                              ),
                            ),

                          ],
                        ),

                        const SizedBox(height: 15),

                        Text(
                          '${exercises.length} exercises',
                        ),

                        const SizedBox(height: 8),

                        Text(
                          'Total Duration: '
                              '${getTotalDuration()} seconds',
                        ),

                        const SizedBox(height: 8),

                        Text(
                          'Completed: '
                              '${getCompletedDuration()} seconds',
                        ),

                        const SizedBox(height: 12),

                        const Text(
                          'Stretch gently and stop '
                              'if you feel any pain.',
                        ),

                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                // Display completed session status
                if (isCompleted)

                  Container(

                    width: double.infinity,

                    padding:
                    const EdgeInsets.all(16),

                    decoration: BoxDecoration(

                      color: mainColor.withValues(
                        alpha: 0.10,
                      ),

                      borderRadius:
                      BorderRadius.circular(16),

                    ),

                    child: Text(

                      isSaved

                          ? 'Session saved to history.'

                          : isSaving

                          ? 'Saving session...'

                          : 'Session not saved. '
                          'Please retry.',

                      textAlign: TextAlign.center,

                      style: TextStyle(
                        color: mainColor,
                        fontWeight: FontWeight.bold,
                      ),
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