// lib/providers/events_provider.dart
import 'package:flutter/foundation.dart';
import '../data/models/event.dart';
import '../data/models/tag.dart';
import '../data/repositories/event_repository.dart';

/// Provider para gerenciamento de estado dos eventos
class EventsProvider extends ChangeNotifier {
  final EventRepository _repository = EventRepository();

  List<Event> _events = [];
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;
  String? _error;

  // Getters
  List<Event> get events => _events;
  DateTime get selectedDate => _selectedDate;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Carrega eventos do dia selecionado
  Future<void> loadEventsForDate(DateTime date) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _selectedDate = date;
      _events = await _repository.getByDate(date);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Carrega eventos de hoje
  Future<void> loadTodayEvents() async {
    await loadEventsForDate(DateTime.now());
  }

  /// Adiciona evento de comida
  Future<void> addFoodEvent({
    required String description,
    String? imagePath,
    required int satietyLevel,
    required int tasteLevel,
    LocationTag? location,
    CompanyTag? company,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final event = Event.food(
        description: description,
        imagePath: imagePath,
        satietyLevel: satietyLevel,
        tasteLevel: tasteLevel,
      );

      final List<Tag> tags = [];
      if (location != null) {
        tags.add(Tag.location(eventId: event.id, location: location));
      }
      if (company != null) {
        tags.add(Tag.company(eventId: event.id, company: company));
      }

      await _repository.insert(event, tags: tags);
      await loadEventsForDate(_selectedDate);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  /// Adiciona evento de sentimento
  Future<void> addFeelingEvent({
    String? text,
    String? audioPath,
    required String emotionCategory,
    required String dominantFeeling,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final event = Event.feeling(
        text: text,
        audioPath: audioPath,
        emotionCategory: emotionCategory,
        dominantFeeling: dominantFeeling,
      );

      final tag = Tag.emotion(
        eventId: event.id,
        emotion: EmotionTag.values.firstWhere(
          (e) => e.label == dominantFeeling,
          orElse: () => EmotionTag.neutral,
        ),
      );

      await _repository.insert(event, tags: [tag]);
      await loadEventsForDate(_selectedDate);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  /// Atualiza um evento
  Future<void> updateEvent(Event event, {List<Tag>? tags}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _repository.update(event, tags: tags);
      await loadEventsForDate(_selectedDate);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  /// Remove um evento
  Future<void> deleteEvent(String id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _repository.delete(id);
      await loadEventsForDate(_selectedDate);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  /// Busca tags de um evento
  Future<List<Tag>> getTagsForEvent(String eventId) async {
    return await _repository.getTagsForEvent(eventId);
  }

  /// Navega para o dia anterior
  void previousDay() {
    loadEventsForDate(_selectedDate.subtract(const Duration(days: 1)));
  }

  /// Navega para o próximo dia
  void nextDay() {
    final tomorrow = _selectedDate.add(const Duration(days: 1));
    if (tomorrow.isBefore(DateTime.now().add(const Duration(days: 1)))) {
      loadEventsForDate(tomorrow);
    }
  }

  /// Vai para hoje
  void goToToday() {
    loadEventsForDate(DateTime.now());
  }
}
