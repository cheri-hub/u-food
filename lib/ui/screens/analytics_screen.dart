// lib/ui/screens/analytics_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../providers/analytics_provider.dart';

/// Tela de Analytics - O Espelho
class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AnalyticsProvider>()
        ..loadWordCloud()
        ..loadMoodCalendar();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.analytics),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primary,
          tabs: const [
            Tab(
              icon: Icon(Icons.cloud),
              text: 'Significantes',
            ),
            Tab(
              icon: Icon(Icons.calendar_month),
              text: 'Humor',
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _WordCloudTab(),
          _MoodCalendarTab(),
        ],
      ),
    );
  }
}

/// Aba de Nuvem de Palavras
class _WordCloudTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<AnalyticsProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }

        if (provider.wordFrequency.isEmpty) {
          return _buildEmptyState(context);
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              const SizedBox(height: 24),
              _buildWordCloud(context, provider),
              const SizedBox(height: 32),
              _buildTopWords(context, provider),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('☁️', style: TextStyle(fontSize: 64)),
            const SizedBox(height: 24),
            Text(
              'Nuvem vazia',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Continue registrando seus sentimentos para ver as palavras que mais aparecem.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textMuted,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text('☁️', style: TextStyle(fontSize: 32)),
            const SizedBox(width: 12),
            Text(
              AppStrings.wordCloud,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Visualize as palavras que mais aparecem nos seus registros.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textMuted,
              ),
        ),
      ],
    );
  }

  Widget _buildWordCloud(BuildContext context, AnalyticsProvider provider) {
    final words = provider.wordFrequency.entries.toList();
    final maxFreq = words.isNotEmpty ? words.first.value : 1;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.surfaceVariant),
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        alignment: WrapAlignment.center,
        children: words.take(30).map((entry) {
          final relativeSize = entry.value / maxFreq;
          final fontSize = 14 + (relativeSize * 24);
          final opacity = 0.5 + (relativeSize * 0.5);

          return Text(
            entry.key,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight:
                  relativeSize > 0.5 ? FontWeight.bold : FontWeight.normal,
              color: _getWordColor(relativeSize).withValues(alpha: opacity),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTopWords(BuildContext context, AnalyticsProvider provider) {
    final topWords = provider.getTopWords(10);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Top 10 Palavras',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 16),
        ...topWords.asMap().entries.map((entry) {
          final index = entry.key;
          final word = entry.value;
          final maxValue = topWords.first.value;
          final progress = word.value / maxValue;

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                SizedBox(
                  width: 24,
                  child: Text(
                    '${index + 1}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textMuted,
                        ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    word.key,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress,
                      backgroundColor: AppColors.surfaceVariant,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        _getWordColor(progress),
                      ),
                      minHeight: 8,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 32,
                  child: Text(
                    '${word.value}',
                    style: Theme.of(context).textTheme.bodySmall,
                    textAlign: TextAlign.right,
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Color _getWordColor(double intensity) {
    if (intensity > 0.7) return AppColors.primary;
    if (intensity > 0.4) return AppColors.secondary;
    return AppColors.textSecondary;
  }
}

/// Aba de Calendário de Humor
class _MoodCalendarTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<AnalyticsProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              const SizedBox(height: 24),
              _buildMonthNavigator(context, provider),
              const SizedBox(height: 16),
              _buildCalendar(context, provider),
              const SizedBox(height: 24),
              _buildLegend(context),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text('🪞', style: TextStyle(fontSize: 32)),
            const SizedBox(width: 12),
            Text(
              AppStrings.moodCalendar,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Visualize seus padrões emocionais ao longo do mês.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textMuted,
              ),
        ),
      ],
    );
  }

  Widget _buildMonthNavigator(
      BuildContext context, AnalyticsProvider provider) {
    final monthFormat = DateFormat('MMMM yyyy', 'pt_BR');
    final currentDate = DateTime(provider.selectedYear, provider.selectedMonth);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          onPressed: provider.previousMonth,
          icon: const Icon(Icons.chevron_left),
        ),
        Text(
          monthFormat.format(currentDate).toUpperCase(),
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        IconButton(
          onPressed: provider.nextMonth,
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }

  Widget _buildCalendar(BuildContext context, AnalyticsProvider provider) {
    final year = provider.selectedYear;
    final month = provider.selectedMonth;
    final firstDayOfMonth = DateTime(year, month, 1);
    final lastDayOfMonth = DateTime(year, month + 1, 0);
    final daysInMonth = lastDayOfMonth.day;
    final firstWeekday = firstDayOfMonth.weekday;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          // Dias da semana
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom']
                .map((day) => SizedBox(
                      width: 40,
                      child: Text(
                        day,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.textMuted,
                            ),
                      ),
                    ))
                .toList(),
          ),
          const SizedBox(height: 8),
          // Grid de dias
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: 1,
            ),
            itemCount: (firstWeekday - 1) + daysInMonth,
            itemBuilder: (context, index) {
              if (index < firstWeekday - 1) {
                return const SizedBox();
              }

              final day = index - (firstWeekday - 2);
              final date = DateTime(year, month, day);
              final feeling = provider.moodCalendar[date];

              return _buildDayCell(context, day, feeling);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDayCell(BuildContext context, int day, String? feeling) {
    final color = _getMoodColor(feeling);
    final isToday = _isToday(day);

    return Container(
      margin: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color:
            feeling != null ? color.withValues(alpha: 0.3) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        border: isToday ? Border.all(color: AppColors.primary, width: 2) : null,
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '$day',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: isToday ? FontWeight.bold : null,
                    color: feeling != null ? color : AppColors.textSecondary,
                  ),
            ),
            if (feeling != null)
              Text(
                _getMoodEmoji(feeling),
                style: const TextStyle(fontSize: 12),
              ),
          ],
        ),
      ),
    );
  }

  bool _isToday(int day) {
    final now = DateTime.now();
    return now.day == day;
  }

  Widget _buildLegend(BuildContext context) {
    final moods = [
      ('Ansiedade', '😰', AppColors.emotionAnxiety),
      ('Tristeza', '😢', AppColors.emotionSadness),
      ('Raiva', '😠', AppColors.emotionAnger),
      ('Alegria', '😊', AppColors.emotionJoy),
      ('Tédio', '😑', AppColors.emotionBoredom),
      ('Neutro', '😐', AppColors.emotionNeutral),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Legenda',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          children: moods.map((mood) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: mood.$3.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(mood.$2),
                  const SizedBox(width: 4),
                  Text(
                    mood.$1,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Color _getMoodColor(String? feeling) {
    switch (feeling?.toLowerCase()) {
      case 'ansiedade':
        return AppColors.emotionAnxiety;
      case 'tristeza':
        return AppColors.emotionSadness;
      case 'raiva':
        return AppColors.emotionAnger;
      case 'alegria':
        return AppColors.emotionJoy;
      case 'tédio':
        return AppColors.emotionBoredom;
      case 'culpa':
        return AppColors.emotionAnxiety;
      case 'estresse':
        return AppColors.emotionAnger;
      default:
        return AppColors.emotionNeutral;
    }
  }

  String _getMoodEmoji(String? feeling) {
    switch (feeling?.toLowerCase()) {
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
        return '😐';
    }
  }
}
