// lib/data/repositories/event_repository.dart
import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../models/event.dart';
import '../models/tag.dart';

/// Repositório para gerenciamento de Events
class EventRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  /// Insere um novo evento
  Future<void> insert(Event event, {List<Tag>? tags}) async {
    final db = await _dbHelper.database;

    await db.transaction((txn) async {
      await txn.insert(
        'Events',
        event.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      if (tags != null) {
        for (var tag in tags) {
          await txn.insert(
            'Tags',
            tag.toMap(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      }
    });
  }

  /// Atualiza um evento existente
  Future<void> update(Event event, {List<Tag>? tags}) async {
    final db = await _dbHelper.database;

    await db.transaction((txn) async {
      await txn.update(
        'Events',
        event.toMap(),
        where: 'id = ?',
        whereArgs: [event.id],
      );

      if (tags != null) {
        // Remove tags antigas
        await txn.delete('Tags', where: 'event_id = ?', whereArgs: [event.id]);
        // Insere novas tags
        for (var tag in tags) {
          await txn.insert('Tags', tag.toMap());
        }
      }
    });
  }

  /// Remove um evento
  Future<void> delete(String id) async {
    final db = await _dbHelper.database;
    await db.transaction((txn) async {
      await txn.delete('Tags', where: 'event_id = ?', whereArgs: [id]);
      await txn.delete('Events', where: 'id = ?', whereArgs: [id]);
    });
  }

  /// Busca evento por ID
  Future<Event?> getById(String id) async {
    final db = await _dbHelper.database;
    final maps = await db.query('Events', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return Event.fromMap(maps.first);
  }

  /// Busca todos os eventos de um dia específico
  Future<List<Event>> getByDate(DateTime date) async {
    final db = await _dbHelper.database;

    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final maps = await db.query(
      'Events',
      where: 'datetime >= ? AND datetime < ?',
      whereArgs: [
        startOfDay.millisecondsSinceEpoch,
        endOfDay.millisecondsSinceEpoch,
      ],
      orderBy: 'datetime DESC',
    );

    return maps.map((map) => Event.fromMap(map)).toList();
  }

  /// Busca eventos em um período
  Future<List<Event>> getByDateRange(DateTime start, DateTime end) async {
    final db = await _dbHelper.database;

    final maps = await db.query(
      'Events',
      where: 'datetime >= ? AND datetime <= ?',
      whereArgs: [start.millisecondsSinceEpoch, end.millisecondsSinceEpoch],
      orderBy: 'datetime DESC',
    );

    return maps.map((map) => Event.fromMap(map)).toList();
  }

  /// Busca todos os eventos
  Future<List<Event>> getAll() async {
    final db = await _dbHelper.database;
    final maps = await db.query('Events', orderBy: 'datetime DESC');
    return maps.map((map) => Event.fromMap(map)).toList();
  }

  /// Busca eventos por tipo
  Future<List<Event>> getByType(EventType type) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'Events',
      where: 'type = ?',
      whereArgs: [type.value],
      orderBy: 'datetime DESC',
    );
    return maps.map((map) => Event.fromMap(map)).toList();
  }

  /// Busca tags de um evento
  Future<List<Tag>> getTagsForEvent(String eventId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'Tags',
      where: 'event_id = ?',
      whereArgs: [eventId],
    );
    return maps.map((map) => Tag.fromMap(map)).toList();
  }

  /// Busca todos os textos para análise (nuvem de palavras)
  Future<List<String>> getAllTexts() async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'Events',
      columns: ['content_text'],
      where: 'content_text IS NOT NULL AND content_text != ""',
    );
    return maps.map((map) => map['content_text'] as String).toList();
  }

  /// Busca emoção dominante por dia (para calendário de humor)
  Future<Map<DateTime, String?>> getDominantFeelingsByMonth(
    int year,
    int month,
  ) async {
    final db = await _dbHelper.database;

    final startOfMonth = DateTime(year, month, 1);
    final endOfMonth = DateTime(year, month + 1, 0, 23, 59, 59);

    final maps = await db.query(
      'Events',
      columns: ['datetime', 'dominant_feeling'],
      where:
          'datetime >= ? AND datetime <= ? AND type = ? AND dominant_feeling IS NOT NULL',
      whereArgs: [
        startOfMonth.millisecondsSinceEpoch,
        endOfMonth.millisecondsSinceEpoch,
        EventType.feeling.value,
      ],
    );

    final Map<DateTime, Map<String, int>> dailyCounts = {};

    for (var map in maps) {
      final datetime = DateTime.fromMillisecondsSinceEpoch(
        map['datetime'] as int,
      );
      final dateOnly = DateTime(datetime.year, datetime.month, datetime.day);
      final feeling = map['dominant_feeling'] as String;

      dailyCounts.putIfAbsent(dateOnly, () => {});
      dailyCounts[dateOnly]![feeling] =
          (dailyCounts[dateOnly]![feeling] ?? 0) + 1;
    }

    final Map<DateTime, String?> result = {};
    dailyCounts.forEach((date, counts) {
      String? dominant;
      int maxCount = 0;
      counts.forEach((feeling, count) {
        if (count > maxCount) {
          maxCount = count;
          dominant = feeling;
        }
      });
      result[date] = dominant;
    });

    return result;
  }

  /// Conta eventos por tipo em um período
  Future<Map<EventType, int>> countByType(DateTime start, DateTime end) async {
    final db = await _dbHelper.database;

    final result = await db.rawQuery(
      '''
      SELECT type, COUNT(*) as count 
      FROM Events 
      WHERE datetime >= ? AND datetime <= ?
      GROUP BY type
    ''',
      [start.millisecondsSinceEpoch, end.millisecondsSinceEpoch],
    );

    final Map<EventType, int> counts = {
      EventType.food: 0,
      EventType.feeling: 0,
    };

    for (var row in result) {
      final type = EventType.fromString(row['type'] as String);
      counts[type] = row['count'] as int;
    }

    return counts;
  }
}
