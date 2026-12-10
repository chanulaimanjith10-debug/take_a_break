import 'package:material_ui/material_ui.dart';
import '../services/database_service.dart';

// History screen
class HistoryScreen extends StatefulWidget {

  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {

  // Database service
  final DatabaseService databaseService =
      DatabaseService.instance;

  // Store break records
  List<Map<String, dynamic>> breakLogs = [];

  bool isLoading = true;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();

    loadBreakLogs();
  }
  // History filter
  String selectedFilter = 'All';

  final List<String> filterOptions = [
    'All',
    'Eye Rest',
    'Stretch',
    'Walking',
    'Other Break',
  ];

  // Load break records from SQLite
  Future<void> loadBreakLogs() async {

    try {

      final records = await databaseService.getBreakLogs();

      if (!mounted) {
        return;
      }

      setState(() {
        breakLogs = records;
        isLoading = false;
        errorMessage = '';
      });

    } catch (e) {

      if (!mounted) {
        return;
      }

      setState(() {
        isLoading = false;
        errorMessage = 'Unable to load break history.';
      });

    }
  }

  // Add new break record
  Future<void> addBreakRecord() async {

    String breakType = 'Eye Rest';

    String durationText = '';

    final formKey = GlobalKey<FormState>();

    bool? confirm = await showDialog<bool>(

      context: context,

      builder: (dialogContext) {

        return AlertDialog(

          title: const Text('Add Break Record'),

          content: SingleChildScrollView(

            child: Form(

              key: formKey,

              child: Column(

                mainAxisSize: MainAxisSize.min,

                children: [

                  // Select break type
                  DropdownButtonFormField<String>(

                    initialValue: breakType,

                    decoration: const InputDecoration(
                      labelText: 'Break Type',
                      border: OutlineInputBorder(),
                    ),

                    items: const [

                      DropdownMenuItem(
                        value: 'Eye Rest',
                        child: Text('Eye Rest'),
                      ),

                      DropdownMenuItem(
                        value: 'Stretch',
                        child: Text('Stretch'),
                      ),

                      DropdownMenuItem(
                        value: 'Walking',
                        child: Text('Walking'),
                      ),

                      DropdownMenuItem(
                        value: 'Other Break',
                        child: Text('Other Break'),
                      ),

                    ],

                    onChanged: (value) {

                      if (value != null) {
                        breakType = value;
                      }

                    },
                  ),

                  const SizedBox(height: 16),

                  // Enter break duration
                  TextFormField(

                    keyboardType: TextInputType.number,

                    decoration: const InputDecoration(
                      labelText: 'Duration (seconds)',
                      border: OutlineInputBorder(),
                    ),

                    onChanged: (value) {
                      durationText = value;
                    },

                    validator: (value) {

                      int? duration =
                      int.tryParse(value?.trim() ?? '');

                      if (duration == null || duration <= 0) {

                        return 'Enter a valid duration';

                      } else {

                        return null;

                      }
                    },
                  ),

                ],
              ),
            ),
          ),

          actions: [

            // Cancel adding record
            TextButton(

              onPressed: () {

                Navigator.pop(dialogContext, false);

              },

              child: const Text('Cancel'),

            ),

            // Confirm adding record
            ElevatedButton(

              onPressed: () {

                if (formKey.currentState!.validate()) {

                  Navigator.pop(dialogContext, true);

                }

              },

              child: const Text('Save Record'),

            ),

          ],
        );
      },
    );

    if (!mounted) {
      return;
    }

    // Save record to SQLite
    if (confirm == true) {

      try {

        int duration = int.parse(durationText.trim());

        await databaseService.addBreakLog(
          breakType,
          duration,
        );

        await loadBreakLogs();

        if (!mounted) {
          return;
        }

        ScaffoldMessenger.of(context).showSnackBar(

          const SnackBar(
            content: Text(
              'Break record added successfully!',
            ),
          ),

        );

      } catch (e) {

        if (!mounted) {
          return;
        }

        ScaffoldMessenger.of(context).showSnackBar(

          const SnackBar(
            content: Text(
              'Unable to add break record.',
            ),
          ),

        );

      }
    }
  }
  // Edit break record
  Future<void> editBreakRecord(
      Map<String, dynamic> record,
      ) async {

    String breakType = record['break_type'];

    String durationText = record['duration'].toString();

    final formKey = GlobalKey<FormState>();

    final breakTypes = [
      'Eye Rest',
      'Stretch',
      'Walking',
      'Other Break',
    ];

    if (!breakTypes.contains(breakType)) {
      breakTypes.add(breakType);
    }

    bool? confirm = await showDialog<bool>(

      context: context,

      builder: (dialogContext) {

        return AlertDialog(

          title: const Text('Edit Break Record'),

          content: SingleChildScrollView(

            child: Form(

              key: formKey,

              child: Column(

                mainAxisSize: MainAxisSize.min,

                children: [

                  // Select break type
                  DropdownButtonFormField<String>(

                    initialValue: breakType,

                    decoration: const InputDecoration(
                      labelText: 'Break Type',
                      border: OutlineInputBorder(),
                    ),

                    items: breakTypes.map((type) {

                      return DropdownMenuItem<String>(
                        value: type,
                        child: Text(type),
                      );

                    }).toList(),

                    onChanged: (value) {

                      if (value != null) {
                        breakType = value;
                      }

                    },
                  ),

                  const SizedBox(height: 16),

                  // Edit break duration
                  TextFormField(

                    initialValue: durationText,

                    keyboardType: TextInputType.number,

                    decoration: const InputDecoration(
                      labelText: 'Duration (seconds)',
                      border: OutlineInputBorder(),
                    ),

                    onChanged: (value) {
                      durationText = value;
                    },

                    validator: (value) {

                      int? duration =
                      int.tryParse(value?.trim() ?? '');

                      if (duration == null || duration <= 0) {

                        return 'Enter a valid duration';

                      } else {

                        return null;

                      }
                    },
                  ),

                ],
              ),
            ),
          ),

          actions: [

            // Cancel editing
            TextButton(

              onPressed: () {
                Navigator.pop(dialogContext, false);
              },

              child: const Text('Cancel'),

            ),

            // Confirm changes
            ElevatedButton(

              onPressed: () {

                if (formKey.currentState!.validate()) {

                  Navigator.pop(dialogContext, true);

                }
              },

              child: const Text('Save Changes'),

            ),

          ],
        );
      },
    );

    if (!mounted) {
      return;
    }

    // Update SQLite record
    if (confirm == true) {

      try {

        int updatedRows = await databaseService.updateBreakLog(
          record['id'],
          breakType,
          int.parse(durationText.trim()),
        );

        await loadBreakLogs();

        if (!mounted) {
          return;
        }

        if (updatedRows > 0) {

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Break record updated successfully!'),
            ),
          );

        } else {

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Record could not be updated.'),
            ),
          );

        }

      } catch (e) {

        if (!mounted) {
          return;
        }

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Unable to update break record.'),
          ),
        );

      }
    }
  }
  // Delete break record
  Future<void> deleteBreakRecord(
      Map<String, dynamic> record,
      ) async {

    // Display confirmation dialog
    bool? confirm = await showDialog<bool>(

      context: context,

      builder: (dialogContext) {

        return AlertDialog(

          title: const Text('Delete Record'),

          content: Text(
            'Are you sure you want to delete '
                'this ${record['break_type']} record?',
          ),

          actions: [

            // Cancel deletion
            TextButton(

              onPressed: () {
                Navigator.pop(dialogContext, false);
              },

              child: const Text('Cancel'),

            ),

            // Confirm deletion
            TextButton(

              onPressed: () {
                Navigator.pop(dialogContext, true);
              },

              child: const Text(

                'Delete',

                style: TextStyle(
                  color: Colors.redAccent,
                ),

              ),
            ),

          ],
        );
      },
    );

    if (!mounted) {
      return;
    }

    // Delete SQLite record
    if (confirm == true) {

      try {

        int deletedRows = await databaseService.deleteBreakLog(
          record['id'],
        );

        await loadBreakLogs();

        if (!mounted) {
          return;
        }

        if (deletedRows > 0) {

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Break record deleted successfully!'),
            ),
          );

        } else {

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Record could not be deleted.'),
            ),
          );

        }

      } catch (e) {

        if (!mounted) {
          return;
        }

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Unable to delete break record.'),
          ),
        );

      }
    }
  }

  // Format break duration
  String formatDuration(int duration) {

    int minutes = duration ~/ 60;
    int seconds = duration % 60;

    if (minutes == 0) {

      return '$seconds seconds';

    } else if (seconds == 0) {

      return '$minutes min';

    } else {

      return '$minutes min $seconds sec';

    }
  }

  // Format completed date and time
  String formatDate(String date) {

    DateTime completedDate =
    DateTime.parse(date).toLocal();

    String day =
    completedDate.day.toString().padLeft(2, '0');

    String month =
    completedDate.month.toString().padLeft(2, '0');

    String year =
    completedDate.year.toString();

    String hour =
    completedDate.hour.toString().padLeft(2, '0');

    String minute =
    completedDate.minute.toString().padLeft(2, '0');

    return '$day/$month/$year - $hour:$minute';
  }

  // Get break icon
  IconData getBreakIcon(String breakType) {

    String type = breakType.toLowerCase();

    if (type.contains('eye')) {

      return Icons.visibility_outlined;

    } else if (type.contains('stretch')) {

      return Icons.accessibility_new;

    } else if (type.contains('walk')) {

      return Icons.directions_walk;

    } else {

      return Icons.coffee_outlined;

    }
  }

  // Calculate today's completed breaks
  int getTodayBreaks() {

    int total = 0;

    DateTime today = DateTime.now();

    for (final record in breakLogs) {

      DateTime date =
      DateTime.parse(record['completed_at']).toLocal();

      if (date.year == today.year &&
          date.month == today.month &&
          date.day == today.day) {

        total++;

      }
    }

    return total;
  }

  // Calculate today's total break duration
  int getTodayDuration() {

    int total = 0;

    DateTime today = DateTime.now();

    for (final record in breakLogs) {

      DateTime date =
      DateTime.parse(record['completed_at']).toLocal();

      if (date.year == today.year &&
          date.month == today.month &&
          date.day == today.day) {

        total += record['duration'] as int;

      }
    }

    return total;
  }
  // Filter break records
  List<Map<String, dynamic>> getFilteredBreakLogs() {

    if (selectedFilter == 'All') {

      return breakLogs;

    } else {

      List<Map<String, dynamic>> filteredLogs = [];

      for (final record in breakLogs) {

        if (record['break_type'] == selectedFilter) {

          filteredLogs.add(record);

        }
      }

      return filteredLogs;
    }
  }

  @override
  Widget build(BuildContext context) {

    final theme = Theme.of(context);

    // Get filtered break records
    final filteredLogs = getFilteredBreakLogs();

    // Display loading indicator
    if (isLoading) {

      return const Center(

        child: CircularProgressIndicator(),

      );

    } else if (errorMessage.isNotEmpty) {

      // Display database error
      return Center(

        child: Column(

          mainAxisAlignment: MainAxisAlignment.center,

          children: [

            Text(errorMessage),

            const SizedBox(height: 12),

            ElevatedButton(

              onPressed: loadBreakLogs,

              child: const Text('Try Again'),

            ),

          ],
        ),
      );

    } else {

      // Display history screen
      return RefreshIndicator(

        onRefresh: loadBreakLogs,

        child: ListView(

          physics: const AlwaysScrollableScrollPhysics(),

          padding: const EdgeInsets.all(20),

          children: [

            // History heading
            const Text(

              'Break History',

              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),

            ),

            const SizedBox(height: 6),

            const Text(
              'Keep track of your healthy habits.',
            ),

            const SizedBox(height: 24),

            // Daily summary cards
            Row(

              children: [

                Expanded(

                  child: buildSummaryCard(
                    context,
                    Icons.coffee_outlined,
                    getTodayBreaks().toString(),
                    "Today's Breaks",
                  ),

                ),

                const SizedBox(width: 12),

                Expanded(

                  child: buildSummaryCard(
                    context,
                    Icons.schedule,
                    formatDuration(getTodayDuration()),
                    'Total Break Time',
                  ),

                ),

              ],
            ),

            const SizedBox(height: 28),

            // Recent breaks heading and add button
            Row(

              mainAxisAlignment:
              MainAxisAlignment.spaceBetween,

              children: [

                const Expanded(

                  child: Text(

                    'Recent Breaks',

                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),

                  ),

                ),

                const SizedBox(width: 8),

                // Add break button
                FilledButton.icon(

                  onPressed: addBreakRecord,

                  icon: const Icon(Icons.add),

                  label: const Text('Add Break'),

                ),

              ],
            ),

            const SizedBox(height: 14),

            // Break type filter
            const SizedBox(height: 16),

            DropdownButtonFormField<String>(
              initialValue: selectedFilter,

              decoration: InputDecoration(
                labelText: 'Filter by break type',
                prefixIcon: const Icon(Icons.filter_list),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),

              items: filterOptions.map((String option) {

                return DropdownMenuItem<String>(
                  value: option,
                  child: Text(option),
                );

              }).toList(),

              onChanged: (String? value) {

                if (value != null) {

                  setState(() {
                    selectedFilter = value;
                  });

                }
              },
            ),

            const SizedBox(height: 16),

            // Display empty history
            if (filteredLogs.isEmpty)

              Padding(

                padding: const EdgeInsets.symmetric(
                  vertical: 50,
                ),

                child: Column(

                  children: [

                    Icon(
                      Icons.history,
                      size: 65,
                      color: theme.colorScheme.primary,
                    ),

                    const SizedBox(height: 16),

                    const Text(

                      'No break records yet',

                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),

                    ),

                    const SizedBox(height: 8),

                    const Text(

                      'Your completed breaks will appear here.',

                      textAlign: TextAlign.center,

                    ),

                  ],
                ),
              )

            else

            // Display saved break records
              for (final record in filteredLogs)

                Card(

                  margin: const EdgeInsets.only(
                    bottom: 12,
                  ),

                  child: ListTile(

                    contentPadding:
                    const EdgeInsets.all(14),

                    leading: CircleAvatar(

                      backgroundColor:
                      theme.colorScheme.primaryContainer,

                      child: Icon(

                        getBreakIcon(record['break_type']),

                        color: theme.colorScheme.primary,

                      ),
                    ),

                    title: Text(

                      record['break_type'],

                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),

                    ),

                    subtitle: Text(

                      '${formatDuration(record['duration'])}\n'
                          '${formatDate(record['completed_at'])}',

                    ),

                    isThreeLine: true,

                    // Break record options
                    trailing: PopupMenuButton<String>(

                      icon: const Icon(Icons.more_vert),

                      onSelected: (value) {

                        if (value == 'edit') {

                          editBreakRecord(record);

                        } else if (value == 'delete') {

                          deleteBreakRecord(record);

                        }
                      },

                      itemBuilder: (context) {

                        return const [

                          PopupMenuItem<String>(

                            value: 'edit',

                            child: Row(

                              children: [

                                Icon(Icons.edit_outlined),

                                SizedBox(width: 12),

                                Text('Edit Record'),

                              ],
                            ),
                          ),

                          PopupMenuItem<String>(

                            value: 'delete',

                            child: Row(

                              children: [

                                Icon(
                                  Icons.delete_outline,
                                  color: Colors.redAccent,
                                ),

                                SizedBox(width: 12),

                                Text(
                                  'Delete Record',
                                  style: TextStyle(
                                    color: Colors.redAccent,
                                  ),
                                ),

                              ],
                            ),
                          ),

                        ];
                      },
                    ),

                  ),
                ),

          ],
        ),
      );
    }
  }

  // Create summary card
  Widget buildSummaryCard(

      BuildContext context,
      IconData icon,
      String value,
      String label,

      ) {

    final theme = Theme.of(context);

    return Card(

      child: Padding(

        padding: const EdgeInsets.all(16),

        child: Column(

          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            Icon(
              icon,
              color: theme.colorScheme.primary,
              size: 26,
            ),

            const SizedBox(height: 12),

            Text(

              value,

              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.primary,
              ),

            ),

            const SizedBox(height: 6),

            Text(

              label,

              style: const TextStyle(
                fontSize: 12,
              ),

            ),

          ],
        ),
      ),
    );
  }
}