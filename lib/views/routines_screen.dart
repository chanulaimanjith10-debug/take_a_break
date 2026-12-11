import 'package:material_ui/material_ui.dart';
import '../services/database_service.dart';
import 'stretch_screen.dart';
import 'create_routine_screen.dart';
import 'custom_routine_timer_screen.dart';

class RoutinesScreen extends StatefulWidget {

  const RoutinesScreen({super.key});

  @override
  State<RoutinesScreen> createState() =>
      _RoutinesScreenState();
}

class _RoutinesScreenState extends State<RoutinesScreen> {

  // Store saved routines
  List<Map<String, dynamic>> routines = [];

  bool isLoading = true;
  bool hasError = false;
  bool isDeleting = false;

  // Load routines when screen opens
  @override
  void initState() {

    super.initState();

    loadRoutines();
  }

  // Show message to user
  void showMessage(String message) {

    ScaffoldMessenger.of(context).showSnackBar(

      SnackBar(
        content: Text(message),
      ),

    );
  }

  // Get saved routines from database
  Future<void> loadRoutines() async {

    setState(() {

      isLoading = true;
      hasError = false;

    });

    try {

      // Get routines from SQLite database
      final savedRoutines =
      await DatabaseService.instance.getRoutines();

      if (!mounted) {
        return;
      }

      // Update routines list
      setState(() {

        routines = savedRoutines;

      });

    } catch (error) {

      if (!mounted) {
        return;
      }

      setState(() {

        hasError = true;

      });

    } finally {

      if (mounted) {

        setState(() {

          isLoading = false;

        });
      }
    }
  }

  // Open create routine screen
  Future<void> openCreateRoutine() async {

    final result = await Navigator.push<bool>(

      context,

      MaterialPageRoute(

        builder: (context) =>
        const CreateRoutineScreen(),

      ),
    );

    if (!mounted) {
      return;
    }

    // Refresh routines after saving
    if (result == true) {

      await loadRoutines();

      if (!mounted) {
        return;
      }

      showMessage('Routine saved successfully.');
    }
  }

  // Open edit routine screen
  Future<void> openEditRoutine(
      Map<String, dynamic> routine,
      ) async {

    // Send selected routine to edit screen
    final result = await Navigator.push<bool>(

      context,

      MaterialPageRoute(

        builder: (context) => CreateRoutineScreen(
          routine: routine,
        ),

      ),
    );

    if (!mounted) {
      return;
    }

    // Refresh routines after updating
    if (result == true) {

      await loadRoutines();

      if (!mounted) {
        return;
      }

      showMessage('Routine updated successfully.');
    }
  }

  // Delete selected routine
  Future<void> deleteRoutine(
      Map<String, dynamic> routine,
      ) async {

    // Prevent multiple delete operations
    if (isDeleting) {
      return;
    }

    // Show delete confirmation
    final result = await showDialog<bool>(

      context: context,

      builder: (dialogContext) {

        return AlertDialog(

          icon: const Icon(
            Icons.delete_outline,
            color: Colors.red,
          ),

          title: const Text('Delete Routine?'),

          content: Text(
            'Are you sure you want to delete '
                '${routine['routine_name']}?',
          ),

          actions: [

            // Cancel delete operation
            TextButton(

              onPressed: () {

                Navigator.pop(dialogContext, false);

              },

              child: const Text('Cancel'),

            ),

            // Confirm delete operation
            FilledButton(

              style: FilledButton.styleFrom(

                backgroundColor: Colors.red,

                foregroundColor: Colors.white,

              ),

              onPressed: () {

                Navigator.pop(dialogContext, true);

              },

              child: const Text('Delete'),

            ),

          ],
        );
      },
    );

    if (!mounted) {
      return;
    }

    // Check user confirmation
    if (result == true) {

      setState(() {

        isDeleting = true;

      });

      try {

        // Delete routine from database
        await DatabaseService.instance.deleteRoutine(

          routine['id'].toString(),

        );

        if (!mounted) {
          return;
        }

        // Refresh saved routines
        await loadRoutines();

        if (!mounted) {
          return;
        }

        showMessage('Routine deleted successfully.');

      } catch (error) {

        if (!mounted) {
          return;
        }

        showMessage('Unable to delete routine.');

      } finally {

        if (mounted) {

          setState(() {

            isDeleting = false;

          });
        }
      }
    }
  }

