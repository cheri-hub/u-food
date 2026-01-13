// lib/data/models/event.dart
import 'package:uuid/uuid.dart';

/// Tipos de eventos
enum EventType {
  food('FOOD'),
  feeling('FEELING');

  final String value;
  const EventType(this.value);

  static EventType fromString(String value) {
    return EventType.values.firstWhere(
      (e) => e.value == value,
      orElse: () => EventType.feeling,
    );
  }
}

/// Categorias emocionais (Triagem da Fome)
enum EmotionCategory {
  necessity('Necessidade', 'Fome do Corpo'),
  demand('Demanda', 'Fome do Coração'),
  compulsion('Compulsão', 'Urgência do Id');

  final String value;
  final String label;
  const EmotionCategory(this.value, this.label);

  static EmotionCategory? fromString(String? value) {
    if (value == null) return null;
    return EmotionCategory.values.firstWhere(
      (e) => e.value == value,
      orElse: () => EmotionCategory.necessity,
    );
  }
}

/// Níveis de sabor
enum TasteLevel {
  tasty(1, 'Gostoso', '😋'),
  neutral(2, 'Neutro', '😐'),
  bad(3, 'Ruim', '😖'),
  notFelt(4, 'Não senti', '🫥');

  final int value;
  final String label;
  final String emoji;
  const TasteLevel(this.value, this.label, this.emoji);

  static TasteLevel? fromValue(int? value) {
    if (value == null) return null;
    return TasteLevel.values.firstWhere(
      (e) => e.value == value,
      orElse: () => TasteLevel.neutral,
    );
  }
}

/// Níveis de saciedade
enum SatietyLevel {
  light(1, 'Leve', '🪶'),
  satisfied(2, 'Satisfeito', '✨'),
  stuffed(3, 'Estufado', '🫃');

  final int value;
  final String label;
  final String emoji;
  const SatietyLevel(this.value, this.label, this.emoji);

  static SatietyLevel? fromValue(int? value) {
    if (value == null) return null;
    return SatietyLevel.values.firstWhere(
      (e) => e.value == value,
      orElse: () => SatietyLevel.satisfied,
    );
  }
}

/// Modelo de Evento (Alimentar ou Emocional)
class Event {
  final String id;
  final DateTime datetime;
  final EventType type;
  final String? contentText;
  final String? audioPath;
  final String? imagePath;

  // Campos específicos de Comida
  final int? satietyLevel;
  final int? tasteLevel;

  // Campos específicos de Sentimento
  final String? emotionCategory;
  final String? dominantFeeling;

  Event({
    String? id,
    DateTime? datetime,
    required this.type,
    this.contentText,
    this.audioPath,
    this.imagePath,
    this.satietyLevel,
    this.tasteLevel,
    this.emotionCategory,
    this.dominantFeeling,
  }) : id = id ?? const Uuid().v4(),
       datetime = datetime ?? DateTime.now();

  /// Cria um evento de comida
  factory Event.food({
    String? id,
    DateTime? datetime,
    required String description,
    String? imagePath,
    required int satietyLevel,
    required int tasteLevel,
  }) {
    return Event(
      id: id,
      datetime: datetime,
      type: EventType.food,
      contentText: description,
      imagePath: imagePath,
      satietyLevel: satietyLevel,
      tasteLevel: tasteLevel,
    );
  }

  /// Cria um evento de sentimento
  factory Event.feeling({
    String? id,
    DateTime? datetime,
    String? text,
    String? audioPath,
    required String emotionCategory,
    String? dominantFeeling,
  }) {
    return Event(
      id: id,
      datetime: datetime,
      type: EventType.feeling,
      contentText: text,
      audioPath: audioPath,
      emotionCategory: emotionCategory,
      dominantFeeling: dominantFeeling,
    );
  }

  /// Converte para Map (para SQLite)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'datetime': datetime.millisecondsSinceEpoch,
      'type': type.value,
      'content_text': contentText,
      'audio_path': audioPath,
      'image_path': imagePath,
      'satiety_level': satietyLevel,
      'taste_level': tasteLevel,
      'emotion_category': emotionCategory,
      'dominant_feeling': dominantFeeling,
    };
  }

  /// Cria a partir de Map (do SQLite)
  factory Event.fromMap(Map<String, dynamic> map) {
    return Event(
      id: map['id'] as String,
      datetime: DateTime.fromMillisecondsSinceEpoch(map['datetime'] as int),
      type: EventType.fromString(map['type'] as String),
      contentText: map['content_text'] as String?,
      audioPath: map['audio_path'] as String?,
      imagePath: map['image_path'] as String?,
      satietyLevel: map['satiety_level'] as int?,
      tasteLevel: map['taste_level'] as int?,
      emotionCategory: map['emotion_category'] as String?,
      dominantFeeling: map['dominant_feeling'] as String?,
    );
  }

  /// Copia com modificações
  Event copyWith({
    String? id,
    DateTime? datetime,
    EventType? type,
    String? contentText,
    String? audioPath,
    String? imagePath,
    int? satietyLevel,
    int? tasteLevel,
    String? emotionCategory,
    String? dominantFeeling,
  }) {
    return Event(
      id: id ?? this.id,
      datetime: datetime ?? this.datetime,
      type: type ?? this.type,
      contentText: contentText ?? this.contentText,
      audioPath: audioPath ?? this.audioPath,
      imagePath: imagePath ?? this.imagePath,
      satietyLevel: satietyLevel ?? this.satietyLevel,
      tasteLevel: tasteLevel ?? this.tasteLevel,
      emotionCategory: emotionCategory ?? this.emotionCategory,
      dominantFeeling: dominantFeeling ?? this.dominantFeeling,
    );
  }

  /// Getters de conveniência
  bool get isFood => type == EventType.food;
  bool get isFeeling => type == EventType.feeling;

  TasteLevel? get taste => TasteLevel.fromValue(tasteLevel);
  SatietyLevel? get satiety => SatietyLevel.fromValue(satietyLevel);
  EmotionCategory? get emotion => EmotionCategory.fromString(emotionCategory);

  /// Emoji representativo do evento
  String get emoji {
    if (isFood) return '🍽️';
    switch (dominantFeeling?.toLowerCase()) {
      case 'ansiedade':
        return '😰';
      case 'tristeza':
        return '😢';
      case 'raiva':
        return '😠';
      case 'alegria':
        return '😊';
      case 'tédio':
        return '😑';
      case 'culpa':
        return '😔';
      case 'estresse':
        return '😤';
      default:
        return '😶';
    }
  }
}
