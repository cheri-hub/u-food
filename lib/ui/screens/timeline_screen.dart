// lib/ui/screens/timeline_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/app_colors.dart';
import '../../data/models/event.dart';
import '../../data/models/tag.dart';
import '../../providers/events_provider.dart';
import '../widgets/date_navigator.dart';
import '../widgets/event_card.dart';
import 'food_record_screen.dart';
import 'feeling_record_screen.dart';

/// Tela principal - Timeline do dia
class TimelineScreen extends StatefulWidget {
  const TimelineScreen({super.key});

  @override
  State<TimelineScreen> createState() => _TimelineScreenState();
}

class _TimelineScreenState extends State<TimelineScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<EventsProvider>().loadTodayEvents();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            const Divider(height: 1),
            Consumer<EventsProvider>(
              builder: (context, provider, _) {
                return DateNavigator(
                  selectedDate: provider.selectedDate,
                  onPrevious: provider.previousDay,
                  onNext: provider.nextDay,
                  onToday: provider.goToToday,
                );
              },
            ),
            const Divider(height: 1),
            Expanded(child: _buildEventsList()),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          const Text('🍽️', style: TextStyle(fontSize: 28)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'uFood',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Text(
                  'Alimente o sujeito',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textMuted,
                        fontStyle: FontStyle.italic,
                      ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: _showConceptsModal,
            icon: const Icon(Icons.info_outline),
            tooltip: 'Sobre os conceitos',
            color: AppColors.textMuted,
          ),
        ],
      ),
    );
  }

  void _showConceptsModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => const _ConceptsInfoSheet(),
    );
  }

  Widget _buildEventsList() {
    return Consumer<EventsProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }

        if (provider.error != null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 48,
                  color: AppColors.error,
                ),
                const SizedBox(height: 16),
                Text(provider.error!),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: provider.loadTodayEvents,
                  child: const Text('Tentar novamente'),
                ),
              ],
            ),
          );
        }

        if (provider.events.isEmpty) {
          return _buildEmptyState();
        }

        return RefreshIndicator(
          onRefresh: () => provider.loadEventsForDate(provider.selectedDate),
          color: AppColors.primary,
          child: ListView.builder(
            padding: const EdgeInsets.only(top: 8, bottom: 100),
            itemCount: provider.events.length,
            itemBuilder: (context, index) {
              final event = provider.events[index];
              return FutureBuilder<List<Tag>>(
                future: provider.getTagsForEvent(event.id),
                builder: (context, snapshot) {
                  return EventCard(
                    event: event,
                    tags: snapshot.data ?? [],
                    onTap: () => _showEventDetails(event),
                    onLongPress: () {
                      HapticFeedback.mediumImpact();
                      _showEventOptions(event);
                    },
                  );
                },
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('📝', style: TextStyle(fontSize: 64)),
            const SizedBox(height: 24),
            Text(
              'Nenhum registro hoje',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Toque no botão + para começar a registrar sua jornada alimentar e emocional.',
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }

  void _showEventDetails(event) {
    // TODO: Implementar tela de detalhes
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Detalhes: ${event.contentText ?? "Sem descrição"}'),
        backgroundColor: AppColors.surface,
      ),
    );
  }

  void _showEventOptions(event) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.textMuted,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 24),
                ListTile(
                  leading: const Icon(Icons.edit, color: AppColors.primary),
                  title: const Text('Editar'),
                  onTap: () {
                    Navigator.pop(context);
                    _editEvent(event);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.delete, color: AppColors.error),
                  title: const Text('Excluir'),
                  onTap: () {
                    Navigator.pop(context);
                    _confirmDelete(event);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _confirmDelete(event) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text('Excluir registro?'),
          content: const Text('Esta ação não pode ser desfeita.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                context.read<EventsProvider>().deleteEvent(event.id);
                HapticFeedback.lightImpact();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Registro excluído'),
                    backgroundColor: AppColors.surface,
                  ),
                );
              },
              child: const Text(
                'Excluir',
                style: TextStyle(color: AppColors.error),
              ),
            ),
          ],
        );
      },
    );
  }

  void _editEvent(Event event) {
    if (event.isFood) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => FoodRecordScreen(eventToEdit: event),
        ),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => FeelingRecordScreen(eventToEdit: event),
        ),
      );
    }
  }
}

