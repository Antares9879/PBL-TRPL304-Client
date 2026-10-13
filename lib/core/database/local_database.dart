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
      version: 1,
      onCreate: _createDB,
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
  sire_id $integerType,
  dam_id $integerType,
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

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
