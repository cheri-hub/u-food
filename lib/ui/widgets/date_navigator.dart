// lib/ui/widgets/date_navigator.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';

/// Widget para navegação entre datas
class DateNavigator extends StatelessWidget {
  final DateTime selectedDate;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onToday;

  const DateNavigator({
    super.key,
    required this.selectedDate,
    required this.onPrevious,
    required this.onNext,
    required this.onToday,
  });

  bool get _isToday {
    final now = DateTime.now();
    return selectedDate.year == now.year &&
        selectedDate.month == now.month &&
        selectedDate.day == now.day;
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('EEEE, d MMMM', 'pt_BR');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        children: [
          IconButton(
            onPressed: onPrevious,
            icon: const Icon(Icons.chevron_left),
            color: AppColors.textSecondary,
          ),
          Expanded(
            child: GestureDetector(
              onTap: onToday,
              child: Column(
                children: [
                  Text(
                    _isToday ? 'Hoje' : dateFormat.format(selectedDate),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (!_isToday)
                    Text(
                      'Toque para ir a hoje',
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: AppColors.primary),
                    ),
                ],
              ),
            ),
          ),
          IconButton(
            onPressed: _canGoNext ? onNext : null,
            icon: const Icon(Icons.chevron_right),
            color: _canGoNext ? AppColors.textSecondary : AppColors.textMuted,
          ),
        ],
      ),
    );
  }

  bool get _canGoNext {
    final tomorrow = selectedDate.add(const Duration(days: 1));
    final now = DateTime.now();
    return tomorrow.isBefore(now) ||
        (tomorrow.year == now.year &&
            tomorrow.month == now.month &&
            tomorrow.day == now.day);
  }
}
