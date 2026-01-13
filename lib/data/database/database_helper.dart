// lib/data/database/database_helper.dart
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

/// Helper para gerenciamento do banco de dados SQLite
class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final String path = join(await getDatabasesPath(), 'ufood.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Tabela principal de eventos (Timeline)
    await db.execute('''
      CREATE TABLE Events (
        id TEXT PRIMARY KEY,
        datetime INTEGER NOT NULL,
        type TEXT NOT NULL,
        content_text TEXT,
        audio_path TEXT,
        image_path TEXT,
        satiety_level INTEGER,
        taste_level INTEGER,
        emotion_category TEXT,
        dominant_feeling TEXT
      )
    ''');

    // Tabela de Tags (Contexto e Emoções)
    await db.execute('''
      CREATE TABLE Tags (
        id TEXT PRIMARY KEY,
        event_id TEXT NOT NULL,
        tag_name TEXT NOT NULL,
        tag_type TEXT NOT NULL,
        FOREIGN KEY (event_id) REFERENCES Events(id) ON DELETE CASCADE
      )
    ''');

    // Índices para performance
    await db.execute('CREATE INDEX idx_events_datetime ON Events(datetime)');
    await db.execute('CREATE INDEX idx_events_type ON Events(type)');
    await db.execute('CREATE INDEX idx_tags_event_id ON Tags(event_id)');
    await db.execute('CREATE INDEX idx_tags_type ON Tags(tag_type)');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Futuras migrações
  }

  /// Fecha o banco de dados
  Future<void> close() async {
    final db = await database;
    db.close();
    _database = null;
  }

  /// Limpa todos os dados (para debug)
  Future<void> clearAll() async {
    final db = await database;
    await db.delete('Tags');
    await db.delete('Events');
  }
}