  // Open guided stretch screen
  Future<void> openGuidedStretch() async {

    await Navigator.push(

      context,

      MaterialPageRoute(

        builder: (context) => const StretchScreen(),

      ),
    );

    if (!mounted) {
      return;
    }

    // Reload routines after returning
    await loadRoutines();
  }
  // Open custom routine timer
  Future<void> openCustomRoutine(
      Map<String, dynamic> routine,
      ) async {

    await Navigator.push(

      context,

      MaterialPageRoute(

        builder: (context) => CustomRoutineTimerScreen(
          routine: routine,
        ),

      ),
    );

    if (!mounted) {
      return;
    }

    // Refresh routines after returning
    await loadRoutines();
  }

  @override
  Widget build(BuildContext context) {

    final theme = Theme.of(context);

    final mainColor = theme.colorScheme.primary;

    return RefreshIndicator(

      onRefresh: loadRoutines,

      child: SingleChildScrollView(

        physics: const AlwaysScrollableScrollPhysics(),

        padding: const EdgeInsets.all(20),

        child: Column(

          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            // Display welcome section
            const Text(
              'Time to stretch',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Take a short break and relax your body.',
            ),

            const SizedBox(height: 24),

            // Display guided stretch card
            Container(

              width: double.infinity,

              padding: const EdgeInsets.all(24),

              decoration: BoxDecoration(

                color: mainColor.withValues(alpha: 0.10),

                borderRadius: BorderRadius.circular(24),

              ),

              child: Column(

                crossAxisAlignment: CrossAxisAlignment.start,

                children: [

                  // Display stretching icon
                  Container(

                    width: 70,
                    height: 70,

                    decoration: BoxDecoration(

                      color: mainColor.withValues(
                        alpha: 0.15,
                      ),

                      borderRadius: BorderRadius.circular(20),

                    ),

                    child: Icon(
                      Icons.accessibility_new_rounded,
                      size: 45,
                      color: mainColor,
                    ),
                  ),

                  const SizedBox(height: 18),

                  const Text(
                    'Guided Stretch',
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Relax your neck, shoulders and arms '
                        'with a guided stretching session.',
                  ),

                  const SizedBox(height: 20),

                  // Display routine information
                  Row(

                    children: [

                      Icon(
                        Icons.timer_outlined,
                        color: mainColor,
                        size: 20,
                      ),

                      const SizedBox(width: 6),

                      const Text('70 seconds'),

                      const Spacer(),

                      Icon(
                        Icons.fitness_center,
                        color: mainColor,
                        size: 20,
                      ),

                      const SizedBox(width: 6),

                      const Text('4 exercises'),

                    ],
                  ),

                  const SizedBox(height: 22),

                  // Start guided stretch button
                  SizedBox(

                    width: double.infinity,

                    height: 52,

                    child: FilledButton.icon(

                      onPressed: isDeleting
                          ? null
                          : openGuidedStretch,

                      icon: const Icon(
                        Icons.play_arrow_rounded,
                      ),

                      label: const Text(
                        'Start Stretch',
                        style: TextStyle(
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),

                ],
              ),
            ),

            const SizedBox(height: 30),

            // Display custom routines section
            Row(

              children: [

                const Expanded(

                  child: Text(
                    'My Routines',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                // Create new routine button
                IconButton(

                  onPressed: isDeleting
                      ? null
                      : openCreateRoutine,

                  tooltip: 'Create Routine',

                  icon: Icon(
                    Icons.add_circle_outline,
                    color: mainColor,
                    size: 28,
                  ),
                ),

              ],
            ),

            const SizedBox(height: 12),

            // Display loading indicator
            if (isLoading)

              const Center(

                child: Padding(

                  padding: EdgeInsets.all(30),

                  child: CircularProgressIndicator(),

                ),
              )

            // Display database error
            else if (hasError)

              Center(

                child: Column(

                  children: [

                    const Text(
                      'Unable to load routines.',
                    ),

                    const SizedBox(height: 10),

                    OutlinedButton(

                      onPressed: loadRoutines,

                      child: const Text('Try Again'),

                    ),

                  ],
                ),
              )

            // Display empty routines message
            else if (routines.isEmpty)

                Card(

                  color: theme.cardColor,

                  shape: RoundedRectangleBorder(

                    borderRadius: BorderRadius.circular(20),

                  ),

                  child: Padding(

                    padding: const EdgeInsets.all(26),

                    child: SizedBox(

                      width: double.infinity,

                      child: Column(

                        children: [

                          Icon(
                            Icons.assignment_outlined,
                            size: 55,
                            color: mainColor,
                          ),

                          const SizedBox(height: 16),

                          const Text(
                            'No custom routines yet',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 8),

                          const Text(
                            'Create your own stretching routine '
                                'with your favourite exercises.',
                            textAlign: TextAlign.center,
                          ),

                          const SizedBox(height: 20),

                          // Open create routine screen
                          OutlinedButton.icon(

                            onPressed: isDeleting
                                ? null
                                : openCreateRoutine,

                            icon: const Icon(Icons.add),

                            label: const Text('Create Routine'),

                          ),

                        ],
                      ),
                    ),
                  ),
                )

              // Display saved routines
              else

                Column(

                  children: [

                    for (final routine in routines)

                      Card(

                        color: theme.cardColor,

                        shape: RoundedRectangleBorder(

                          borderRadius:
                          BorderRadius.circular(18),

                        ),

                        child: Padding(

                          padding: const EdgeInsets.all(18),

                          child: Column(

                            children: [

                              // Display routine information
                              Row(

                                children: [

                                  Container(

                                    width: 55,
                                    height: 55,

                                    decoration: BoxDecoration(

                                      color: mainColor.withValues(
                                        alpha: 0.12,
                                      ),

                                      borderRadius:
                                      BorderRadius.circular(16),

                                    ),

                                    child: Icon(
                                      Icons.fitness_center,
                                      color: mainColor,
                                      size: 28,
                                    ),
                                  ),

                                  const SizedBox(width: 14),

                                  Expanded(

                                    child: Column(

                                      crossAxisAlignment:
                                      CrossAxisAlignment.start,

                                      children: [

                                        // Display routine name
                                        Text(
                                          routine['routine_name']
                                              .toString(),

                                          style: const TextStyle(
                                            fontSize: 17,
                                            fontWeight:
                                            FontWeight.bold,
                                          ),
                                        ),

                                        const SizedBox(height: 6),

                                        // Display routine description
                                        Text(

                                          routine['description']
                                              == null ||
                                              routine['description']
                                                  .toString()
                                                  .trim()
                                                  .isEmpty

                                              ? 'Custom stretching routine'

                                              : routine['description']
                                              .toString(),

                                          style: const TextStyle(
                                            fontSize: 13,
                                          ),
                                        ),

                                      ],
                                    ),
                                  ),

                                ],
                              ),

                              const SizedBox(height: 12),

                              const Divider(),
                              // Start custom routine button
                              SizedBox(

                                width: double.infinity,

                                height: 48,

                                child: FilledButton.icon(

                                  onPressed: isDeleting

                                      ? null

                                      : () {

                                    openCustomRoutine(routine);

                                  },

                                  icon: const Icon(
                                    Icons.play_arrow_rounded,
                                  ),

                                  label: const Text('Start Routine'),

                                ),
                              ),

                              const SizedBox(height: 10),

                              // Display routine action buttons
                              Row(

                                mainAxisAlignment:
                                MainAxisAlignment.spaceEvenly,

                                children: [

                                  // Edit routine button
                                  TextButton.icon(

                                    onPressed: isDeleting

                                        ? null

                                        : () {

                                      openEditRoutine(routine);

                                    },

                                    icon: const Icon(
                                      Icons.edit_outlined,
                                    ),

                                    label: const Text('Edit'),

                                  ),

                                  // Delete routine button
                                  TextButton.icon(

                                    style: TextButton.styleFrom(

                                      foregroundColor: Colors.red,

                                    ),

                                    onPressed: isDeleting

                                        ? null

                                        : () {

                                      deleteRoutine(routine);

                                    },

                                    icon: const Icon(
                                      Icons.delete_outline,
                                    ),

                                    label: const Text('Delete'),

                                  ),

                                ],
                              ),

                            ],
                          ),
                        ),
                      ),

                  ],
                ),

            const SizedBox(height: 20),

            // Display stretching tips
            Card(

              color: theme.cardColor,

              shape: RoundedRectangleBorder(

                borderRadius: BorderRadius.circular(18),

              ),

              child: Padding(

                padding: const EdgeInsets.all(18),

                child: Row(

                  children: [

                    Icon(
                      Icons.lightbulb_outline,
                      size: 32,
                      color: mainColor,
                    ),

                    const SizedBox(width: 14),

                    const Expanded(

                      child: Column(

                        crossAxisAlignment:
                        CrossAxisAlignment.start,

                        children: [

                          Text(
                            'Stretching Tip',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          SizedBox(height: 6),

                          Text(
                            'Stretch gently, breathe naturally '
                                'and stop if you feel pain.',
                            style: TextStyle(
                              fontSize: 13,
                            ),
                          ),

                        ],
                      ),
                    ),

                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

          ],
        ),
      ),
    );
  }
}