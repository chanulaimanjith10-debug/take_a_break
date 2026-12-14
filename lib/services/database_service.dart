import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';

class DatabaseService {

  // Create a single database service instance
  static final DatabaseService instance =
  DatabaseService._internal();

  // Store the database file name
  final String databaseFileName;

  // Create the main database service
  DatabaseService._internal()
      : databaseFileName = 'take_a_break.db';

  // Create a separate database service for testing
  DatabaseService.forTesting()
      : databaseFileName = 'badge_test.db';

  Database? _database;

  // Get database connection
  Future<Database> get database async {

    if (_database != null) {

      return _database!;

    } else {

      _database = await initializeDatabase();

      return _database!;
    }
  }

  // Initialize SQLite database
  Future<Database> initializeDatabase() async {

    String databasePath = await getDatabasesPath();

    String filePath = join(
      databasePath,
      databaseFileName,
    );

    return await openDatabase(

      filePath,

      version: 1,

      onConfigure: (db) async {

        // Enable foreign key support
        await db.execute('PRAGMA foreign_keys = ON');

      },

      onCreate: createTables,

    );
  }

  // Close the database connection
  Future<void> closeDatabase() async {

    if (_database != null) {

      await _database!.close();

      _database = null;

    }
  }

  // Create database tables
  Future<void> createTables(
      Database db,
      int version,
      ) async {

    // Create break history table
    await db.execute('''
      CREATE TABLE break_logs (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        break_type TEXT NOT NULL,
        duration INTEGER NOT NULL,
        completed_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        sync_status INTEGER NOT NULL DEFAULT 0,
        is_deleted INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // Create custom routines table
    await db.execute('''
      CREATE TABLE routines (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        routine_name TEXT NOT NULL,
        description TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        sync_status INTEGER NOT NULL DEFAULT 0,
        is_deleted INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // Create routine exercises table
    await db.execute('''
      CREATE TABLE routine_steps (
        id TEXT PRIMARY KEY,
        routine_id TEXT NOT NULL,
        exercise_name TEXT NOT NULL,
        duration INTEGER NOT NULL,
        step_order INTEGER NOT NULL,
        updated_at TEXT NOT NULL,
        sync_status INTEGER NOT NULL DEFAULT 0,
        is_deleted INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (routine_id)
          REFERENCES routines(id)
          ON DELETE CASCADE
      )
    ''');

    // Create user settings table
    await db.execute('''
      CREATE TABLE user_settings (
        user_id TEXT PRIMARY KEY,
        break_interval INTEGER NOT NULL DEFAULT 45,
        daily_goal INTEGER NOT NULL DEFAULT 4,
        notifications_enabled INTEGER NOT NULL DEFAULT 1,
        theme_mode TEXT NOT NULL DEFAULT 'system',
        updated_at TEXT NOT NULL,
        sync_status INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // Create user badges table
    await db.execute('''
      CREATE TABLE user_badges (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        badge_name TEXT NOT NULL,
        unlocked_at TEXT NOT NULL,
        sync_status INTEGER NOT NULL DEFAULT 0,
        UNIQUE(user_id, badge_name)
      )
    ''');
  }

  // Add completed break record
  Future<String> addBreakLog(
      String breakType,
      int duration,
      ) async {

    // Get current logged-in user
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {

      throw Exception('User is not logged in.');
    }

    // Validate break information
    if (breakType.trim().isEmpty || duration <= 0) {

      throw Exception('Invalid break information.');
    }

    // Get database connection
    final db = await database;

    // Generate unique break ID
    String id = const Uuid().v4();

    // Get current date and time
    String currentTime =
    DateTime.now().toUtc().toIso8601String();

    // Save completed break record
    await db.insert(

      'break_logs',

      {
        'id': id,
        'user_id': user.uid,
        'break_type': breakType.trim(),
        'duration': duration,
        'completed_at': currentTime,
        'updated_at': currentTime,
        'sync_status': 0,
        'is_deleted': 0,
      },

    );

    return id;
  }

  // Get completed break records
  Future<List<Map<String, dynamic>>> getBreakLogs() async {

    // Get current logged-in user
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {

      throw Exception('User is not logged in.');
    }

    // Get database connection
    final db = await database;

    // Get active break records for current user
    return await db.query(

      'break_logs',

      where: 'user_id = ? AND is_deleted = ?',

      whereArgs: [user.uid, 0],

      orderBy: 'completed_at DESC',

    );
  }

  // Update completed break record
  Future<int> updateBreakLog(
      String id,
      String breakType,
      int duration,
      ) async {

    // Get current logged-in user
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {

      throw Exception('User is not logged in.');
    }

    // Validate break information
    if (breakType.trim().isEmpty || duration <= 0) {

      throw Exception('Invalid break information.');
    }

    // Get database connection
    final db = await database;

    // Get current date and time
    String currentTime =
    DateTime.now().toUtc().toIso8601String();

    // Update break record
    return await db.update(

      'break_logs',

      {
        'break_type': breakType.trim(),
        'duration': duration,
        'updated_at': currentTime,
        'sync_status': 0,
      },

      where: 'id = ? AND user_id = ? AND is_deleted = ?',

      whereArgs: [id, user.uid, 0],

    );
  }

  // Delete completed break record
  Future<int> deleteBreakLog(String id) async {

    // Get current logged-in user
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {

      throw Exception('User is not logged in.');
    }

    // Get database connection
    final db = await database;

    // Get current date and time
    String currentTime =
    DateTime.now().toUtc().toIso8601String();

    // Mark break record as deleted
    return await db.update(

      'break_logs',

      {
        'is_deleted': 1,
        'updated_at': currentTime,
        'sync_status': 0,
      },

      where: 'id = ? AND user_id = ? AND is_deleted = ?',

      whereArgs: [id, user.uid, 0],

    );
  }

  // Create a new custom routine
  Future<String> addRoutine(
      String routineName,
      String description,
      List<Map<String, dynamic>> steps,
      ) async {

    // Get current logged-in user
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {

      throw Exception('User is not logged in.');
    }

    // Validate routine information
    validateRoutine(routineName, steps);

    // Get database connection
    final db = await database;

    // Generate unique routine ID
    String routineId = const Uuid().v4();

    // Get current date and time
    String currentTime =
    DateTime.now().toUtc().toIso8601String();

    // Save routine and exercises together
    await db.transaction((txn) async {

      // Save routine information
      await txn.insert(

        'routines',

        {
          'id': routineId,
          'user_id': user.uid,
          'routine_name': routineName.trim(),
          'description': description.trim(),
          'created_at': currentTime,
          'updated_at': currentTime,
          'sync_status': 0,
          'is_deleted': 0,
        },

      );

      // Save each routine exercise
      for (int i = 0; i < steps.length; i++) {

        await txn.insert(

          'routine_steps',

          {
            'id': const Uuid().v4(),
            'routine_id': routineId,
            'exercise_name':
            steps[i]['exercise_name'].toString().trim(),
            'duration': steps[i]['duration'],
            'step_order': i + 1,
            'updated_at': currentTime,
            'sync_status': 0,
            'is_deleted': 0,
          },

        );
      }
    });

    return routineId;
  }

  // Get saved custom routines
  Future<List<Map<String, dynamic>>> getRoutines() async {

    // Get current logged-in user
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {

      throw Exception('User is not logged in.');
    }

    // Get database connection
    final db = await database;

    // Get active routines for current user
    return await db.query(

      'routines',

      where: 'user_id = ? AND is_deleted = ?',

      whereArgs: [user.uid, 0],

      orderBy: 'created_at DESC',

    );
  }

  // Get exercises for selected routine
  Future<List<Map<String, dynamic>>> getRoutineSteps(
      String routineId,
      ) async {

    // Get current logged-in user
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {

      throw Exception('User is not logged in.');
    }

    // Get database connection
    final db = await database;

    // Get active exercises in correct order
    return await db.rawQuery(

      '''
      SELECT routine_steps.*
      FROM routine_steps

      INNER JOIN routines
      ON routine_steps.routine_id = routines.id

      WHERE routines.id = ?
      AND routines.user_id = ?
      AND routines.is_deleted = 0
      AND routine_steps.is_deleted = 0

      ORDER BY routine_steps.step_order ASC
      ''',

      [routineId, user.uid],

    );
  }

  // Update an existing custom routine
  Future<void> updateRoutine(
      String routineId,
      String routineName,
      String description,
      List<Map<String, dynamic>> steps,
      ) async {

    // Get current logged-in user
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {

      throw Exception('User is not logged in.');
    }

    // Validate routine information
    validateRoutine(routineName, steps);

    // Get database connection
    final db = await database;

    // Get current date and time
    String currentTime =
    DateTime.now().toUtc().toIso8601String();

    // Update routine and exercises together
    await db.transaction((txn) async {

      // Update routine information
      int updatedRows = await txn.update(

        'routines',

        {
          'routine_name': routineName.trim(),
          'description': description.trim(),
          'updated_at': currentTime,
          'sync_status': 0,
        },

        where: 'id = ? AND user_id = ? AND is_deleted = ?',

        whereArgs: [routineId, user.uid, 0],

      );

      // Check if routine exists
      if (updatedRows == 0) {

        throw Exception('Routine not found.');
      }

      // Mark previous exercises as deleted
      await txn.update(

        'routine_steps',

        {
          'is_deleted': 1,
          'updated_at': currentTime,
          'sync_status': 0,
        },

        where: 'routine_id = ? AND is_deleted = ?',

        whereArgs: [routineId, 0],

      );

      // Save updated exercises
      for (int i = 0; i < steps.length; i++) {

        await txn.insert(

          'routine_steps',

          {
            'id': const Uuid().v4(),
            'routine_id': routineId,
            'exercise_name':
            steps[i]['exercise_name'].toString().trim(),
            'duration': steps[i]['duration'],
            'step_order': i + 1,
            'updated_at': currentTime,
            'sync_status': 0,
            'is_deleted': 0,
          },

        );
      }
    });
  }

  // Delete selected custom routine
  Future<void> deleteRoutine(String routineId) async {

    // Get current logged-in user
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {

      throw Exception('User is not logged in.');
    }

    // Get database connection
    final db = await database;

    // Get current date and time
    String currentTime =
    DateTime.now().toUtc().toIso8601String();

    // Delete routine and exercises together
    await db.transaction((txn) async {

      // Mark routine as deleted
      int updatedRows = await txn.update(

        'routines',

        {
          'is_deleted': 1,
          'updated_at': currentTime,
          'sync_status': 0,
        },

        where: 'id = ? AND user_id = ? AND is_deleted = ?',

        whereArgs: [routineId, user.uid, 0],

      );

      // Check if routine exists
      if (updatedRows == 0) {

        throw Exception('Routine not found.');
      }

      // Mark routine exercises as deleted
      await txn.update(

        'routine_steps',

        {
          'is_deleted': 1,
          'updated_at': currentTime,
          'sync_status': 0,
        },

        where: 'routine_id = ? AND is_deleted = ?',

        whereArgs: [routineId, 0],

      );
    });
  }

  // Validate custom routine information
  void validateRoutine(
      String routineName,
      List<Map<String, dynamic>> steps,
      ) {

    // Check routine name
    if (routineName.trim().isEmpty) {

      throw Exception('Please enter a routine name.');
    }

    // Check if routine has exercises
    if (steps.isEmpty) {

      throw Exception('Please add at least one exercise.');
    }

    // Validate each exercise
    for (final step in steps) {

      final exerciseName = step['exercise_name'];

      final duration = step['duration'];

      // Check exercise name
      if (exerciseName is! String ||
          exerciseName.trim().isEmpty) {

        throw Exception('Please enter an exercise name.');
      }

      // Check exercise duration
      if (duration is! int || duration <= 0) {

        throw Exception('Please enter a valid duration.');
      }
    }
  }

  // Get today's completed break count
  Future<int> getTodayBreakCount() async {

    // Get completed break records
    final logs = await getBreakLogs();

    // Get current date
    DateTime today = DateTime.now();

    int count = 0;

    // Check each completed break
    for (final log in logs) {

      // Convert saved date to local time
      DateTime completedDate = DateTime.parse(
        log['completed_at'].toString(),
      ).toLocal();

      // Check if break was completed today
      if (completedDate.year == today.year &&
          completedDate.month == today.month &&
          completedDate.day == today.day) {

        count++;
      }
    }

    return count;
  }

  // Get today's active duration in seconds
  Future<int> getTodayActiveSeconds() async {

    // Get completed break records
    final logs = await getBreakLogs();

    // Get current date
    DateTime today = DateTime.now();

    int totalSeconds = 0;

    // Check each completed break
    for (final log in logs) {

      // Convert saved date to local time
      DateTime completedDate = DateTime.parse(
        log['completed_at'].toString(),
      ).toLocal();

      // Check if break was completed today
      if (completedDate.year == today.year &&
          completedDate.month == today.month &&
          completedDate.day == today.day) {

        String breakType =
        log['break_type'].toString();

        // Include stretching activities only
        if (breakType == 'Guided Stretch' ||
            breakType == 'Custom Routine') {

          totalSeconds =
              totalSeconds + (log['duration'] as int);
        }
      }
    }

    return totalSeconds;
  }

  // Get completed breaks for the last seven days
  Future<List<int>> getWeeklyBreakCounts() async {

    // Get completed break records
    final logs = await getBreakLogs();

    // Get current date
    DateTime today = DateTime.now();

    // Create a list for seven days
    List<int> weeklyCounts = List.filled(7, 0);

    // Check each day in the last seven days
    for (int i = 0; i < 7; i++) {

      DateTime selectedDate = DateTime(
        today.year,
        today.month,
        today.day - (6 - i),
      );

      // Check completed break records
      for (final log in logs) {

        // Convert saved date to local time
        DateTime completedDate = DateTime.parse(
          log['completed_at'].toString(),
        ).toLocal();

        // Check if break belongs to selected date
        if (completedDate.year == selectedDate.year &&
            completedDate.month == selectedDate.month &&
            completedDate.day == selectedDate.day) {

          weeklyCounts[i]++;
        }
      }
    }

    return weeklyCounts;
  }

  // Get active duration for the last seven days
  Future<List<int>> getWeeklyActiveSeconds() async {

    // Get completed break records
    final logs = await getBreakLogs();

    // Get current date
    DateTime today = DateTime.now();

    // Create a list for seven days
    List<int> weeklySeconds = List.filled(7, 0);

    // Check each day in the last seven days
    for (int i = 0; i < 7; i++) {

      DateTime selectedDate = DateTime(
        today.year,
        today.month,
        today.day - (6 - i),
      );

      // Check completed break records
      for (final log in logs) {

        // Convert saved date to local time
        DateTime completedDate = DateTime.parse(
          log['completed_at'].toString(),
        ).toLocal();

        // Check if break belongs to selected date
        if (completedDate.year == selectedDate.year &&
            completedDate.month == selectedDate.month &&
            completedDate.day == selectedDate.day) {

          String breakType =
          log['break_type'].toString();

          // Include stretching activities only
          if (breakType == 'Guided Stretch' ||
              breakType == 'Custom Routine') {

            weeklySeconds[i] =
                weeklySeconds[i] +
                    (log['duration'] as int);
          }
        }
      }
    }

    return weeklySeconds;
  }

  // Get today's break count by type
  Future<Map<String, int>> getTodayBreakBreakdown() async {

    // Get completed break records
    final logs = await getBreakLogs();

    // Get current date
    DateTime today = DateTime.now();

    // Create break type counters
    Map<String, int> breakdown = {
      'Guided Stretch': 0,
      'Eye Rest': 0,
      'Custom Routine': 0,
    };

    // Check each completed break
    for (final log in logs) {

      // Convert saved date to local time
      DateTime completedDate = DateTime.parse(
        log['completed_at'].toString(),
      ).toLocal();

      // Check if break was completed today
      if (completedDate.year == today.year &&
          completedDate.month == today.month &&
          completedDate.day == today.day) {

        String breakType =
        log['break_type'].toString();

        // Update existing break type count
        if (breakdown.containsKey(breakType)) {

          breakdown[breakType] =
              breakdown[breakType]! + 1;

        } else {

          // Add a new break type
          breakdown[breakType] = 1;
        }
      }
    }

    return breakdown;
  }

  // Get completed break counts for each day
  Future<Map<DateTime, int>> getDailyBreakCounts() async {

    // Get completed break records
    final logs = await getBreakLogs();

    // Store completed break counts by date
    Map<DateTime, int> dailyCounts = {};

    // Check each completed break
    for (final log in logs) {

      // Convert saved date to local time
      DateTime completedDate = DateTime.parse(
        log['completed_at'].toString(),
      ).toLocal();

      // Get date without time
      DateTime date = DateTime(
        completedDate.year,
        completedDate.month,
        completedDate.day,
      );

      // Update daily break count
      if (dailyCounts.containsKey(date)) {

        dailyCounts[date] = dailyCounts[date]! + 1;

      } else {

        dailyCounts[date] = 1;
      }
    }

    return dailyCounts;
  }

  // Calculate current daily streak
  Future<int> getCurrentStreak() async {

    // Get completed break counts by date
    final dailyCounts = await getDailyBreakCounts();

    // Set daily break goal
    int dailyGoal = 4;

    int streak = 0;

    // Get current date
    DateTime now = DateTime.now();

    DateTime selectedDate = DateTime(
      now.year,
      now.month,
      now.day,
    );

    // Get today's completed break count
    int todayCount = dailyCounts[selectedDate] ?? 0;

    // Start from yesterday if today's goal is not completed
    if (todayCount < dailyGoal) {

      selectedDate = DateTime(
        selectedDate.year,
        selectedDate.month,
        selectedDate.day - 1,
      );
    }

    // Count consecutive completed days
    while ((dailyCounts[selectedDate] ?? 0) >= dailyGoal) {

      streak++;

      // Move to previous day
      selectedDate = DateTime(
        selectedDate.year,
        selectedDate.month,
        selectedDate.day - 1,
      );
    }

    return streak;
  }

  // Calculate longest daily streak
  Future<int> getLongestStreak() async {

    // Get completed break counts by date
    final dailyCounts = await getDailyBreakCounts();

    // Set daily break goal
    int dailyGoal = 4;

    int longestStreak = 0;
    int currentStreak = 0;

    DateTime? previousDate;

    // Get and sort completed dates
    List<DateTime> dates = dailyCounts.keys.toList();

    dates.sort();

    // Get current date
    DateTime now = DateTime.now();

    DateTime today = DateTime(
      now.year,
      now.month,
      now.day,
    );

    // Check each completed date
    for (final date in dates) {

      // Ignore future dates
      if (date.isAfter(today)) {

        continue;
      }

      int count = dailyCounts[date] ?? 0;

      // Check if daily goal was completed
      if (count >= dailyGoal) {

        // Get expected previous date
        DateTime expectedDate = DateTime(
          date.year,
          date.month,
          date.day - 1,
        );

        // Check if dates are consecutive
        if (previousDate == expectedDate) {

          currentStreak++;

        } else {

          currentStreak = 1;
        }

        // Update longest streak
        if (currentStreak > longestStreak) {

          longestStreak = currentStreak;
        }

        previousDate = date;

      } else {

        // Reset streak if daily goal was not completed
        currentStreak = 0;

        previousDate = null;
      }
    }

    return longestStreak;
  }

  // Save unlocked badge
  Future<void> unlockBadge(String badgeName) async {

    // Get current logged-in user
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {

      throw Exception('User is not logged in.');
    }

    // Get database connection
    final db = await database;

    // Get current date and time
    String currentTime =
    DateTime.now().toUtc().toIso8601String();

    // Save badge without creating duplicates
    await db.insert(

      'user_badges',

      {
        'id': const Uuid().v4(),
        'user_id': user.uid,
        'badge_name': badgeName,
        'unlocked_at': currentTime,
        'sync_status': 0,
      },

      conflictAlgorithm: ConflictAlgorithm.ignore,

    );
  }

  // Check and unlock milestone badges
  Future<void> checkMilestoneBadges() async {

    // Get longest completed streak
    int longestStreak = await getLongestStreak();

    // Unlock three-day milestone
    if (longestStreak >= 3) {

      await unlockBadge('Healthy Start');
    }

    // Unlock seven-day milestone
    if (longestStreak >= 7) {

      await unlockBadge('Weekly Champion');
    }

    // Unlock fourteen-day milestone
    if (longestStreak >= 14) {

      await unlockBadge('Habit Master');
    }
  }

  // Get unlocked badges for current user
  Future<List<Map<String, dynamic>>> getUnlockedBadges() async {

    // Get current logged-in user
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {

      throw Exception('User is not logged in.');
    }

    // Get database connection
    final db = await database;

    // Get saved badges
    return await db.query(

      'user_badges',

      where: 'user_id = ?',

      whereArgs: [user.uid],

      orderBy: 'unlocked_at ASC',

    );
  }

  // Get settings for the current user
  Future<Map<String, dynamic>> getUserSettings() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception('User is not logged in.');
    }

    final db = await database;
    final settings = await db.query(
      'user_settings',
      where: 'user_id = ?',
      whereArgs: [user.uid],
      limit: 1,
    );

    if (settings.isNotEmpty) {
      return settings.first;
    } else {
      // Create default settings for a new user
      await db.insert(
        'user_settings',
        {
          'user_id': user.uid,
          'break_interval': 45,
          'daily_goal': 4,
          'notifications_enabled': 1,
          'theme_mode': 'system',
          'updated_at': '1970-01-01T00:00:00.000Z',
          'sync_status': 0,
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );

      final savedSettings = await db.query(
        'user_settings',
        where: 'user_id = ?',
        whereArgs: [user.uid],
        limit: 1,
      );
      return savedSettings.first;
    }
  }

  // Save user settings
  Future<void> saveUserSettings(
      int breakInterval,
      int dailyGoal,
      bool notificationsEnabled,
      String themeMode,
      ) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception('User is not logged in.');
    }

    // Validate settings
    if (breakInterval <= 0) {
      throw Exception('Invalid break interval.');
    }
    if (dailyGoal <= 0) {
      throw Exception('Invalid daily goal.');
    }
    if (themeMode != 'light' &&
        themeMode != 'dark' &&
        themeMode != 'system') {
      throw Exception('Invalid theme mode.');
    }

    // Convert notification status to integer
    int notificationStatus;
    if (notificationsEnabled == true) {
      notificationStatus = 1;
    } else {
      notificationStatus = 0;
    }

    final db = await database;
    String currentTime = DateTime.now().toUtc().toIso8601String();

    // Insert or replace settings for the current user
    await db.insert(
      'user_settings',
      {
        'user_id': user.uid,
        'break_interval': breakInterval,
        'daily_goal': dailyGoal,
        'notifications_enabled': notificationStatus,
        'theme_mode': themeMode,
        'updated_at': currentTime,
        'sync_status': 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Reset user settings to default values
  Future<void> resetUserSettings() async {
    await saveUserSettings(45, 4, true, 'system');
  }
}

