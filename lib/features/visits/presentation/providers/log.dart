import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/network/network_simulator.dart';
import '../../data/repositories/local_visits.dart';
import '../../data/services/sync.dart';
import '../../domain/entities/visit.dart';
import '../../domain/repositories/visit_repository.dart';

final logProvider = ChangeNotifierProvider((_) => VisitLog());

class VisitLog extends ChangeNotifier {
  final network = NetworkSimulator();
  late final VisitRepository repo;
  late final SyncService sync;
  List<Visit> today = [];
  int waiting = 0;
  bool ready = false;
  String? issue;
  Timer? midnight;
  VisitLog() {
    init();
  }
  Future<void> init() async {
    try {
      repo = LocalVisits(await openLog());
      sync = SyncService(repo, FakeApi(network).send, () {
        notifyListeners();
        refresh();
      });
      ready = true;
      await refresh();
      run();
    } catch (_) {
      issue = 'Could not open local storage. Restart FieldLog.';
      notifyListeners();
    }
  }

  int version = 0;
  Future<void> refresh() async {
    if (!ready) return;
    final current = ++version;
    final now = DateTime.now();
    midnight?.cancel();
    midnight = Timer(
      DateTime(now.year, now.month, now.day + 1).difference(now),
      refresh,
    );
    try {
      final rows = await repo.day(now);
      final count = (await repo.pending()).length;
      if (current != version) return;
      today = rows;
      waiting = count;
      issue = null;
    } catch (_) {
      issue = 'Could not refresh visits. Pull down to retry.';
    }
    notifyListeners();
  }

  Future<void> save(String shop, Outcome outcome, String note) async {
    final visit = await repo.add(shop, outcome, note);
    await refresh();
    if (network.online) unawaited(run(visit.id));
  }

  Future<void> run([String? id]) async {
    if (!network.online || !ready) return;
    try {
      if (id == null) {
        await sync.all(online: () => network.online);
      } else {
        await sync.one(id);
      }
    } catch (_) {
      issue = 'Could not update local sync status. Please retry.';
      notifyListeners();
    }
  }

  void toggle() {
    network.toggle();
    notifyListeners();
    if (network.online) run();
  }

  @override
  void dispose() {
    midnight?.cancel();
    super.dispose();
  }
}
