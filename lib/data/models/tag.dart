// lib/data/models/tag.dart
import 'package:uuid/uuid.dart';

/// Tipos de tags
enum TagType {
  context('CONTEXT'),
  emotion('EMOTION');

  final String value;
  const TagType(this.value);

  static TagType fromString(String value) {
    return TagType.values.firstWhere(
      (e) => e.value == value,
      orElse: () => TagType.context,
    );
  }
}

/// Tags de contexto predefinidas - Onde
enum LocationTag {
  home('Casa', '🏠'),
  work('Trabalho', '💼'),
  street('Rua', '🚶'),
  bed('Cama', '🛏️'),
  tv('Frente à TV', '📺');

  final String label;
  final String emoji;
  const LocationTag(this.label, this.emoji);
}

/// Tags de contexto predefinidas - Com quem
enum CompanyTag {
  alone('Sozinho', '🧍'),
  family('Família', '👨‍👩‍👧‍👦'),
  coworkers('Colegas', '👥'),
  date('Date', '💑');

  final String label;
  final String emoji;
  const CompanyTag(this.label, this.emoji);
}

/// Tags de emoções predefinidas
enum EmotionTag {
  anxiety('Ansiedade', '😰'),
  sadness('Tristeza', '😢'),
  anger('Raiva', '😠'),
  joy('Alegria', '😊'),
  boredom('Tédio', '😑'),
  guilt('Culpa', '😔'),
  stress('Estresse', '😤'),
  neutral('Neutro', '😐');

  final String label;
  final String emoji;
  const EmotionTag(this.label, this.emoji);
}

/// Modelo de Tag
class Tag {
  final String id;
  final String eventId;
  final String tagName;
  final TagType tagType;

  Tag({
    String? id,
    required this.eventId,
    required this.tagName,
    required this.tagType,
  }) : id = id ?? const Uuid().v4();

  /// Cria tag de contexto (localização)
  factory Tag.location({
    required String eventId,
    required LocationTag location,
  }) {
    return Tag(
      eventId: eventId,
      tagName: location.label,
      tagType: TagType.context,
    );
  }

  /// Cria tag de contexto (companhia)
  factory Tag.company({required String eventId, required CompanyTag company}) {
    return Tag(
      eventId: eventId,
      tagName: company.label,
      tagType: TagType.context,
    );
  }

  /// Cria tag de emoção
  factory Tag.emotion({required String eventId, required EmotionTag emotion}) {
    return Tag(
      eventId: eventId,
      tagName: emotion.label,
      tagType: TagType.emotion,
    );
  }

  /// Converte para Map (para SQLite)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'event_id': eventId,
      'tag_name': tagName,
      'tag_type': tagType.value,
    };
  }

  /// Cria a partir de Map (do SQLite)
  factory Tag.fromMap(Map<String, dynamic> map) {
    return Tag(
      id: map['id'] as String,
      eventId: map['event_id'] as String,
      tagName: map['tag_name'] as String,
      tagType: TagType.fromString(map['tag_type'] as String),
    );
  }

  /// Copia com modificações
  Tag copyWith({
    String? id,
    String? eventId,
    String? tagName,
    TagType? tagType,
  }) {
    return Tag(
      id: id ?? this.id,
      eventId: eventId ?? this.eventId,
      tagName: tagName ?? this.tagName,
      tagType: tagType ?? this.tagType,
    );
  }

  /// Getters de conveniência
  bool get isContext => tagType == TagType.context;
  bool get isEmotion => tagType == TagType.emotion;

  /// Emoji da tag
  String get emoji {
    // Localização
    for (var loc in LocationTag.values) {
      if (loc.label == tagName) return loc.emoji;
    }
    // Companhia
    for (var comp in CompanyTag.values) {
      if (comp.label == tagName) return comp.emoji;
    }
    // Emoção
    for (var em in EmotionTag.values) {
      if (em.label == tagName) return em.emoji;
    }
    return '🏷️';
  }
}
