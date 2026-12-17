import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/activity_entry.dart';

class AppDatabase {
  AppDatabase._();

  static final AppDatabase instance = AppDatabase._();
  static const _databaseName = 'pracfolio.db';
  static const _databaseVersion = 1;

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    final root = await getDatabasesPath();
    _database = await openDatabase(
      p.join(root, _databaseName),
      version: _databaseVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE activities (
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            description TEXT NOT NULL DEFAULT '',
            category TEXT NOT NULL,
            activity_date TEXT NOT NULL,
            duration_minutes INTEGER NOT NULL CHECK(duration_minutes > 0),
            status TEXT NOT NULL DEFAULT 'Draft',
            created_at TEXT NOT NULL
          )
        ''');
        await db.execute(
          'CREATE INDEX activities_date_idx ON activities(activity_date DESC)',
        );
      },
    );
    return _database!;
  }

  Future<List<ActivityEntry>> getActivities() async {
    final db = await database;
    final rows = await db.query('activities', orderBy: 'activity_date DESC');
    return rows.map(ActivityEntry.fromMap).toList(growable: false);
  }

  Future<void> saveActivity(ActivityEntry entry) async {
    final db = await database;
    await db.insert(
      'activities',
      entry.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteActivity(String id) async {
    final db = await database;
    await db.delete('activities', where: 'id = ?', whereArgs: [id]);
  }
}
