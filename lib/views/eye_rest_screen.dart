import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../services/database_service.dart';

// Eye rest screen
class EyeRestScreen extends StatefulWidget {

  const EyeRestScreen({super.key});

  @override
  State<EyeRestScreen> createState() {
    return _EyeRestScreenState();
  }
}

class _EyeRestScreenState extends State<EyeRestScreen> {

  // Timer variables
  final int totalSeconds = 20;

  int remainingSeconds = 20;

  Timer? timer;

  bool isRunning = false;
  bool isCompleted = false;
  bool isSaving = false;

  // Start or resume timer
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

  // Pause timer
  void pauseTimer() {

    timer?.cancel();

    setState(() {
      isRunning = false;
    });
  }

  // Reset timer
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

  // Complete eye rest and save record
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

    } catch (e) {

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

  // Get timer button text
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

  // Handle timer button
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

  // Release timer resources
  @override
  void dispose() {

    timer?.cancel();

    super.dispose();
  }

  // Eye rest user interface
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

              // Eye rest heading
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
                style: TextStyle(fontSize: 16),
              ),

              const SizedBox(height: 40),

              // Circular countdown timer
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

                        value:
                        remainingSeconds / totalSeconds,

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

              // Start pause and resume button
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

              // Reset button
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

              // Eye rest information card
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