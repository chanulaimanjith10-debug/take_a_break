import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

class StretchScreen extends StatefulWidget {
  const StretchScreen({super.key});

  @override
  State<StretchScreen> createState() => _StretchScreenState();
}

class _StretchScreenState extends State<StretchScreen> {

  // ==================== EXERCISE DATA ====================

  final List<String> exerciseNames = [
    'Neck Tilt Left',
    'Neck Tilt Right',
    'Shoulder Rolls',
    'Arm Stretch',
  ];

  final List<String> exerciseInstructions = [
    'Gently tilt your head to the left.',
    'Gently tilt your head to the right.',
    'Slowly roll your shoulders.',
    'Gently stretch your arms forward.',
  ];

  final List<int> exerciseDurations = [
    15,
    15,
    20,
    20,
  ];

  // ==================== TIMER VARIABLES ====================

  int currentExercise = 0;
  int remainingSeconds = 15;

  Timer? timer;

  bool isRunning = false;
  bool isCompleted = false;
  bool hasStarted = false;

  // ==================== SCREEN AWAKE ====================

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

  // ==================== TIMER FUNCTIONS ====================

  void startTimer() {
    if (isRunning || isCompleted) {
      return;
    }

    setState(() {
      isRunning = true;
      hasStarted = true;
    });

    setScreenAwake(true);

    timer = Timer.periodic(
      const Duration(seconds: 1),
          (timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }

        setState(() {
          if (remainingSeconds > 1) {
            remainingSeconds--;
          } else {
            if (currentExercise < exerciseNames.length - 1) {
              currentExercise++;

              remainingSeconds =
              exerciseDurations[currentExercise];
            } else {
              remainingSeconds = 0;
              isRunning = false;
              isCompleted = true;

              timer.cancel();
              setScreenAwake(false);
            }
          }
        });
      },
    );
  }

  void pauseTimer() {
    timer?.cancel();

    setScreenAwake(false);

    setState(() {
      isRunning = false;
    });
  }

  void resetTimer() {
    timer?.cancel();

    setScreenAwake(false);

    setState(() {
      currentExercise = 0;
      remainingSeconds = exerciseDurations[0];

      isRunning = false;
      isCompleted = false;
      hasStarted = false;
    });
  }

  // ==================== BUTTON FUNCTIONS ====================

  void handleTimerButton() {
    if (isCompleted) {
      resetTimer();
      startTimer();
    } else if (isRunning) {
      pauseTimer();
    } else {
      startTimer();
    }
  }

  String getButtonText() {
    if (isCompleted) {
      return 'Start Again';
    } else if (isRunning) {
      return 'Pause';
    } else if (hasStarted) {
      return 'Resume';
    } else {
      return 'Start Stretch';
    }
  }

  IconData getButtonIcon() {
    if (isCompleted) {
      return Icons.replay_rounded;
    } else if (isRunning) {
      return Icons.pause_rounded;
    } else {
      return Icons.play_arrow_rounded;
    }
  }

  // ==================== DISPOSE TIMER ====================

  @override
  void dispose() {
    timer?.cancel();
    setScreenAwake(false);
    super.dispose();
  }

  // ==================== STRETCH SCREEN UI ====================

  @override
  Widget build(BuildContext context) {

    final mainColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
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

              // ==================== EXERCISE NUMBER ====================

              Text(
                'Exercise ${currentExercise + 1} of ${exerciseNames.length}',
                style: TextStyle(
                  fontSize: 16,
                  color: mainColor,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 25),

              // ==================== EXERCISE ICON ====================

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

              // ==================== EXERCISE NAME ====================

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

              // ==================== EXERCISE INSTRUCTIONS ====================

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

              // ==================== CIRCULAR TIMER ====================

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

              // ==================== START AND PAUSE BUTTON ====================

              SizedBox(
                width: double.infinity,
                height: 55,

                child: FilledButton.icon(
                  onPressed: handleTimerButton,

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

              // ==================== RESET BUTTON ====================

              SizedBox(
                width: double.infinity,
                height: 50,

                child: OutlinedButton.icon(
                  onPressed: resetTimer,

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

              // ==================== SCREEN AWAKE STATUS ====================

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

              // ==================== COMPLETION MESSAGE ====================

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
                        Icons.emoji_events_rounded,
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

                      const Text(
                        'Great job! Keep taking regular breaks.',
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}