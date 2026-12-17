import '../../../../core/network/network_simulator.dart';
import '../../domain/entities/visit.dart';
import '../../domain/repositories/visit_repository.dart';

typedef Upload = Future<void> Function(Visit visit);

class FakeApi {
  FakeApi(this.network);
  final NetworkSimulator network;
  int firstAttempts = 0;
  final accepted = <String>{};
  Future<void> send(Visit v) async {
    final generation = network.generation;
    if (!network.online) throw Exception('Offline');
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (!network.online || generation != network.generation) {
      throw Exception('Connection interrupted');
    }
    if (accepted.contains(v.id)) return;
    if (v.failures == 0 && ++firstAttempts % 3 == 0) {
      throw Exception('Service unavailable');
    }
    accepted.add(v.id);
  }
}

class SyncService {
  SyncService(this.repo, this.upload, this.changed);
  final VisitRepository repo;
  final Upload upload;
  final void Function() changed;
  final active = <String>{};
  bool bulk = false;
  Future<void> one(String id) async {
    if (!active.add(id)) return;
    try {
      changed();
      final v = await repo.beginAttempt(id);
      if (v == null) return;
      String? error;
      try {
        await upload(v);
      } catch (e) {
        error = e.toString().replaceFirst('Exception: ', '');
      }
      await repo.finish(id, error: error);
    } finally {
      active.remove(id);
      changed();
    }
  }

  Future<void> all({bool Function()? online}) async {
    if (bulk) return;
    bulk = true;
    try {
      changed();
      for (final v in await repo.pending()) {
        if (online != null && !online()) break;
        await one(v.id);
      }
    } finally {
      bulk = false;
      changed();
    }
  }
}
