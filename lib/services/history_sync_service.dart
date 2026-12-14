import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'database_service.dart';

class HistorySyncService {
  static final instance = HistorySyncService._();

  HistorySyncService._();

  bool _syncing = false;

  DateTime? _updatedAt(Map<String, dynamic>? row) {
    final value = row?['updated_at'];
    if (value is! String) return null;
    return DateTime.tryParse(value);
  }

  Map<String, dynamic> _fields(Map<String, dynamic> row) {
    return {
      'break_type': row['break_type'],
      'duration': row['duration'],
      'completed_at': row['completed_at'],
      'updated_at': row['updated_at'],
      'is_deleted': row['is_deleted'],
    };
  }

  bool _valid(Map<String, dynamic> row) {
    final completedAt = row['completed_at'];
    final duration = row['duration'];
    final deleted = row['is_deleted'];
    return row['break_type'] is String &&
        duration is int &&
        duration > 0 &&
        completedAt is String &&
        DateTime.tryParse(completedAt) != null &&
        _updatedAt(row) != null &&
        (deleted == 0 || deleted == 1);
  }

  // Upload pending edits and download the latest history for this account.
  Future<void> sync() async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null || _syncing) return;

    _syncing = true;
    try {
      final database = await DatabaseService.instance.database;
      final firestore = FirebaseFirestore.instance;
      final history = firestore
          .collection('users')
          .doc(userId)
          .collection('break_logs');

      final pending = await database.query(
        'break_logs',
        where: 'user_id = ? AND sync_status = 0',
        whereArgs: [userId],
      );

      for (final row in pending) {
        if (FirebaseAuth.instance.currentUser?.uid != userId) return;

        final id = row['id'] as String;
        final localTime = _updatedAt(row);
        if (localTime == null || !_valid(row)) continue;

        final reference = history.doc(id);
        await firestore.runTransaction<void>((transaction) async {
          final snapshot = await transaction.get(reference);
          final cloudTime = _updatedAt(snapshot.data());

          if (cloudTime == null || localTime.isAfter(cloudTime)) {
            // Keep deleted records as markers so other devices can hide them.
            transaction.set(reference, _fields(row));
          }
        });
      }

      final snapshot = await history.get(
        const GetOptions(source: Source.server),
      );
      if (FirebaseAuth.instance.currentUser?.uid != userId) return;

      await database.transaction((transaction) async {
        for (final document in snapshot.docs) {
          final cloud = document.data();
          if (!_valid(cloud)) continue;

          final rows = await transaction.query(
            'break_logs',
            where: 'id = ?',
            whereArgs: [document.id],
            limit: 1,
          );

          final local = rows.isEmpty ? null : rows.first;
          if (local != null && local['user_id'] != userId) continue;

          final localTime = _updatedAt(local);
          final cloudTime = _updatedAt(cloud)!;
          if (localTime != null && localTime.isAfter(cloudTime)) continue;

          final values = {
            ..._fields(cloud),
            'id': document.id,
            'user_id': userId,
            'sync_status': 1,
          };

          if (local == null) {
            await transaction.insert('break_logs', values);
          } else {
            await transaction.update(
              'break_logs',
              values,
              where: 'id = ? AND user_id = ?',
              whereArgs: [document.id, userId],
            );
          }
        }
      });
    } catch (error) {
      debugPrint('History sync could not complete: $error');
    } finally {
      _syncing = false;
    }
  }
}
