import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'dart:io';
import 'dart:async';

import 'package:fieldlog/core/database/app_database.dart';
import 'package:fieldlog/features/visits/data/repositories/local_visits.dart';
import 'package:fieldlog/features/visits/data/services/sync.dart';
import 'package:fieldlog/features/visits/domain/entities/visit.dart';
import 'package:fieldlog/features/visits/presentation/screens/add_visit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  group('Local queue', () {
    late Directory dir;
    late LocalVisits repo;
    Future<void> open() async {
      repo = LocalVisits(
        await openLog(factory: databaseFactoryFfi, path: '${dir.path}/log.db'),
      );
    }

    late Visit v;
    setUp(() async {
      dir = await Directory.systemTemp.createTemp();
      await open();
      v = await repo.add(' Shop ', Outcome.closed, 'Note');
    });
    tearDown(() async {
      await repo.db.close();
      await dir.delete(recursive: true);
    });
    test('pending survives restart', () async {
      await repo.db.close();
      await open();
      final row = (await repo.pending()).single;
      expect(row.id, v.id);
      expect(row.shop, 'Shop');
      expect(row.note, 'Note');
    });
    test('failure persists then retry confirms once', () async {
      var calls = 0;
      final sync = SyncService(repo, (_) async {
        if (++calls == 1) throw Exception('Offline');
      }, () {});
      await sync.all();
      await repo.db.close();
      await open();
      final failed = (await repo.pending()).single;
      expect(failed.error, 'Offline');
      expect(failed.failures, 1);
      final retry = SyncService(repo, (_) async {
        calls++;
      }, () {});
      await retry.one(v.id);
      final row = (await repo.day(v.created)).single;
      expect(row.synced, true);
      expect(row.error, isNull);
      await retry.one(v.id);
      await retry.all();
      expect(calls, 2);
    });
    test(
      'overlapping requests coalesce and batch tolerates failures',
      () async {
        final other = await repo.add('B', Outcome.interested, '');
        final gate = Completer<void>();
        var calls = 0;
        final sync = SyncService(repo, (visit) async {
          calls++;
          await gate.future;
          if (visit.id == other.id) throw Exception('busy');
        }, () {});
        final first = sync.one(v.id);
        await sync.one(v.id);
        gate.complete();
        await first;
        await sync.all();
        expect(calls, 2);
        expect((await repo.pending()).single.id, other.id);
      },
    );
  });
  testWidgets('required fields block save', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: AddVisit())),
    );
    await tester.ensureVisible(find.text('Save Visit'));
    await tester.tap(find.text('Save Visit'));
    await tester.pump();
    expect(find.text('Enter a shop name'), findsOneWidget);
    expect(find.text('Select an outcome'), findsOneWidget);
  });
}
