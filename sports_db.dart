import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/team_model.dart';

class SportsDb {
  static final SportsDb instance = SportsDb._init();
  static Database? _database;

  SportsDb._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('sports_tracker.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE favorite_teams (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        league TEXT NOT NULL,
        badgeUrl TEXT NOT NULL,
        note TEXT NOT NULL
      )
    ''');
  }

  Future<void> saveTeam(Team team) async {
    final db = await instance.database;
    await db.insert(
      'favorite_teams',
      team.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Team>> getFavoriteTeams() async {
    final db = await instance.database;
    final result = await db.query('favorite_teams', orderBy: 'name ASC');
    return result.map((map) => Team.fromMap(map)).toList();
  }

  Future<void> updateNote(String id, String note) async {
    final db = await instance.database;
    await db.update(
      'favorite_teams',
      {'note': note},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteTeam(String id) async {
    final db = await instance.database;
    await db.delete(
      'favorite_teams',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}