// lib/ui/widgets/context_tag_selector.dart
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../data/models/tag.dart';

/// Seletor de tags de contexto (Onde e Com quem)
class ContextTagSelector extends StatelessWidget {
  final String title;
  final List<({String label, String emoji})> options;
  final String? selectedValue;
  final ValueChanged<String> onSelected;

  const ContextTagSelector({
    super.key,
    required this.title,
    required this.options,
    this.selectedValue,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: options.map((option) {
            final isSelected = selectedValue == option.label;
            return ChoiceChip(
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(option.emoji),
                  const SizedBox(width: 6),
                  Text(option.label),
                ],
              ),
              selected: isSelected,
              onSelected: (_) => onSelected(option.label),
              selectedColor: AppColors.primary,
              backgroundColor: AppColors.surfaceVariant,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : AppColors.textPrimary,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

/// Seletor de localização
class LocationTagSelector extends StatelessWidget {
  final LocationTag? selected;
  final ValueChanged<LocationTag> onSelected;

  const LocationTagSelector({
    super.key,
    this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return ContextTagSelector(
      title: 'Onde?',
      options: LocationTag.values
          .map((e) => (label: e.label, emoji: e.emoji))
          .toList(),
      selectedValue: selected?.label,
      onSelected: (value) {
        final tag = LocationTag.values.firstWhere((e) => e.label == value);
        onSelected(tag);
      },
    );
  }
}

/// Seletor de companhia
class CompanyTagSelector extends StatelessWidget {
  final CompanyTag? selected;
  final ValueChanged<CompanyTag> onSelected;

  const CompanyTagSelector({
    super.key,
    this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return ContextTagSelector(
      title: 'Com quem?',
      options: CompanyTag.values
          .map((e) => (label: e.label, emoji: e.emoji))
          .toList(),
      selectedValue: selected?.label,
      onSelected: (value) {
        final tag = CompanyTag.values.firstWhere((e) => e.label == value);
        onSelected(tag);
      },
    );
  }
}

/// Seletor de emoção
class EmotionTagSelector extends StatelessWidget {
  final EmotionTag? selected;
  final ValueChanged<EmotionTag> onSelected;

  const EmotionTagSelector({
    super.key,
    this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Como você está se sentindo?',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: EmotionTag.values.map((emotion) {
            final isSelected = selected == emotion;
            return ChoiceChip(
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(emotion.emoji),
                  const SizedBox(width: 6),
                  Text(emotion.label),
                ],
              ),
              selected: isSelected,
              onSelected: (_) => onSelected(emotion),
              selectedColor: _getEmotionColor(emotion),
              backgroundColor: AppColors.surfaceVariant,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : AppColors.textPrimary,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Color _getEmotionColor(EmotionTag emotion) {
    switch (emotion) {
      case EmotionTag.anxiety:
        return AppColors.emotionAnxiety;
      case EmotionTag.sadness:
        return AppColors.emotionSadness;
      case EmotionTag.anger:
        return AppColors.emotionAnger;
      case EmotionTag.joy:
        return AppColors.emotionJoy;
      case EmotionTag.boredom:
        return AppColors.emotionBoredom;
      case EmotionTag.guilt:
        return AppColors.emotionAnxiety;
      case EmotionTag.stress:
        return AppColors.emotionAnger;
      case EmotionTag.neutral:
        return AppColors.emotionNeutral;
    }
  }
}
