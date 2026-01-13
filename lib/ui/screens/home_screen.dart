// lib/ui/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/app_colors.dart';
import 'timeline_screen.dart';
import 'analytics_screen.dart';
import 'food_record_screen.dart';
import 'feeling_record_screen.dart';
import 'sos_screen.dart';

/// Tela principal com navegação
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  int _currentIndex = 0;
  bool _isFabExpanded = false;
  late AnimationController _fabAnimationController;

  final List<Widget> _screens = [
    const TimelineScreen(),
    const AnalyticsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _fabAnimationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _fabAnimationController.dispose();
    super.dispose();
  }

  void _toggleFab() {
    setState(() {
      _isFabExpanded = !_isFabExpanded;
      if (_isFabExpanded) {
        _fabAnimationController.forward();
      } else {
        _fabAnimationController.reverse();
      }
    });
    HapticFeedback.lightImpact();
  }

  void _closeFab() {
    if (_isFabExpanded) {
      setState(() => _isFabExpanded = false);
      _fabAnimationController.reverse();
    }
  }

  void _navigateToFoodRecord() {
    _closeFab();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const FoodRecordScreen()),
    );
  }

  void _navigateToFeelingRecord() {
    _closeFab();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const FeelingRecordScreen()),
    );
  }

  void _navigateToSos() {
    _closeFab();
    HapticFeedback.heavyImpact();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const SosScreen(),
        fullscreenDialog: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _closeFab,
      child: Scaffold(
        body: IndexedStack(
          index: _currentIndex,
          children: _screens,
        ),
        bottomNavigationBar: _buildBottomNav(),
        floatingActionButton: _buildFab(),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      ),
    );
  }

  Widget _buildBottomNav() {
    return BottomAppBar(
      color: AppColors.surface,
      shape: const CircularNotchedRectangle(),
      notchMargin: 8,
      height: 60,
      padding: EdgeInsets.zero,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(
            icon: Icons.timeline,
            label: 'Timeline',
            index: 0,
          ),
          const SizedBox(width: 56), // Espaço para o FAB
          _buildNavItem(
            icon: Icons.insights,
            label: 'Espelho',
            index: 1,
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required int index,
  }) {
    final isSelected = _currentIndex == index;
    return InkWell(
      onTap: () {
        setState(() => _currentIndex = index);
        _closeFab();
        HapticFeedback.selectionClick();
      },
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? AppColors.primary : AppColors.textMuted,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: isSelected ? AppColors.primary : AppColors.textMuted,
                fontWeight: isSelected ? FontWeight.w600 : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFab() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Menu expandido
        AnimatedOpacity(
          opacity: _isFabExpanded ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 200),
          child: IgnorePointer(
            ignoring: !_isFabExpanded,
            child: Column(
              children: [
                _buildFabMenuItem(
                  icon: Icons.warning_rounded,
                  label: 'SOS',
                  color: AppColors.error,
                  onTap: _navigateToSos,
                ),
                const SizedBox(height: 12),
                _buildFabMenuItem(
                  icon: Icons.mood,
                  label: 'Sentimento',
                  color: AppColors.primary,
                  onTap: _navigateToFeelingRecord,
                ),
                const SizedBox(height: 12),
                _buildFabMenuItem(
                  icon: Icons.restaurant,
                  label: 'Alimento',
                  color: AppColors.secondary,
                  onTap: _navigateToFoodRecord,
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
        // FAB principal
        FloatingActionButton(
          onPressed: _toggleFab,
          backgroundColor:
              _isFabExpanded ? AppColors.textMuted : AppColors.primary,
          child: AnimatedRotation(
            duration: const Duration(milliseconds: 200),
            turns: _isFabExpanded ? 0.125 : 0,
            child: const Icon(Icons.add, size: 28),
          ),
        ),
      ],
    );
  }

  Widget _buildFabMenuItem({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(icon, color: Colors.white),
          ),
        ],
      ),
    );
  }
}
