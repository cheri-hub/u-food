// lib/ui/widgets/hunger_type_selector.dart
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../data/models/event.dart';

/// Seletor de tipo de fome (Triagem da Fome)
class HungerTypeSelector extends StatelessWidget {
  final EmotionCategory? selected;
  final ValueChanged<EmotionCategory> onSelected;

  const HungerTypeSelector({
    super.key,
    this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Triagem da Fome', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        Text(
          'De onde vem essa fome?',
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
        ),
        const SizedBox(height: 16),
        ...EmotionCategory.values.map((category) {
          return _buildOption(context, category);
        }),
      ],
    );
  }

  Widget _buildOption(BuildContext context, EmotionCategory category) {
    final isSelected = selected == category;
    final color = _getCategoryColor(category);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: () => onSelected(category),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isSelected
                ? color.withValues(alpha: 0.2)
                : AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? color : Colors.transparent,
              width: 2,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(_getCategoryIcon(category), color: color, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.label,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: isSelected ? color : AppColors.textPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _getCategoryDescription(category),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (isSelected) Icon(Icons.check_circle, color: color),
            ],
          ),
        ),
      ),
    );
  }

  Color _getCategoryColor(EmotionCategory category) {
    switch (category) {
      case EmotionCategory.necessity:
        return AppColors.hungerBody;
      case EmotionCategory.demand:
        return AppColors.hungerHeart;
      case EmotionCategory.compulsion:
        return AppColors.hungerCompulsion;
    }
  }

  IconData _getCategoryIcon(EmotionCategory category) {
    switch (category) {
      case EmotionCategory.necessity:
        return Icons.restaurant;
      case EmotionCategory.demand:
        return Icons.favorite;
      case EmotionCategory.compulsion:
        return Icons.flash_on;
    }
  }

  String _getCategoryDescription(EmotionCategory category) {
    switch (category) {
      case EmotionCategory.necessity:
        return 'Necessidade biológica - estômago ronca, fraqueza';
      case EmotionCategory.demand:
        return 'Demanda de afeto/conforto - busca emocional';
      case EmotionCategory.compulsion:
        return 'Urgência do Id - impulso incontrolável';
    }
  }
}
