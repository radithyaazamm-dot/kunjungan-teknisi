import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await initDatabase();
    return _database!;
  }

  Future<Database> initDatabase() async {
    String path = join(await getDatabasesPath(), "kunjungan.db");

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE kunjungan(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            teknisi TEXT,
            site TEXT,
            pekerjaan TEXT,
            keterangan TEXT,
            latitude TEXT,
            longitude TEXT,
            foto TEXT,
            tanggal TEXT
          )
        ''');
      },
    );
  }

  Future<int> insertKunjungan(Map<String, dynamic> data) async {
    final db = await database;
    return await db.insert("kunjungan", data);
  }

  Future<List<Map<String, dynamic>>> getKunjungan() async {
    final db = await database;
    return await db.query(
      "kunjungan",
      orderBy: "id DESC",
    );
  }

  Future<int> hapusKunjungan(int id) async {
    final db = await database;
    return await db.delete(
      "kunjungan",
      where: "id = ?",
      whereArgs: [id],
    );
  }
}