
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class OfflineService {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;

    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'yemen_stories.db');

    _database = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE stories (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            url TEXT NOT NULL UNIQUE,
            content TEXT NOT NULL,
            saved_at TEXT NOT NULL
          )
        ''');
      },
    );

    return _database!;
  }

  static Future<void> saveStory({
    required String title,
    required String url,
    required String content,
  }) async {
    if (url.isEmpty || content.trim().isEmpty) return;

    final db = await database;

    await db.insert(
      'stories',
      {
        'title': title,
        'url': url,
        'content': content,
        'saved_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<List<Map<String, dynamic>>> getStories({
    String query = '',
  }) async {
    final db = await database;

    if (query.trim().isEmpty) {
      return db.query(
        'stories',
        orderBy: 'id DESC',
      );
    }

    return db.query(
      'stories',
      where: 'title LIKE ? OR content LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
      orderBy: 'id DESC',
    );
  }

  static Future<void> deleteStory(String url) async {
    final db = await database;

    await db.delete(
      'stories',
      where: 'url = ?',
      whereArgs: [url],
    );
  }
}
