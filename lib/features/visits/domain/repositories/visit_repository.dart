import '../entities/visit.dart';

abstract interface class VisitRepository {
  Future<Visit> add(String shop, Outcome outcome, String note);
  Future<List<Visit>> day(DateTime date);
  Future<List<Visit>> pending();
  Future<Visit?> beginAttempt(String id);
  Future<void> finish(String id, {String? error});
}
