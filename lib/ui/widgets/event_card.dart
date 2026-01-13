// lib/ui/widgets/event_card.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../data/models/event.dart';
import '../../data/models/tag.dart';

/// Card para exibir um evento na timeline
class EventCard extends StatelessWidget {
  final Event event;
  final List<Tag> tags;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const EventCard({
    super.key,
    required this.event,
    this.tags = const [],
    this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              if (event.contentText != null && event.contentText!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    event.contentText!,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
              if (event.imagePath != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: GestureDetector(
                    onTap: () =>
                        _openFullScreenImage(context, event.imagePath!),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(
                        File(event.imagePath!),
                        height: 150,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          height: 150,
                          color: AppColors.surfaceVariant,
                          child: const Icon(Icons.image_not_supported),
                        ),
                      ),
                    ),
                  ),
                ),
              if (event.isFood) _buildFoodDetails(context),
              if (event.isFeeling) _buildFeelingDetails(context),
              if (tags.isNotEmpty) _buildTags(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final timeFormat = DateFormat('HH:mm');

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: event.isFood
                ? AppColors.secondary.withValues(alpha: 0.2)
                : AppColors.primary.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(event.emoji, style: const TextStyle(fontSize: 24)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                event.isFood ? 'Alimento' : 'Sentimento',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: event.isFood
                          ? AppColors.secondary
                          : AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              Text(
                timeFormat.format(event.datetime),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        const Icon(Icons.chevron_right, color: AppColors.textMuted),
      ],
    );
  }

  Widget _buildFoodDetails(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        children: [
          if (event.taste != null)
            _buildDetailChip(
              context,
              '${event.taste!.emoji} ${event.taste!.label}',
            ),
          const SizedBox(width: 8),
          if (event.satiety != null)
            _buildDetailChip(
              context,
              '${event.satiety!.emoji} ${event.satiety!.label}',
            ),
        ],
      ),
    );
  }

  Widget _buildFeelingDetails(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        children: [
          if (event.emotion != null)
            _buildDetailChip(
              context,
              event.emotion!.label,
              color: _getEmotionColor(event.emotionCategory),
            ),
          const SizedBox(width: 8),
          if (event.dominantFeeling != null)
            _buildDetailChip(
              context,
              event.dominantFeeling!,
              color: AppColors.primary,
            ),
        ],
      ),
    );
  }

  Widget _buildTags(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        children: tags.map((tag) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${tag.emoji} ${tag.tagName}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildDetailChip(BuildContext context, String text, {Color? color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: (color ?? AppColors.secondary).withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: color ?? AppColors.textSecondary,
            ),
      ),
    );
  }

  Color _getEmotionColor(String? category) {
    switch (category) {
      case 'Necessidade':
        return AppColors.hungerBody;
      case 'Demanda':
        return AppColors.hungerHeart;
      case 'Compulsão':
        return AppColors.hungerCompulsion;
      default:
        return AppColors.primary;
    }
  }

  void _openFullScreenImage(BuildContext context, String imagePath) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _FullScreenImageView(imagePath: imagePath),
      ),
    );
  }
}

/// Tela de visualização de imagem em tela cheia
class _FullScreenImageView extends StatelessWidget {
  final String imagePath;

  const _FullScreenImageView({required this.imagePath});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      extendBodyBehindAppBar: true,
      body: Center(
        child: InteractiveViewer(
          minScale: 0.5,
          maxScale: 4.0,
          child: Image.file(
            File(imagePath),
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Icon(
              Icons.image_not_supported,
              color: Colors.white,
              size: 64,
            ),
          ),
        ),
      ),
    );
  }
}
