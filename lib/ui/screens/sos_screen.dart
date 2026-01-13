// lib/ui/screens/sos_screen.dart
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';

/// Tela SOS - Intervenção em crises de compulsão
class SosScreen extends StatefulWidget {
  const SosScreen({super.key});

  @override
  State<SosScreen> createState() => _SosScreenState();
}

class _SosScreenState extends State<SosScreen> with TickerProviderStateMixin {
  static const int _timerDuration = 180; // 3 minutos

  late Timer _timer;
  late AnimationController _breathController;
  late AnimationController _fadeController;

  int _secondsRemaining = _timerDuration;
  int _currentReflectionIndex = 0;
  bool _timerCompleted = false;

  @override
  void initState() {
    super.initState();

    // Seleciona uma frase aleatória inicial
    _currentReflectionIndex = Random().nextInt(
      AppStrings.sosReflections.length,
    );

    // Animação de respiração
    _breathController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    )..repeat(reverse: true);

    // Animação de fade para troca de frases
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    )..forward();

    // Timer
    _startTimer();

    // Vibração inicial
    HapticFeedback.heavyImpact();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_secondsRemaining > 0) {
          _secondsRemaining--;

          // Troca frase a cada 30 segundos
          if (_secondsRemaining % 30 == 0 && _secondsRemaining > 0) {
            _changeReflection();
            HapticFeedback.lightImpact();
          }
        } else {
          _timerCompleted = true;
          timer.cancel();
          HapticFeedback.mediumImpact();
        }
      });
    });
  }

  void _changeReflection() {
    _fadeController.reverse().then((_) {
      setState(() {
        _currentReflectionIndex =
            (_currentReflectionIndex + 1) % AppStrings.sosReflections.length;
      });
      _fadeController.forward();
    });
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _timer.cancel();
    _breathController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.sosBackground,
      body: SafeArea(
        child: Stack(
          children: [
            // Background breath animation
            _buildBreathBackground(),

            // Main content
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  // Close button
                  Align(
                    alignment: Alignment.topRight,
                    child: IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                      color: AppColors.textMuted,
                    ),
                  ),

                  const Spacer(),

                  // Timer
                  _buildTimer(),

                  const SizedBox(height: 48),

                  // Reflection text
                  _buildReflection(),

                  const Spacer(),

                  // Breathing guide
                  _buildBreathingGuide(),

                  const SizedBox(height: 24),

                  // Action buttons
                  if (_timerCompleted) _buildCompletedActions(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBreathBackground() {
    return AnimatedBuilder(
      animation: _breathController,
      builder: (context, child) {
        return Center(
          child: Container(
            width: 300 + (_breathController.value * 100),
            height: 300 + (_breathController.value * 100),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.primary.withValues(
                    alpha: 0.1 + (_breathController.value * 0.1),
                  ),
                  AppColors.sosBackground,
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTimer() {
    final progress = _secondsRemaining / _timerDuration;

    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 150,
              height: 150,
              child: CircularProgressIndicator(
                value: progress,
                strokeWidth: 8,
                backgroundColor: AppColors.surfaceVariant,
                valueColor: AlwaysStoppedAnimation<Color>(
                  _timerCompleted ? AppColors.success : AppColors.primary,
                ),
              ),
            ),
            Column(
              children: [
                Text(
                  _formatTime(_secondsRemaining),
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                    fontWeight: FontWeight.w300,
                    color: AppColors.sosText,
                  ),
                ),
                if (_timerCompleted)
                  const Icon(
                    Icons.check_circle,
                    color: AppColors.success,
                    size: 24,
                  ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          _timerCompleted
              ? 'Tempo de reflexão completo'
              : 'Momento de reflexão',
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
        ),
      ],
    );
  }

  Widget _buildReflection() {
    return FadeTransition(
      opacity: _fadeController,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        decoration: BoxDecoration(
          color: AppColors.surface.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            const Text('💭', style: TextStyle(fontSize: 36)),
            const SizedBox(height: 16),
            Text(
              AppStrings.sosReflections[_currentReflectionIndex],
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: AppColors.sosText,
                fontWeight: FontWeight.w400,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBreathingGuide() {
    return AnimatedBuilder(
      animation: _breathController,
      builder: (context, child) {
        final isInhaling = _breathController.status == AnimationStatus.forward;
        return Column(
          children: [
            Text(
              isInhaling ? 'Inspire...' : 'Expire...',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 8),
            Container(
              width: 60 + (_breathController.value * 20),
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(
                  alpha: 0.5 + (_breathController.value * 0.5),
                ),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildCompletedActions() {
    return Column(
      children: [
        Text(
          'Como você está agora?',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildActionButton(
              icon: Icons.check,
              label: 'Melhor',
              color: AppColors.success,
              onTap: () {
                HapticFeedback.lightImpact();
                Navigator.pop(context);
              },
            ),
            const SizedBox(width: 16),
            _buildActionButton(
              icon: Icons.refresh,
              label: 'Repetir',
              color: AppColors.primary,
              onTap: () {
                HapticFeedback.lightImpact();
                setState(() {
                  _secondsRemaining = _timerDuration;
                  _timerCompleted = false;
                  _changeReflection();
                });
                _startTimer();
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.5)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(color: color, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