/// Modal com explicação dos conceitos do app
class _ConceptsInfoSheet extends StatelessWidget {
  const _ConceptsInfoSheet();

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.5,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, scrollController) {
        return Column(
          children: [
            // Handle para arrastar
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.textMuted.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.psychology, color: AppColors.primary),
                  const SizedBox(width: 12),
                  Text(
                    'Conceitos do uFood',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.all(16),
                children: const [
                  _ConceptCard(
                    emoji: '🍽️',
                    title: 'Alimente o sujeito',
                    description:
                        'Baseado na psicanálise, este app propõe alimentar quem você é '
                        'de verdade — o sujeito — e não o sintoma. A comida muitas vezes '
                        'serve para tamponar angústias ou preencher vazios. Aqui, '
                        'buscamos separar a fome física das fomes emocionais.',
                  ),
                  SizedBox(height: 16),
                  _ConceptCard(
                    emoji: '☁️',
                    title: 'Nuvem de Significantes',
                    description:
                        'Em psicanálise, significantes são as palavras e imagens que '
                        'carregam sentido para cada pessoa. A nuvem mostra os termos '
                        'mais usados nos seus registros, revelando padrões e temas '
                        'recorrentes na sua relação com a comida.',
                  ),
                  SizedBox(height: 16),
                  _ConceptCard(
                    emoji: '📅',
                    title: 'Calendário de Humor',
                    description:
                        'Uma visão mensal das suas emoções predominantes, '
                        'permitindo identificar ciclos e padrões ao longo do tempo. '
                        'Ajuda a perceber como seu estado emocional se relaciona '
                        'com seus hábitos alimentares.',
                  ),
                  SizedBox(height: 16),
                  _ConceptCard(
                    emoji: '🔥',
                    title: 'Fome do Corpo, Coração e Id',
                    description: 'Três tipos de fome baseados em Freud:\n\n'
                        '• Fome do Corpo: fome fisiológica real, quando o corpo precisa de nutrientes.\n\n'
                        '• Fome do Coração: fome emocional, ligada a afetos, memórias e conforto.\n\n'
                        '• Urgência do Id: impulso primitivo e urgente, o desejo cru que quer satisfação imediata.',
                  ),
                  SizedBox(height: 16),
                  _ConceptCard(
                    emoji: '🗣️',
                    title: 'A Cura pela Fala',
                    description:
                        'Conceito central da psicanálise: colocar em palavras aquilo '
                        'que sentimos tem efeito terapêutico. Por isso o app enfatiza '
                        'a escrita e a gravação de voz — falar sobre o que você sente '
                        'ajuda a elaborar e transformar sua relação com a comida.',
                  ),
                  SizedBox(height: 16),
                  _AboutCard(),
                  SizedBox(height: 32),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Card para exibir um conceito
class _ConceptCard extends StatelessWidget {
  final String emoji;
  final String title;
  final String description;

  const _ConceptCard({
    required this.emoji,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 24)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            description,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
          ),
        ],
      ),
    );
  }
}

/// Card especial com informações do projeto e botão para o repositório
class _AboutCard extends StatelessWidget {
  const _AboutCard();

  static const _repoUrl = 'https://github.com/cheri-hub/u-food';

  Future<void> _openRepo(BuildContext context) async {
    final uri = Uri.parse(_repoUrl);
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Não foi possível abrir o link')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('💜', style: TextStyle(fontSize: 24)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Sobre o uFood',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Desenvolvido por cheri-hub\n\n'
            'Projeto open source — contribuições são bem-vindas!',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _openRepo(context),
              icon: const Icon(Icons.open_in_new, size: 18),
              label: const Text('Abrir repositório no GitHub'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
