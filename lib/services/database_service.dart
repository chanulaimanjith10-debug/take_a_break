import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';

// Database service
class DatabaseService {

  // Create a single database service instance
  static final DatabaseService instance =
  DatabaseService._internal();

  DatabaseService._internal();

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
      'take_a_break.db',
    );

    return await openDatabase(
      filePath,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: createTables,
    );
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

    // Create milestone badges table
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
  // Save completed break record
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

    // Generate unique record ID
    String id = const Uuid().v4();

    // Get current date and time
    String currentTime =
    DateTime.now().toUtc().toIso8601String();

    // Insert break record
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

    // Get records belonging to current user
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
}