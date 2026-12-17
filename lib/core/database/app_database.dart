import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;

Future<Database> openLog({DatabaseFactory? factory, String? path}) async {
  final f = factory ?? databaseFactory;
  return f.openDatabase(
    path ?? p.join(await f.getDatabasesPath(), 'fieldlog.db'),
    options: OpenDatabaseOptions(
      version: 1,
      onCreate: (db, _) async {
        await db.execute(
          """CREATE TABLE visits(
 id TEXT PRIMARY KEY NOT NULL, shop_name TEXT NOT NULL, outcome TEXT NOT NULL, note TEXT,
 created_at INTEGER NOT NULL, sync_status TEXT NOT NULL DEFAULT 'pending' CHECK(sync_status IN ('pending','synced')),
 retry_count INTEGER NOT NULL DEFAULT 0,last_error TEXT,last_attempt_at INTEGER,synced_at INTEGER)""",
        );
        for (final column in ['created_at', 'sync_status']) {
          await db.execute('CREATE INDEX idx_$column ON visits($column)');
        }
      },
    ),
  );
}
