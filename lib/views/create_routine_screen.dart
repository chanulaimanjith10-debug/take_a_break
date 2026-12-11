import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../services/database_service.dart';

class CreateRoutineScreen extends StatefulWidget {

  // Store selected routine information
  final Map<String, dynamic>? routine;

  const CreateRoutineScreen({
    super.key,
    this.routine,
  });

  @override
  State<CreateRoutineScreen> createState() =>
      _CreateRoutineScreenState();
}

class _CreateRoutineScreenState
    extends State<CreateRoutineScreen> {

  // Create text controllers
  final nameController = TextEditingController();
  final descriptionController = TextEditingController();
  final exerciseController = TextEditingController();
  final durationController = TextEditingController();

  // Store routine exercises
  final List<Map<String, dynamic>> exercises = [];

  bool isEditing = false;
  bool isSaving = false;
  bool isLoading = false;
  bool hasChanges = false;
  bool hasError = false;
  bool canLeave = false;

  // Check if user is editing a routine
  @override
  void initState() {

    super.initState();

    if (widget.routine != null) {

      isEditing = true;

      loadRoutine();
    }
  }

  // Load existing routine information
  Future<void> loadRoutine() async {

    setState(() {

      isLoading = true;
      hasError = false;

    });

    try {

      final routine = widget.routine!;

      final savedExercises =
      await DatabaseService.instance.getRoutineSteps(
        routine['id'].toString(),
      );

      if (!mounted) {
        return;
      }

      // Display saved routine details
      nameController.text =
          routine['routine_name'].toString();

      descriptionController.text =
          routine['description']?.toString() ?? '';

      // Display saved exercises
      setState(() {

        exercises.clear();

        for (final exercise in savedExercises) {

          exercises.add({
            'exercise_name': exercise['exercise_name'],
            'duration': exercise['duration'],
          });
        }

        hasChanges = false;

      });

    } catch (error) {

      if (!mounted) {
        return;
      }

      setState(() {

        hasError = true;

      });

      showMessage('Unable to load routine.');

    } finally {

      if (mounted) {

        setState(() {

          isLoading = false;

        });
      }
    }
  }

  // Show message to user
  void showMessage(String message) {

    ScaffoldMessenger.of(context).showSnackBar(

      SnackBar(
        content: Text(message),
      ),

    );
  }

  // Track unsaved changes
  void markChanges(String value) {

    hasChanges = true;
  }

  // Add exercise to routine
  void addExercise() {

    String exerciseName =
    exerciseController.text.trim();

    int? duration =
    int.tryParse(durationController.text);

    // Validate exercise name
    if (exerciseName.isEmpty) {

      showMessage('Please enter an exercise name.');
      return;
    }

    // Validate exercise duration
    if (duration == null || duration <= 0) {

      showMessage('Please enter a valid duration.');
      return;
    }

    // Add exercise to list
    setState(() {

      exercises.add({
        'exercise_name': exerciseName,
        'duration': duration,
      });

      hasChanges = true;

    });

    // Clear exercise input fields
    exerciseController.clear();
    durationController.clear();
  }

  // Remove selected exercise
  void removeExercise(int index) {

    setState(() {

      exercises.removeAt(index);

      hasChanges = true;

    });
  }

  // Calculate total routine duration
  int getTotalDuration() {

    int total = 0;

    for (final exercise in exercises) {

      total = total + (exercise['duration'] as int);
    }

    return total;
  }

  // Close screen safely
  void closeScreen(bool result) {

    setState(() {

      canLeave = true;

    });

    WidgetsBinding.instance.addPostFrameCallback((_) {

      if (mounted) {

        Navigator.pop(context, result);
      }
    });
  }

  // Save or update routine
  Future<void> saveRoutine() async {

    if (isSaving || isLoading || hasError) {
      return;
    }

    String routineName =
    nameController.text.trim();

    String description =
    descriptionController.text.trim();

    // Validate routine name
    if (routineName.isEmpty) {

      showMessage('Please enter a routine name.');
      return;
    }

    // Check if exercises are available
    if (exercises.isEmpty) {

      showMessage('Please add at least one exercise.');
      return;
    }

    // Check for an unfinished exercise
    if (exerciseController.text.trim().isNotEmpty ||
        durationController.text.trim().isNotEmpty) {

      showMessage(
        'Please add or clear the current exercise.',
      );

      return;
    }

    setState(() {

      isSaving = true;

    });

    try {

      // Update existing routine
      if (isEditing) {

        await DatabaseService.instance.updateRoutine(

          widget.routine!['id'].toString(),

          routineName,

          description,

          exercises,

        );

      } else {

        // Save new routine
        await DatabaseService.instance.addRoutine(

          routineName,

          description,

          exercises,

        );
      }

      if (!mounted) {
        return;
      }

      // Clear unsaved changes
      hasChanges = false;

      // Return to routines screen
      closeScreen(true);

    } catch (error) {

      if (!mounted) {
        return;
      }

      showMessage('Unable to save routine.');

    } finally {

      if (mounted) {

        setState(() {

          isSaving = false;

        });
      }
    }
  }

  // Show warning before leaving screen
  Future<void> confirmExit() async {

    if (isSaving || canLeave) {
      return;
    }

    // Leave screen if there are no changes
    if (!hasChanges) {

      closeScreen(false);
      return;
    }

    // Ask user before discarding changes
    final result = await showDialog<bool>(

      context: context,

      builder: (dialogContext) {

        return AlertDialog(

          icon: const Icon(
            Icons.warning_amber_rounded,
          ),

          title: const Text('Discard changes?'),

          content: const Text(
            'You have unsaved changes. '
                'If you leave this screen, '
                'your changes will be lost.',
          ),

          actions: [

            TextButton(

              onPressed: () {

                Navigator.pop(dialogContext, false);

              },

              child: const Text('Keep Editing'),

            ),

            FilledButton(

              onPressed: () {

                Navigator.pop(dialogContext, true);

              },

              child: const Text('Discard'),

            ),

          ],
        );
      },
    );

    if (!mounted) {
      return;
    }

    // Discard changes and close screen
    if (result == true) {

      closeScreen(false);
    }
  }

  // Release text controllers
  @override
  void dispose() {

    nameController.dispose();
    descriptionController.dispose();
    exerciseController.dispose();
    durationController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    final theme = Theme.of(context);

    final mainColor = theme.colorScheme.primary;

    return PopScope(

      canPop: canLeave,

      // Handle device back button
      onPopInvokedWithResult: (didPop, result) {

        if (!didPop) {

          confirmExit();
        }
      },

      child: Scaffold(

        // Display screen header
        appBar: AppBar(

          title: Text(
            isEditing ? 'Edit Routine' : 'Create Routine',
          ),

          centerTitle: true,

          leading: IconButton(

            onPressed: isSaving ? null : confirmExit,

            icon: const Icon(Icons.arrow_back),

          ),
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

                const Text(
                  'Unable to load routine.',
                ),

                const SizedBox(height: 12),

                OutlinedButton(

                  onPressed: loadRoutine,

                  child: const Text('Try Again'),

                ),

              ],
            ),
          )

              : SingleChildScrollView(

            padding: const EdgeInsets.all(20),

            child: Column(

              crossAxisAlignment:
              CrossAxisAlignment.start,

              children: [

                // Display welcome section
                Text(

                  isEditing
                      ? 'Update your routine'
                      : 'Build your routine',

                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(

                  isEditing
                      ? 'Make changes to your stretching routine.'
                      : 'Create a stretching routine that works for you.',

                ),

                const SizedBox(height: 25),

                // Display routine details
                const Text(
                  'Routine Details',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 15),

                // Enter routine name
                TextField(

                  controller: nameController,

                  enabled: !isSaving,

                  onChanged: markChanges,

                  decoration: InputDecoration(

                    labelText: 'Routine Name',

                    hintText: 'Morning Stretch',

                    prefixIcon: const Icon(
                      Icons.edit_outlined,
                    ),

                    border: OutlineInputBorder(
                      borderRadius:
                      BorderRadius.circular(14),
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                // Enter routine description
                TextField(

                  controller: descriptionController,

                  enabled: !isSaving,

                  onChanged: markChanges,

                  maxLines: 3,

                  decoration: InputDecoration(

                    labelText:
                    'Description (Optional)',

                    hintText:
                    'Enter routine description',

                    border: OutlineInputBorder(
                      borderRadius:
                      BorderRadius.circular(14),
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                // Display exercise section
                const Text(
                  'Add Exercises',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 15),

                Card(

                  child: Padding(

                    padding: const EdgeInsets.all(18),

                    child: Column(

                      children: [

                        // Enter exercise name
                        TextField(

                          controller: exerciseController,

                          enabled: !isSaving,

                          onChanged: markChanges,

                          decoration: InputDecoration(

                            labelText: 'Exercise Name',

                            hintText: 'Neck Stretch',

                            prefixIcon: const Icon(
                              Icons.fitness_center,
                            ),

                            border: OutlineInputBorder(
                              borderRadius:
                              BorderRadius.circular(14),
                            ),
                          ),
                        ),

                        const SizedBox(height: 15),

                        // Enter exercise duration
                        TextField(

                          controller: durationController,

                          enabled: !isSaving,

                          onChanged: markChanges,

                          keyboardType:
                          TextInputType.number,

                          inputFormatters: [
                            FilteringTextInputFormatter
                                .digitsOnly,
                          ],

                          decoration: InputDecoration(

                            labelText:
                            'Duration (Seconds)',

                            hintText: '20',

                            prefixIcon: const Icon(
                              Icons.timer_outlined,
                            ),

                            border: OutlineInputBorder(
                              borderRadius:
                              BorderRadius.circular(14),
                            ),
                          ),
                        ),

                        const SizedBox(height: 18),

                        // Add exercise button
                        SizedBox(

                          width: double.infinity,

                          child: OutlinedButton.icon(

                            onPressed: isSaving
                                ? null
                                : addExercise,

                            icon: const Icon(Icons.add),

                            label: const Text(
                              'Add Exercise',
                            ),
                          ),
                        ),

                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                // Display exercise count
                Text(
                  'Exercises (${exercises.length})',
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                // Display empty exercise message
                if (exercises.isEmpty)

                  const Padding(

                    padding: EdgeInsets.all(15),

                    child: Center(

                      child: Text(
                        'No exercises added yet.',
                      ),
                    ),
                  ),

                // Display routine exercises
                for (int i = 0;
                i < exercises.length;
                i++)

                  Card(

                    child: ListTile(

                      leading: CircleAvatar(

                        backgroundColor:
                        mainColor.withValues(
                          alpha: 0.15,
                        ),

                        child: Text('${i + 1}'),

                      ),

                      title: Text(
                        exercises[i]['exercise_name']
                            .toString(),
                      ),

                      subtitle: Text(
                        '${exercises[i]['duration']} seconds',
                      ),

                      trailing: IconButton(

                        onPressed: isSaving

                            ? null

                            : () {

                          removeExercise(i);

                        },

                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                      ),
                    ),
                  ),

                const SizedBox(height: 20),

                // Display total routine duration
                Container(

                  padding: const EdgeInsets.all(18),

                  decoration: BoxDecoration(

                    color: mainColor.withValues(
                      alpha: 0.10,
                    ),

                    borderRadius:
                    BorderRadius.circular(16),

                  ),

                  child: Row(

                    children: [

                      Icon(
                        Icons.timer_outlined,
                        color: mainColor,
                      ),

                      const SizedBox(width: 10),

                      const Expanded(

                        child: Text(
                          'Total Duration',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      Text(
                        '${getTotalDuration()} seconds',
                        style: TextStyle(
                          color: mainColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                    ],
                  ),
                ),

                const SizedBox(height: 25),

                // Save or update routine button
                SizedBox(

                  width: double.infinity,

                  height: 54,

                  child: FilledButton.icon(

                    onPressed: isSaving
                        ? null
                        : saveRoutine,

                    icon: const Icon(
                      Icons.save_outlined,
                    ),

                    label: Text(

                      isSaving
                          ? 'Saving Routine...'
                          : isEditing
                          ? 'Update Routine'
                          : 'Save Routine',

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