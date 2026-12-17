import '../../domain/entities/visit.dart';

Visit decode(Map<String, Object?> row) => Visit(
  row['id'] as String,
  row['shop_name'] as String,
  Outcome.values.byName(row['outcome'] as String),
  row['note'] as String?,
  DateTime.fromMillisecondsSinceEpoch(row['created_at'] as int),
  synced: row['sync_status'] == 'synced',
  failures: row['retry_count'] as int,
  error: row['last_error'] as String?,
);
Map<String, Object?> encode(Visit v) => {
  'id': v.id,
  'shop_name': v.shop,
  'outcome': v.outcome.name,
  'note': v.note,
  'created_at': v.created.millisecondsSinceEpoch,
};
