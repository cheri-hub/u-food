// lib/providers/analytics_provider.dart
import 'package:flutter/foundation.dart';
import '../data/repositories/event_repository.dart';

/// Provider para análises e estatísticas
class AnalyticsProvider extends ChangeNotifier {
  final EventRepository _repository = EventRepository();

  Map<String, int> _wordFrequency = {};
  Map<DateTime, String?> _moodCalendar = {};
  bool _isLoading = false;
  String? _error;

  int _selectedYear = DateTime.now().year;
  int _selectedMonth = DateTime.now().month;

  // Getters
  Map<String, int> get wordFrequency => _wordFrequency;
  Map<DateTime, String?> get moodCalendar => _moodCalendar;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get selectedYear => _selectedYear;
  int get selectedMonth => _selectedMonth;

  /// Carrega nuvem de palavras
  Future<void> loadWordCloud() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final texts = await _repository.getAllTexts();
      _wordFrequency = _calculateWordFrequency(texts);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Carrega calendário de humor do mês
  Future<void> loadMoodCalendar({int? year, int? month}) async {
    _isLoading = true;
    _error = null;

    if (year != null) _selectedYear = year;
    if (month != null) _selectedMonth = month;

    notifyListeners();

    try {
      _moodCalendar = await _repository.getDominantFeelingsByMonth(
        _selectedYear,
        _selectedMonth,
      );
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Navega para o mês anterior
  void previousMonth() {
    if (_selectedMonth == 1) {
      _selectedMonth = 12;
      _selectedYear--;
    } else {
      _selectedMonth--;
    }
    loadMoodCalendar();
  }

  /// Navega para o próximo mês
  void nextMonth() {
    final now = DateTime.now();
    if (_selectedYear == now.year && _selectedMonth == now.month) {
      return; // Não permite ir além do mês atual
    }

    if (_selectedMonth == 12) {
      _selectedMonth = 1;
      _selectedYear++;
    } else {
      _selectedMonth++;
    }
    loadMoodCalendar();
  }

  /// Calcula frequência de palavras
  Map<String, int> _calculateWordFrequency(List<String> texts) {
    final Map<String, int> frequency = {};

    // Palavras a ignorar (stop words)
    final stopWords = {
      'a',
      'o',
      'e',
      'é',
      'de',
      'da',
      'do',
      'que',
      'em',
      'um',
      'uma',
      'para',
      'com',
      'não',
      'se',
      'na',
      'por',
      'mais',
      'as',
      'os',
      'como',
      'mas',
      'foi',
      'ao',
      'ele',
      'das',
      'tem',
      'seu',
      'sua',
      'ou',
      'ser',
      'quando',
      'muito',
      'há',
      'nos',
      'já',
      'está',
      'eu',
      'também',
      'só',
      'pelo',
      'pela',
      'até',
      'isso',
      'ela',
      'entre',
      'era',
      'depois',
      'sem',
      'mesmo',
      'aos',
      'ter',
      'seus',
      'quem',
      'nas',
      'me',
      'esse',
      'eles',
      'estão',
      'você',
      'tinha',
      'foram',
      'essa',
      'num',
      'nem',
      'suas',
      'meu',
      'minha',
      'têm',
      'numa',
      'pelos',
      'elas',
      'havia',
      'seja',
      'qual',
      'será',
      'nós',
      'tenho',
      'lhe',
      'deles',
      'essas',
      'esses',
      'pelas',
      'este',
      'fosse',
      'dele',
      'tu',
      'te',
      'vocês',
      'vos',
      'lhes',
      'meus',
      'minhas',
      'teu',
      'tua',
      'teus',
      'tuas',
      'nosso',
      'nossa',
      'nossos',
      'nossas',
      'dela',
      'delas',
      'esta',
      'estes',
      'estas',
      'aquele',
      'aquela',
      'aqueles',
      'aquelas',
      'isto',
      'aquilo',
      'estou',
      'estamos',
    };

    for (var text in texts) {
      // Limpa e divide o texto
      final words = text
          .toLowerCase()
          .replaceAll(RegExp(r'[^\w\sáàâãéèêíïóôõöúçñ]'), '')
          .split(RegExp(r'\s+'))
          .where((word) => word.length > 2 && !stopWords.contains(word));

      for (var word in words) {
        frequency[word] = (frequency[word] ?? 0) + 1;
      }
    }

    // Ordena por frequência e pega os top 50
    final sorted = frequency.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Map.fromEntries(sorted.take(50));
  }

  /// Palavras mais frequentes (top N)
  List<MapEntry<String, int>> getTopWords(int count) {
    final entries = _wordFrequency.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return entries.take(count).toList();
  }
}
