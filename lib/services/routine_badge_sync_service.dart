import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

import 'database_service.dart';

class RoutineBadgeSyncService {
  RoutineBadgeSyncService._();

  static final instance = RoutineBadgeSyncService._();

  bool _syncing = false;

  bool _isCurrentUser(String userId) {
    return FirebaseAuth.instance.currentUser?.uid == userId;
  }

  DateTime? _parseDate(Object? value) {
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  DocumentReference<Map<String, dynamic>> _userDocument(String userId) {
    return FirebaseFirestore.instance.collection('users').doc(userId);
  }

  // Keep routine steps in the same cloud document as their routine.
  Future<void> sync() async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null || _syncing) return;

    _syncing = true;

    try {
      final database = await DatabaseService.instance.database;
      await _syncRoutines(database, userId);
      if (_isCurrentUser(userId)) {
        await _syncBadges(database, userId);
      }
    } catch (error) {
      debugPrint('Routine and badge sync could not complete: $error');
    } finally {
      _syncing = false;
    }
  }

  Future<void> _syncRoutines(Database database, String userId) async {
    final collection = _userDocument(userId).collection('routines');

    final pending = await database.transaction((transaction) async {
      final routines = await transaction.query(
        'routines',
        where: 'user_id = ? AND sync_status = 0',
        whereArgs: [userId],
      );

      final records = <String, Map<String, dynamic>>{};

      for (final routine in routines) {
        final id = routine['id'] as String;
        final steps = await transaction.query(
          'routine_steps',
          columns: [
            'id',
            'exercise_name',
            'duration',
            'step_order',
            'updated_at',
          ],
          where: 'routine_id = ? AND is_deleted = 0',
          whereArgs: [id],
          orderBy: 'step_order',
        );

        records[id] = {
          'routine_name': routine['routine_name'],
          'description': routine['description'],
          'created_at': routine['created_at'],
          'updated_at': routine['updated_at'],
          'is_deleted': routine['is_deleted'],
          'steps': routine['is_deleted'] == 1 ? [] : steps,
        };
      }

      return records;
    });

    for (final entry in pending.entries) {
      if (!_isCurrentUser(userId)) return;

      final localTime = _parseDate(entry.value['updated_at']);
      if (localTime == null) continue;

      final reference = collection.doc(entry.key);
      await FirebaseFirestore.instance.runTransaction<void>((
        transaction,
      ) async {
        final remote = await transaction.get(reference);
        final remoteTime = _parseDate(remote.data()?['updated_at']);

        if (remoteTime == null || localTime.isAfter(remoteTime)) {
          transaction.set(reference, entry.value);
        }
      });
    }

    final snapshot = await collection.get(
      const GetOptions(source: Source.server),
    );
    if (!_isCurrentUser(userId)) return;

    await database.transaction((transaction) async {
      for (final document in snapshot.docs) {
        final record = document.data();
        final remoteTime = _parseDate(record['updated_at']);
        final deletion = record['is_deleted'];
        final steps = record['steps'];

        if (record['routine_name'] is! String ||
            (record['description'] != null &&
                record['description'] is! String) ||
            _parseDate(record['created_at']) == null ||
            remoteTime == null ||
            (deletion != 0 && deletion != 1) ||
            steps is! List ||
            !steps.every(_validStep)) {
          continue;
        }

        final existing = await transaction.query(
          'routines',
          where: 'id = ?',
          whereArgs: [document.id],
          limit: 1,
        );

        final local = existing.isEmpty ? null : existing.first;
        if (local != null && local['user_id'] != userId) continue;

        final localTime = _parseDate(local?['updated_at']);
        if (localTime != null) {
          if (localTime.isAfter(remoteTime)) continue;
          if (localTime.isAtSameMomentAs(remoteTime) &&
              local?['sync_status'] == 1) {
            continue;
          }
        }

        final values = {
          'id': document.id,
          'user_id': userId,
          'routine_name': record['routine_name'],
          'description': record['description'],
          'created_at': record['created_at'],
          'updated_at': record['updated_at'],
          'is_deleted': deletion,
          'sync_status': 1,
        };

        if (local == null) {
          await transaction.insert('routines', values);
        } else {
          await transaction.update(
            'routines',
            values,
            where: 'id = ? AND user_id = ?',
            whereArgs: [document.id, userId],
          );
        }

        await transaction.delete(
          'routine_steps',
          where: 'routine_id = ?',
          whereArgs: [document.id],
        );

        if (deletion == 0) {
          for (final step in steps.cast<Map>()) {
            await transaction.insert('routine_steps', {
              'id': step['id'],
              'routine_id': document.id,
              'exercise_name': step['exercise_name'],
              'duration': step['duration'],
              'step_order': step['step_order'],
              'updated_at': step['updated_at'],
              'sync_status': 1,
              'is_deleted': 0,
            });
          }
        }
      }
    });
  }

  bool _validStep(Object? step) {
    return step is Map &&
        step['id'] is String &&
        step['exercise_name'] is String &&
        step['duration'] is int &&
        (step['duration'] as int) > 0 &&
        step['step_order'] is int &&
        _parseDate(step['updated_at']) != null;
  }

  Future<void> _syncBadges(Database database, String userId) async {
    final collection = _userDocument(userId).collection('badges');

    final pending = await database.query(
      'user_badges',
      where: 'user_id = ? AND sync_status = 0',
      whereArgs: [userId],
    );

    for (final badge in pending) {
      if (!_isCurrentUser(userId)) return;

      final name = badge['badge_name'] as String;
      final unlockedAt = _parseDate(badge['unlocked_at']);
      if (unlockedAt == null) continue;

      final reference = collection.doc(Uri.encodeComponent(name));
      await FirebaseFirestore.instance.runTransaction<void>((
        transaction,
      ) async {
        final snapshot = await transaction.get(reference);
        final cloudDate = _parseDate(snapshot.data()?['unlocked_at']);

        if (cloudDate == null || unlockedAt.isBefore(cloudDate)) {
          transaction.set(reference, {
            'badge_name': name,
            'unlocked_at': badge['unlocked_at'],
          });
        }
      });
    }

    final snapshot = await collection.get(
      const GetOptions(source: Source.server),
    );
    if (!_isCurrentUser(userId)) return;

    await database.transaction((transaction) async {
      for (final document in snapshot.docs) {
        final row = document.data();
        final name = row['badge_name'];
        final unlockedAt = _parseDate(row['unlocked_at']);
        if (name is! String || name.isEmpty || unlockedAt == null) continue;

        final existing = await transaction.query(
          'user_badges',
          where: 'user_id = ? AND badge_name = ?',
          whereArgs: [userId, name],
          limit: 1,
        );

        if (existing.isEmpty) {
          await transaction.insert('user_badges', {
            'id': '$userId:${document.id}',
            'user_id': userId,
            'badge_name': name,
            'unlocked_at': row['unlocked_at'],
            'sync_status': 1,
          });
        } else {
          await transaction.update(
            'user_badges',
            {'unlocked_at': row['unlocked_at'], 'sync_status': 1},
            where: 'user_id = ? AND badge_name = ?',
            whereArgs: [userId, name],
          );
        }
      }
    });
  }
}
