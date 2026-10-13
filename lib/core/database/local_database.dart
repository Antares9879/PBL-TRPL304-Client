import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class LocalDatabase {
  static final LocalDatabase instance = LocalDatabase._init();
  static Database? _database;

  LocalDatabase._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('smart_breeding.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const textNullable = 'TEXT';
    const integerType = 'INTEGER NOT NULL';

    // Tabel untuk antrean sinkronisasi offline (Queue)
    await db.execute('''
CREATE TABLE sync_queue (
  id $idType,
  endpoint $textType,
  method $textType,
  payload $textType,
  status $textNullable,
  created_at $textType
)
''');

    // Tabel untuk cache Domba
    await db.execute('''
CREATE TABLE domba_cache (
  id $integerType PRIMARY KEY,
  tag_id $textType,
  nama $textNullable,
  jenis_kelamin $textNullable,
  status $textNullable,
  rumpun $textNullable,
  sire_id INTEGER,
  dam_id INTEGER,
  created_at $textNullable,
  updated_at $textNullable,
  raw_json $textType
)
''');

    // Tabel untuk cache Perkawinan
    await db.execute('''
CREATE TABLE perkawinan_cache (
  id $integerType PRIMARY KEY,
  pejantan_id $integerType,
  induk_id $integerType,
  tanggal_kawin $textNullable,
  status $textNullable,
  petugas_id $integerType,
  created_at $textNullable,
  updated_at $textNullable,
  raw_json $textType
)
''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      const integerType = 'INTEGER NOT NULL';
      const textType = 'TEXT NOT NULL';
      const textNullable = 'TEXT';
      await db.execute('''
CREATE TABLE domba_cache_new (
  id $integerType PRIMARY KEY,
  tag_id $textType,
  nama $textNullable,
  jenis_kelamin $textNullable,
  status $textNullable,
  rumpun $textNullable,
  sire_id INTEGER,
  dam_id INTEGER,
  created_at $textNullable,
  updated_at $textNullable,
  raw_json $textType
)
''');
      await db.execute('''
INSERT INTO domba_cache_new (
  id, tag_id, nama, jenis_kelamin, status, rumpun, sire_id, dam_id,
  created_at, updated_at, raw_json
)
SELECT
  id, tag_id, nama, jenis_kelamin, status, rumpun, sire_id, dam_id,
  created_at, updated_at, raw_json
FROM domba_cache
''');
      await db.execute('DROP TABLE domba_cache');
      await db.execute(
        'ALTER TABLE domba_cache_new RENAME TO domba_cache',
      );
    }
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
