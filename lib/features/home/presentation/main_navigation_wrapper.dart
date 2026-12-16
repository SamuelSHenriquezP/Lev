import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lev/core/storage/local_storage_service.dart';
import 'package:lev/core/theme/lev_theme.dart';
import 'package:lev/core/utils/haptics_helper.dart';
import 'package:lev/core/widgets/lev_motion.dart';
import 'package:lev/features/companion/presentation/lev_chat_bubble.dart';
import 'package:lev/features/habits/presentation/habits_catalog_screen.dart';
import 'package:lev/features/journal/presentation/journal_screen.dart';
import 'package:lev/features/onboarding/presentation/onboarding_screen.dart';
import 'package:lev/features/sanctuary/presentation/sanctuary_shop_screen.dart';
import 'home_screen.dart';

/// Navegación principal de Lev.
/// 4 tabs equilibradas: Santuario, Hábitos, Tienda, Progreso + FAB de Lev como chat flotante.
class MainNavigationWrapper extends StatefulWidget {
  final bool? showOnboarding;

  const MainNavigationWrapper({super.key, this.showOnboarding});

  @override
  State<MainNavigationWrapper> createState() => _MainNavigationWrapperState();
}

class _MainNavigationWrapperState extends State<MainNavigationWrapper>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  int _previousIndex = 0;
  late final AnimationController _tabTransitionController;
  late bool _showingOnboarding;

  @override
  void initState() {
    super.initState();
    _showingOnboarding = widget.showOnboarding ?? (!LocalStorageService.hasSeenOnboarding());
    _tabTransitionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    )..value = 1.0;
  }

  @override
  void dispose() {
    _tabTransitionController.dispose();
    super.dispose();
  }

  void _onTabSelected(int index) {
    if (_currentIndex == index) return;
    HapticsHelper.selection();
    setState(() {
      _previousIndex = _currentIndex;
      _currentIndex = index;
    });
    _tabTransitionController.forward(from: 0.0);
  }

  static const _tabs = [
    _TabDef(icon: Icons.spa_outlined, activeIcon: Icons.spa_rounded, label: 'Santuario'),
    _TabDef(icon: Icons.auto_awesome_outlined, activeIcon: Icons.auto_awesome_rounded, label: 'Hábitos'),
    _TabDef(icon: Icons.storefront_outlined, activeIcon: Icons.storefront_rounded, label: 'Tienda'),
    _TabDef(icon: Icons.bar_chart_outlined, activeIcon: Icons.bar_chart_rounded, label: 'Progreso'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screens = [
      HomeScreen(onNavigateToTab: _onTabSelected),
      const HabitsCatalogScreen(),
      const SanctuaryShopScreen(),
      const JournalScreen(),
    ];

    final mainContent = Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Stack(
        children: [
          // Pantallas principales preservando estado con transición orgánica suave
          AnimatedBuilder(
            animation: _tabTransitionController,
            builder: (context, child) {
              final curved = Curves.easeOutCubic.transform(_tabTransitionController.value);
              final direction = _currentIndex >= _previousIndex ? 1.0 : -1.0;
              final slideX = (1.0 - curved) * 14.0 * direction;
              final opacity = 0.72 + (0.28 * curved);
              return Opacity(
                opacity: opacity.clamp(0.0, 1.0),
                child: Transform.translate(
                  offset: Offset(slideX, 0),
                  child: child,
                ),
              );
            },
            child: IndexedStack(
              index: _currentIndex,
              children: screens,
            ),
          ),

          // FAB de Lev (chat flotante) sobre todo
          const Positioned.fill(
            child: LevChatBubble(),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(theme),
    );

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 500),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.98, end: 1.0).animate(animation),
            child: child,
          ),
        );
      },
      child: _showingOnboarding
          ? OnboardingScreen(
              key: const ValueKey('onboarding'),
              onFinish: () {
                setState(() => _showingOnboarding = false);
              },
            )
          : KeyedSubtree(
              key: const ValueKey('main_shell'),
              child: mainContent,
            ),
    );
  }

  Widget _buildBottomNav(ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          decoration: BoxDecoration(
            color: isDark
                ? LevTheme.levDarkSurface.withValues(alpha: 0.88)
                : Colors.white.withValues(alpha: 0.90),
            border: Border(
              top: BorderSide(
                color: isDark
                    ? LevTheme.levDarkBorder.withValues(alpha: 0.9)
                    : LevTheme.levBorder,
                width: 1.0,
              ),
            ),
            boxShadow: isDark
                ? const [
                    BoxShadow(
                      color: Color(0x3D000000),
                      blurRadius: 20,
                      offset: Offset(0, -6),
                    ),
                  ]
                : const [
                    BoxShadow(
                      color: Color(0x0D2D3748),
                      blurRadius: 18,
                      offset: Offset(0, -5),
                    ),
                  ],
          ),
          child: SafeArea(
            child: SizedBox(
              height: 64,
              child: Row(
                children: List.generate(_tabs.length, (i) => _buildNavItem(i, theme)),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;
    final isSelected = _currentIndex == index;
    final tab = _tabs[index];
    final activeAccent = isDark ? LevTheme.levMatchaNight : LevTheme.levMatchaDark;
    final mutedColor = isDark ? LevTheme.levDarkTextMuted : LevTheme.levTextMuted;

    return Expanded(
      child: LevBounceTap(
        onTap: () => _onTabSelected(index),
        enableHaptics: false, // _onTabSelected ya dispara HapticsHelper.selection()
        pressedScale: 0.92,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              padding: EdgeInsets.symmetric(
                horizontal: isSelected ? 18 : 12,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: isSelected
                    ? (isDark
                        ? LevTheme.levMatchaNight.withValues(alpha: 0.18)
                        : LevTheme.levMatchaLight)
                    : Colors.transparent,
                borderRadius: LevTheme.pillRadius,
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: (isDark ? LevTheme.levMatchaNight : LevTheme.levMatcha)
                              .withValues(alpha: isDark ? 0.16 : 0.18),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: AnimatedScale(
                scale: isSelected ? 1.08 : 1.0,
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOutBack,
                child: Icon(
                  isSelected ? tab.activeIcon : tab.icon,
                  size: 21,
                  color: isSelected ? activeAccent : mutedColor,
                ),
              ),
            ),
            const SizedBox(height: 3),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 220),
              style: GoogleFonts.plusJakartaSans(
                fontSize: 10.5,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? activeAccent : mutedColor,
              ),
              child: Text(tab.label),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabDef {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  const _TabDef({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}
