import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'database_service.dart';


class SettingsSyncService {
  static final instance = SettingsSyncService._();

  SettingsSyncService._();


  // Read the timestamp used to compare settings.
  DateTime? readUpdatedAt(Map<String, dynamic>? settings) {
    final value = settings?['updated_at'];

    if (value is String) {
      return DateTime.tryParse(value);
    }

    return null;
  }


  // Check the values before using settings from Firestore.
  bool hasValidSettings(Map<String, dynamic> settings) {
    final interval = settings['break_interval'];
    final goal = settings['daily_goal'];
    final reminders = settings['notifications_enabled'];
    final theme = settings['theme_mode'];

    return interval is int &&
        interval > 0 &&
        goal is int &&
        goal > 0 &&
        (reminders == 0 || reminders == 1) &&
        (theme == 'system' || theme == 'light' || theme == 'dark') &&
        readUpdatedAt(settings) != null;
  }


  // Copy the fields shared by SQLite and Firestore.
  Map<String, dynamic> settingsFields(Map<String, dynamic> settings) {
    return {
      'break_interval': settings['break_interval'],
      'daily_goal': settings['daily_goal'],
      'notifications_enabled': settings['notifications_enabled'],
      'theme_mode': settings['theme_mode'],
      'updated_at': settings['updated_at'],
    };
  }


  // Sync the signed-in user's settings.
  Future<bool> syncSettings() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return false;

    final userId = user.uid;

    try {
      final database = await DatabaseService.instance.database;

      // Read the saved SQLite row.
      final rows = await database.query(
        'user_settings',
        where: 'user_id = ?',
        whereArgs: [userId],
        limit: 1,
      );

      final localSettings = rows.isEmpty ? null : rows.first;
      final localUpdatedAt = readUpdatedAt(localSettings);

      final firestore = FirebaseFirestore.instance;
      final reference = firestore
          .collection('users')
          .doc(userId)
          .collection('preferences')
          .doc('settings');

      // Compare timestamps and keep the newer settings.
      final latestSettings =
      await firestore.runTransaction<Map<String, dynamic>?>(
            (transaction) async {
          final snapshot = await transaction.get(reference);
          final cloudSettings = snapshot.data();
          final cloudUpdatedAt = readUpdatedAt(cloudSettings);

          if (cloudSettings != null && !hasValidSettings(cloudSettings)) {
            throw const FormatException('Invalid cloud settings.');
          }

          if (localSettings == null || localUpdatedAt == null) {
            return cloudSettings;
          }

          if (cloudUpdatedAt == null || localUpdatedAt.isAfter(cloudUpdatedAt)) {
            final fields = settingsFields(localSettings);
            transaction.set(reference, fields);
            return fields;
          }

          return cloudSettings;
        },
      );

      if (FirebaseAuth.instance.currentUser?.uid != userId) {
        return false;
      }

      if (latestSettings == null) return true;

      // Save the synced settings unless the user edited them during sync.
      return await database.transaction((transaction) async {
        final currentRows = await transaction.query(
          'user_settings',
          where: 'user_id = ?',
          whereArgs: [userId],
          limit: 1,
        );

        final currentSettings =
        currentRows.isEmpty ? null : currentRows.first;

        if (currentSettings?['updated_at'] != localSettings?['updated_at']) {
          return false;
        }

        final values = settingsFields(latestSettings);
        values['user_id'] = userId;
        values['sync_status'] = 1;

        if (currentSettings == null) {
          await transaction.insert('user_settings', values);
        } else {
          await transaction.update(
            'user_settings',
            values,
            where: 'user_id = ?',
            whereArgs: [userId],
          );
        }

        return true;
      });
    } catch (error) {
      debugPrint('Settings sync failed: $error');
      return false;
    }
  }
}