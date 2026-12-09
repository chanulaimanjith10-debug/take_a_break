import 'package:material_ui/material_ui.dart';
import '../services/database_service.dart';

// Test database CRUD operations
class DatabaseTest {

  static Future<void> testCRUD() async {

    final db = DatabaseService.instance;
    String? testId;

    try {

      debugPrint('===== CRUD TEST START =====');

      // 01. Test create operation
      testId = await db.addBreakLog(
        'Test Break',
        20,
      );

      debugPrint('CREATE: Record added');
      debugPrint('Record ID: $testId');

      // 02. Test read operation
      final records = await db.getBreakLogs();

      bool recordFound = records.any(
            (record) => record['id'] == testId,
      );

      if (recordFound) {
        debugPrint('READ: PASS');
      } else {
        debugPrint('READ: FAIL');
      }

      // 03. Test update operation
      int updated = await db.updateBreakLog(
        testId,
        'Updated Test Break',
        30,
      );

      final updatedRecords = await db.getBreakLogs();

      bool updateFound = updatedRecords.any(
            (record) =>
        record['id'] == testId &&
            record['break_type'] == 'Updated Test Break' &&
            record['duration'] == 30,
      );

      if (updated == 1 && updateFound) {
        debugPrint('UPDATE: PASS');
      } else {
        debugPrint('UPDATE: FAIL');
      }

      // 04. Test delete operation
      int deleted = await db.deleteBreakLog(testId);

      final remainingRecords = await db.getBreakLogs();

      bool deletedRecordFound = remainingRecords.any(
            (record) => record['id'] == testId,
      );

      if (deleted == 1 && !deletedRecordFound) {
        debugPrint('DELETE: PASS');
      } else {
        debugPrint('DELETE: FAIL');
      }

    } catch (e) {

      // Display testing errors
      debugPrint('TEST ERROR: $e');

    } finally {

      // Permanently remove the temporary test record
      if (testId != null) {

        final connection = await db.database;

        await connection.delete(
          'break_logs',
          where: 'id = ?',
          whereArgs: [testId],
        );

        debugPrint('Test record cleaned up');
      }

      debugPrint('===== CRUD TEST END =====');
    }
  }
}