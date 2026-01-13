// lib/ui/screens/feeling_record_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../data/models/event.dart';
import '../../data/models/tag.dart';
import '../../providers/events_provider.dart';
import '../widgets/context_tag_selector.dart';
import '../widgets/hunger_type_selector.dart';

/// Tela de registro emocional ("O Sujeito")
class FeelingRecordScreen extends StatefulWidget {
  final Event? eventToEdit;

  const FeelingRecordScreen({super.key, this.eventToEdit});

  @override
  State<FeelingRecordScreen> createState() => _FeelingRecordScreenState();
}

class _FeelingRecordScreenState extends State<FeelingRecordScreen> {
  final _textController = TextEditingController();
  final stt.SpeechToText _speech = stt.SpeechToText();

  bool _isListening = false;
  bool _speechAvailable = false;
  EmotionCategory? _selectedHungerType;
  EmotionTag? _selectedEmotion;
  bool _isSaving = false;

  bool get _isEditing => widget.eventToEdit != null;

  @override
  void initState() {
    super.initState();
    _initSpeech();
    if (_isEditing) {
      _loadEventData();
    }
  }

  void _loadEventData() {
    final event = widget.eventToEdit!;
    _textController.text = event.contentText ?? '';
    _selectedHungerType = event.emotion;
    // Encontrar a emoção correspondente
    if (event.dominantFeeling != null) {
      _selectedEmotion = EmotionTag.values.firstWhere(
        (e) => e.label == event.dominantFeeling,
        orElse: () => EmotionTag.neutral,
      );
    }
  }

  Future<void> _initSpeech() async {
    _speechAvailable = await _speech.initialize(
      onStatus: (status) {
        if (status == 'done' || status == 'notListening') {
          setState(() => _isListening = false);
        }
      },
      onError: (error) {
        setState(() => _isListening = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro no reconhecimento de voz: ${error.errorMsg}'),
            backgroundColor: AppColors.error,
          ),
        );
      },
    );
    setState(() {});
  }

  Future<void> _toggleListening() async {
    if (!_speechAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Reconhecimento de voz não disponível'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    if (_isListening) {
      await _speech.stop();
      setState(() => _isListening = false);
    } else {
      HapticFeedback.mediumImpact();
      setState(() => _isListening = true);

      await _speech.listen(
        onResult: (result) {
          setState(() {
            _textController.text = result.recognizedWords;
          });
        },
        localeId: 'pt_BR',
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 3),
      );
    }
  }

  Future<void> _save() async {
    if (_selectedHungerType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor, selecione o tipo de fome'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    if (_selectedEmotion == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor, selecione como você está se sentindo'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      if (_isEditing) {
        // Atualizar evento existente
        final updatedEvent = widget.eventToEdit!.copyWith(
          contentText: _textController.text.trim().isNotEmpty
              ? _textController.text.trim()
              : null,
          emotionCategory: _selectedHungerType!.value,
          dominantFeeling: _selectedEmotion!.label,
        );

        final tag = Tag.emotion(
          eventId: updatedEvent.id,
          emotion: _selectedEmotion!,
        );

        await context
            .read<EventsProvider>()
            .updateEvent(updatedEvent, tags: [tag]);
      } else {
        // Criar novo evento
        await context.read<EventsProvider>().addFeelingEvent(
              text: _textController.text.trim().isNotEmpty
                  ? _textController.text.trim()
                  : null,
              emotionCategory: _selectedHungerType!.value,
              dominantFeeling: _selectedEmotion!.label,
            );
      }

      HapticFeedback.mediumImpact();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isEditing
                ? 'Registro atualizado!'
                : AppStrings.savedSuccessfully),
            backgroundColor: AppColors.success,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao salvar: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    _speech.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar Registro' : AppStrings.feelingRecord),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          TextButton(
            onPressed: _isSaving ? null : _save,
            child: _isSaving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primary,
                    ),
                  )
                : const Text(AppStrings.save),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Emoji header
            const Center(child: Text('💭', style: TextStyle(fontSize: 48))),
            const SizedBox(height: 8),
            Center(
              child: Text(
                'Talking Cure',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            Center(
              child: Text(
                'A cura pela fala',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontStyle: FontStyle.italic,
                      color: AppColors.textMuted,
                    ),
              ),
            ),
            const SizedBox(height: 32),

            // Voice recording section
            _buildVoiceSection(),
            const SizedBox(height: 24),

            // Text input
            TextFormField(
              controller: _textController,
              decoration: const InputDecoration(
                hintText: 'Ou escreva como você está se sentindo...',
                prefixIcon: Icon(Icons.edit_note),
              ),
              maxLines: 4,
            ),
            const SizedBox(height: 32),

            // Divider
            const Divider(),
            const SizedBox(height: 16),

            // Seletor de emoção
            EmotionTagSelector(
              selected: _selectedEmotion,
              onSelected: (emotion) {
                setState(() => _selectedEmotion = emotion);
                HapticFeedback.selectionClick();
              },
            ),
            const SizedBox(height: 32),

            // Divider
            const Divider(),
            const SizedBox(height: 16),

            // Triagem da fome
            HungerTypeSelector(
              selected: _selectedHungerType,
              onSelected: (category) {
                setState(() => _selectedHungerType = category);
                HapticFeedback.selectionClick();
              },
            ),
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }

  Widget _buildVoiceSection() {
    return Center(
      child: Column(
        children: [
          GestureDetector(
            onTap: _toggleListening,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: _isListening ? 100 : 80,
              height: _isListening ? 100 : 80,
              decoration: BoxDecoration(
                color: _isListening ? AppColors.error : AppColors.primary,
                shape: BoxShape.circle,
                boxShadow: _isListening
                    ? [
                        BoxShadow(
                          color: AppColors.error.withValues(alpha: 0.5),
                          blurRadius: 20,
                          spreadRadius: 5,
                        ),
                      ]
                    : null,
              ),
              child: Icon(
                _isListening ? Icons.stop : Icons.mic,
                color: Colors.white,
                size: 36,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            _isListening
                ? AppStrings.stopRecording
                : (_speechAvailable
                    ? AppStrings.recordVoice
                    : 'Voz indisponível'),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color:
                      _isListening ? AppColors.error : AppColors.textSecondary,
                ),
          ),
          if (_isListening)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildPulsingDot(),
                  const SizedBox(width: 4),
                  _buildPulsingDot(delay: 100),
                  const SizedBox(width: 4),
                  _buildPulsingDot(delay: 200),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPulsingDot({int delay = 0}) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.5, end: 1.0),
      duration: Duration(milliseconds: 600 + delay),
      builder: (context, value, child) {
        return Container(
          width: 8 * value,
          height: 8 * value,
          decoration: BoxDecoration(
            color: AppColors.error.withValues(alpha: value),
            shape: BoxShape.circle,
          ),
        );
      },
    );
  }
}
