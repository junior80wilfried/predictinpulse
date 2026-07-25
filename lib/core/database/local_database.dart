import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class LocalDatabase {
  static final LocalDatabase _instance = LocalDatabase._internal();
  factory LocalDatabase() => _instance;
  LocalDatabase._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'agrosense.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Table des cultures
    await db.execute('''
      CREATE TABLE cultures (
        id INTEGER PRIMARY KEY,
        nom TEXT NOT NULL,
        couleur TEXT
      )
    ''');

    // Table des prédictions de rendement
    await db.execute('''
      CREATE TABLE rendements (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        culture_id INTEGER,
        superficie_ha REAL,
        type_sol TEXT,
        saison TEXT,
        pluviometrie TEXT,
        rendement_estime_t_ha REAL,
        production_totale_kg REAL,
        revenu_estime_fcfa REAL,
        created_at TEXT,
        FOREIGN KEY (culture_id) REFERENCES cultures (id)
      )
    ''');
  }

  // --- Helpers pour les Rendements ---

  Future<int> insertRendement(Map<String, dynamic> row) async {
    Database db = await database;
    return await db.insert('rendements', row);
  }

  Future<List<Map<String, dynamic>>> getRendements() async {
    Database db = await database;
    return await db.query('rendements', orderBy: 'created_at DESC');
  }

  // --- Helpers pour les Cultures ---

  Future<void> saveCultures(List<Map<String, dynamic>> cultures) async {
    Database db = await database;
    Batch batch = db.batch();
    for (var culture in cultures) {
      batch.insert('cultures', culture, conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }

  Future<List<Map<String, dynamic>>> getCultures() async {
    Database db = await database;
    return await db.query('cultures');
  }
}
