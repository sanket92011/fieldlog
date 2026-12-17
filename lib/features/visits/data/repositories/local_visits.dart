import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/visit.dart';
import '../../domain/repositories/visit_repository.dart';
import '../models/visit_mapper.dart';

class LocalVisits implements VisitRepository {
  LocalVisits(this.db);
  final Database db;
  @override
  Future<Visit> add(String shop, Outcome outcome, String note) async {
    if (shop.trim().isEmpty) throw ArgumentError('Missing name');
    final v = Visit(
      const Uuid().v4(),
      shop.trim(),
      outcome,
      note.trim().isEmpty ? null : note.trim(),
      DateTime.now(),
    );
    await db.insert('visits', encode(v));
    return v;
  }

  @override
  Future<List<Visit>> day(DateTime date) async {
    final start = DateTime(date.year, date.month, date.day);
    return (await db.query(
      'visits',
      where: 'created_at >= ? AND created_at < ?',
      whereArgs: [
        start.millisecondsSinceEpoch,
        DateTime(date.year, date.month, date.day + 1).millisecondsSinceEpoch,
      ],
      orderBy: 'created_at DESC',
    )).map(decode).toList();
  }

  static const waiting = "sync_status='pending'";
  @override
  Future<List<Visit>> pending() async => (await db.query(
    'visits',
    where: waiting,
    orderBy: 'created_at',
  )).map(decode).toList();
  @override
  Future<Visit?> beginAttempt(String id) => db.transaction((t) async {
    const match = 'id=? AND $waiting';
    if (await t.update(
          'visits',
          {'last_attempt_at': DateTime.now().millisecondsSinceEpoch},
          where: match,
          whereArgs: [id],
        ) ==
        0) {
      return null;
    }
    return decode(
      (await t.query('visits', where: match, whereArgs: [id])).single,
    );
  });
  @override
  Future<void> finish(String id, {String? error}) async {
    if (error == null) {
      await db.update(
        'visits',
        {
          'sync_status': 'synced',
          'last_error': null,
          'synced_at': DateTime.now().millisecondsSinceEpoch,
        },
        where: 'id=? AND $waiting',
        whereArgs: [id],
      );
    } else {
      await db.rawUpdate(
        'UPDATE visits SET retry_count=retry_count+1,last_error=? WHERE id=? AND $waiting',
        [error, id],
      );
    }
  }
}
