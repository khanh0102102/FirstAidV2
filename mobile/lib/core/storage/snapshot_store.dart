import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';

abstract interface class SnapshotStore {
  Future<String?> read();
  Future<void> replace(String snapshot);
}

abstract interface class ContentCache implements SnapshotStore {
  Future<Uint8List?> image(String id);
  Future<void> commit(
    String? previous,
    String payload,
    Map<String, Uint8List> images,
  );
}

class SqliteSnapshotStore implements ContentCache {
  SqliteSnapshotStore({this.factory, this.path = 'firstaid_v2_content.db'});
  final DatabaseFactory? factory;
  final String path;
  static final instance = SqliteSnapshotStore();
  Future<Database>? _opening;
  Future<Database> get _database =>
      _opening ??= _open().catchError((Object error) {
        _opening = null;
        throw error;
      });

  Future<void> close() async {
    final pending = _opening;
    if (pending != null) await (await pending).close();
    _opening = null;
  }

  Future<Database> _open() async {
    if (factory == null &&
        (kIsWeb ||
            !{
              TargetPlatform.android,
              TargetPlatform.iOS,
              TargetPlatform.macOS,
            }.contains(defaultTargetPlatform))) {
      throw UnsupportedError('Persistent storage requires a mobile device.');
    }
    return (factory ?? databaseFactory).openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 3,
        onUpgrade: (db, oldVersion, _) async {
          await _extraTables(db);
          if (oldVersion < 2) {
            await db.execute('DROP TABLE IF EXISTS facilities');
          }
        },
        onCreate: (db, _) async {
          await _extraTables(db);
          await db.execute(
            'CREATE TABLE snapshot (id INTEGER PRIMARY KEY CHECK(id = 1), payload TEXT NOT NULL)',
          );
        },
      ),
    );
  }

  Future<void> _extraTables(Database db) async {
    await db.execute(
      'CREATE TABLE IF NOT EXISTS lesson_images(id TEXT PRIMARY KEY, bytes BLOB NOT NULL)',
    );
    await db.execute(
      'CREATE TABLE IF NOT EXISTS preferences(name TEXT PRIMARY KEY, value TEXT NOT NULL)',
    );
  }

  Future<String?> preference(String key) async {
    final result = await (await _database).query(
      'preferences',
      where: 'name=?',
      whereArgs: [key],
      limit: 1,
    );
    return result.isEmpty ? null : result.first['value'] as String;
  }

  Future<void> setPreference(String key, String value) async {
    await (await _database).insert('preferences', {
      'name': key,
      'value': value,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Future<Uint8List?> image(String id) async {
    final rows = await (await _database).query(
      'lesson_images',
      columns: ['bytes'],
      where: 'id=?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first['bytes'] as Uint8List;
  }

  @override
  Future<void> commit(
    String? previous,
    String payload,
    Map<String, Uint8List> images,
  ) async {
    final db = await _database;
    await db.transaction((txn) async {
      final current = await txn.query(
        'snapshot',
        columns: ['payload'],
        limit: 1,
      );
      if ((current.isEmpty ? null : current.first['payload']) != previous) {
        throw StateError('Another synchronizer committed first');
      }
      await txn.delete('lesson_images');
      for (final entry in images.entries) {
        await txn.insert('lesson_images', {
          'id': entry.key,
          'bytes': entry.value,
        });
      }
      await txn.insert('snapshot', {
        'id': 1,
        'payload': payload,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    });
  }

  Future<String?> _read(String table, String where, List<Object?> args) async {
    try {
      final db = await _database;
      final rows = await db.query(
        table,
        where: where,
        whereArgs: args,
        limit: 1,
      );
      return rows.isEmpty ? null : rows.first['payload'] as String;
    } on MissingPluginException {
      _opening = null;
      return null;
    } on UnsupportedError {
      _opening = null;
      return null;
    }
  }

  @override
  Future<String?> read() => _read('snapshot', 'id = ?', [1]);
  @override
  Future<void> replace(String snapshot) async {
    final db = await _database;
    await db.transaction((txn) async {
      await txn.insert('snapshot', {
        'id': 1,
        'payload': snapshot,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    });
  }
}
