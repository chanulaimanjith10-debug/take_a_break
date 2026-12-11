import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../services/database_service.dart';

class EyeRestScreen extends StatefulWidget {

  const EyeRestScreen({super.key});

  @override
  State<EyeRestScreen> createState() {
    return _EyeRestScreenState();
  }
}

class _EyeRestScreenState extends State<EyeRestScreen> {

  // ==================== TIMER VARIABLES ====================

  final int totalSeconds = 20;

  int remainingSeconds = 20;

  Timer? timer;

  bool isRunning = false;
  bool isCompleted = false;
  bool isSaving = false;

  // ==================== TIMER FUNCTIONS ====================

  void startTimer() {

    if (isRunning || isCompleted || isSaving) {
      return;
    }

    setState(() {
      isRunning = true;
    });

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

          currentTimer.cancel();

          setState(() {
            remainingSeconds = 0;
            isRunning = false;
            isCompleted = true;
          });

          completeEyeRest();
        }
      },
    );
  }

  void pauseTimer() {

    timer?.cancel();

    setState(() {
      isRunning = false;
    });
  }

  void resetTimer() {

    if (isSaving) {
      return;
    }

    timer?.cancel();

    setState(() {
      remainingSeconds = totalSeconds;
      isRunning = false;
      isCompleted = false;
    });
  }

  // ==================== SAVE COMPLETED EYE REST ====================

  Future<void> completeEyeRest() async {

    setState(() {
      isSaving = true;
    });

    try {

      await DatabaseService.instance.addBreakLog(
        'Eye Rest',
        totalSeconds,
      );

      if (!mounted) {
        return;
      }

      SystemSound.play(SystemSoundType.alert);

      await showDialog<void>(
        context: context,

        builder: (dialogContext) {

          return AlertDialog(

            icon: const Icon(
              Icons.check_circle_outline,
              size: 48,
              color: Colors.green,
            ),

            title: const Text('Eyes Rested!'),

            content: const Text(
              'Great job! Your eye rest has been saved '
                  'to your break history.',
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

    } catch (error) {

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(

        const SnackBar(

          content: Text(
            'Unable to save eye rest record.',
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

  // ==================== BUTTON FUNCTIONS ====================

  String getButtonText() {

    if (isCompleted) {

      return 'Start Again';

    } else if (isRunning) {

      return 'Pause';

    } else if (remainingSeconds < totalSeconds) {

      return 'Resume';

    } else {

      return 'Start Eye Rest';

    }
  }

  void handleTimerButton() {

    if (isSaving) {
      return;
    }

    if (isCompleted) {

      resetTimer();
      startTimer();

    } else if (isRunning) {

      pauseTimer();

    } else {

      startTimer();

    }
  }

  // ==================== DISPOSE TIMER ====================

  @override
  void dispose() {

    timer?.cancel();

    super.dispose();
  }

  // ==================== EYE REST SCREEN UI ====================

  @override
  Widget build(BuildContext context) {

    final theme = Theme.of(context);

    final mainColor = theme.colorScheme.primary;

    return Scaffold(

      appBar: AppBar(
        title: const Text('Eye Rest'),
      ),

      body: SafeArea(

        child: SingleChildScrollView(

          padding: const EdgeInsets.all(24),

          child: Column(

            children: [

              const SizedBox(height: 16),

              // ==================== EYE REST HEADING ====================

              Icon(
                Icons.visibility_outlined,
                size: 48,
                color: mainColor,
              ),

              const SizedBox(height: 16),

              Text(

                '20-20-20 Rule',

                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: mainColor,
                ),
              ),

              const SizedBox(height: 12),

              const Text(

                'Every 20 minutes, look at something '
                    '20 feet away for 20 seconds.',

                textAlign: TextAlign.center,

                style: TextStyle(
                  fontSize: 16,
                ),
              ),

              const SizedBox(height: 40),

              // ==================== CIRCULAR COUNTDOWN TIMER ====================

              SizedBox(

                width: 230,
                height: 230,

                child: Stack(

                  alignment: Alignment.center,

                  children: [

                    SizedBox(

                      width: 230,
                      height: 230,

                      child: CircularProgressIndicator(

                        value: remainingSeconds / totalSeconds,

                        strokeWidth: 10,

                        backgroundColor:
                        theme.colorScheme.primaryContainer,

                        color: mainColor,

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

                        const SizedBox(height: 8),

                        Text(

                          isCompleted
                              ? 'Completed!'
                              : 'Eye rest time',

                          style: const TextStyle(
                            fontSize: 16,
                          ),
                        ),

                      ],
                    ),

                  ],
                ),
              ),

              const SizedBox(height: 40),

              // ==================== START PAUSE AND RESUME BUTTON ====================

              SizedBox(

                width: double.infinity,
                height: 54,

                child: FilledButton.icon(

                  onPressed: isSaving
                      ? null
                      : handleTimerButton,

                  icon: Icon(

                    isRunning
                        ? Icons.pause
                        : Icons.play_arrow,

                  ),

                  label: Text(

                    getButtonText(),

                    style: const TextStyle(
                      fontSize: 16,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // ==================== RESET BUTTON ====================

              SizedBox(

                width: double.infinity,
                height: 50,

                child: OutlinedButton.icon(

                  onPressed: isSaving
                      ? null
                      : resetTimer,

                  icon: const Icon(Icons.refresh),

                  label: const Text('Reset'),

                ),
              ),

              const SizedBox(height: 28),

              // ==================== EYE REST INFORMATION CARD ====================

              Card(

                child: Padding(

                  padding: const EdgeInsets.all(18),

                  child: Row(

                    children: [

                      Icon(
                        Icons.info_outline,
                        color: mainColor,
                        size: 30,
                      ),

                      const SizedBox(width: 14),

                      const Expanded(

                        child: Column(

                          crossAxisAlignment:
                          CrossAxisAlignment.start,

                          children: [

                            Text(

                              'Relax your eyes',

                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            SizedBox(height: 6),

                            Text(
                              'Look away from your screen '
                                  'and blink naturally.',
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
        ),
      ),
    );
  }
}