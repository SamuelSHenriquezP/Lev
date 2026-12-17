import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lev/core/theme/lev_theme.dart';
import 'package:lev/core/utils/haptics_helper.dart';
import 'package:lev/core/widgets/lev_motion.dart';
import 'package:lev/features/companion/presentation/companion_chat_screen.dart';
import 'package:lev/features/detox/presentation/phone_down_screen.dart';
import 'package:lev/features/habits/data/habits_database.dart';
import 'package:lev/features/habits/domain/micro_habit.dart';
import 'package:lev/features/habits/presentation/widgets/somatic_focus_minigames.dart';
import 'package:lev/features/sanctuary/domain/sanctuary_state.dart';
import 'package:lev/features/sanctuary/presentation/controllers/sanctuary_controller.dart';
import 'package:lev/features/sanctuary/presentation/widgets/living_seed_spirit_painter.dart';
import 'habit_timer_screen.dart';

/// Pantalla directa y cálida para cada emoción:
/// - Santuario con Lev (tocable) + intensidad + botón directo para empezar ya (60s).
/// - Un solo atajo interactivo opcional según la emoción.
/// - Resto de pausas de 60 segundos limpias y sin sobrecarga.
class EmotionDetailScreen extends ConsumerStatefulWidget {
  final String categoryName;
  final String emoji;

  const EmotionDetailScreen({
    super.key,
    required this.categoryName,
    required this.emoji,
  });

  @override
  ConsumerState<EmotionDetailScreen> createState() => _EmotionDetailScreenState();
}

class _EmotionDetailScreenState extends ConsumerState<EmotionDetailScreen>
    with TickerProviderStateMixin {
  late final AnimationController _animationController;
  late final AnimationController _entranceController;
  late final Animation<double> _entranceAnimation;

  /// 0 = Suave, 1 = Medio, 2 = Intenso
  int _intensityIndex = 1;
  bool _isLevTapped = false;
  bool _showAllHabits = false;

  static const _intensityLabels = ['Suave', 'Medio', 'Intenso'];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    )..repeat();

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _entranceAnimation = CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeOutCubic,
    );
    _entranceController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _entranceController.dispose();
    super.dispose();
  }

  LevEmotion _getEmotionForCategory(String category) {
    if (_isLevTapped) return LevEmotion.happy;
    if (category.contains('Oración') || category.contains('Fe') || category.contains('Bíblica')) {
      return LevEmotion.praying;
    }
    if (category.contains('Ansiedad')) return LevEmotion.breathing;
    if (category.contains('Tristeza')) return LevEmotion.sheltered;
    if (category.contains('Insomnio')) return LevEmotion.sleeping;
    if (category.contains('Bloqueo')) return LevEmotion.curious;
    if (category.contains('Culpa')) return LevEmotion.happy;
    if (category.contains('Frustración')) return LevEmotion.breathing;
    return LevEmotion.peaceful;
  }

  String _getDirectMessage(String category, int intensity) {
    if (_isLevTapped) {
      return 'Aquí estoy contigo. No tienes que cargarlo solo; respiremos un minuto.';
    }
    if (intensity == 2) {
      if (category.contains('Ansiedad')) {
        return 'No pienses ahora. Solo respira conmigo 60 segundos para bajar la ola.';
      }
      if (category.contains('Tristeza')) {
        return 'No tienes que ser fuerte hoy. Quédate un minuto conmigo en silencio.';
      }
      if (category.contains('Frustración')) {
        return 'Suelta la tensión física primero. Un minuto contigo basta para cambiar el aire.';
      }
      return 'Vamos despacio. Un solo minuto guiado ya cambia la dirección de este momento.';
    }

    if (category.contains('Oración') || category.contains('Fe') || category.contains('Bíblica')) {
      return 'Entrega tu carga un momento y descansa en la paz de Dios.';
    }
    if (category.contains('Doomscrolling')) {
      return 'No es tu culpa que la pantalla atrape. Recuperemos un minuto de vida real.';
    }
    if (category.contains('Ansiedad')) {
      return 'Tu cuerpo solo intenta protegerte. Aflojemos el pecho juntos ahora.';
    }
    if (category.contains('Tristeza')) {
      return 'Está bien bajar el ritmo hoy. Regálate una pausa suave sin exigirte nada.';
    }
    if (category.contains('Frustración')) {
      return 'La rabia es energía pidiendo espacio. Liberémosla juntos sin juzgarte.';
    }
    if (category.contains('Insomnio')) {
      return 'No tienes que resolver mañana esta noche. Suelta y descansa.';
    }
    if (category.contains('Culpa')) {
      return 'Ya hiciste lo que pudiste. Cambiemos la autocrítica por un poco de calma.';
    }
    if (category.contains('Bloqueo')) {
      return 'No mires toda la montaña: solo demos un pequeño paso de 60 segundos.';
    }
    return 'Sin prisa y a tu ritmo. Empecemos cuando quieras.';
  }

  _QuickAltAction _getAlternativeAction(String category) {
    if (category.contains('Oración') || category.contains('Fe') || category.contains('Bíblica')) {
      return _QuickAltAction(
        icon: Icons.lightbulb_rounded,
        title: 'Encender Vela de Fe',
        subtitle: 'Oración y promesas interactivas',
        onTap: (ctx) => SomaticMinigameModal.open(ctx, initialGameIndex: 7),
      );
    }
    if (category.contains('Doomscrolling') || category.contains('Insomnio')) {
      return _QuickAltAction(
        icon: Icons.bedtime_rounded,
        title: 'Soltar el Teléfono',
        subtitle: 'Desconexión real de 5 a 60 min',
        onTap: (ctx) => Navigator.of(ctx).push(
          LevPageRoute(builder: (_) => const PhoneDownScreen()),
        ),
      );
    }
    if (category.contains('Ansiedad')) {
      return _QuickAltAction(
        icon: Icons.auto_awesome_rounded,
        title: 'Foco de Luz (EMDR)',
        subtitle: 'Calma visual interactiva',
        onTap: (ctx) => SomaticMinigameModal.open(ctx, initialGameIndex: 2),
      );
    }
    if (category.contains('Frustración')) {
      return _QuickAltAction(
        icon: Icons.bubble_chart_rounded,
        title: 'Burbujas Pop',
        subtitle: 'Descarga táctil de tensión',
        onTap: (ctx) => SomaticMinigameModal.open(ctx, initialGameIndex: 0),
      );
    }
    if (category.contains('Tristeza') || category.contains('Culpa')) {
      return _QuickAltAction(
        icon: Icons.chat_bubble_outline_rounded,
        title: 'Desahógate con Lev',
        subtitle: 'Espacio privado sin juicios',
        onTap: (ctx) => Navigator.of(ctx).push(
          LevPageRoute(builder: (_) => const CompanionChatScreen()),
        ),
      );
    }
    return _QuickAltAction(
      icon: Icons.landscape_rounded,
      title: 'Arena Zen',
      subtitle: 'Grounding táctil para despejar',
      onTap: (ctx) => SomaticMinigameModal.open(ctx, initialGameIndex: 1),
    );
  }

  void _onTapLev() {
    HapticsHelper.light();
    setState(() => _isLevTapped = true);
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) setState(() => _isLevTapped = false);
    });
  }

  void _openHabit(MicroHabit habit) {
    HapticsHelper.light();
    Navigator.of(context).push(
      LevPageRoute(
        builder: (context) => HabitTimerScreen(habit: habit),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sanctuary = ref.watch(sanctuaryProvider);
    final habits = HabitsDatabase.getByCategory(widget.categoryName);
    final featuredIndex = (_intensityIndex == 2 && habits.length > 1) ? 1 : 0;
    final featuredHabit = habits.isNotEmpty ? habits[featuredIndex] : null;
    final otherHabits = habits.where((h) => h.id != featuredHabit?.id).toList();
    final visibleOtherHabits = _showAllHabits ? otherHabits : otherHabits.take(3).toList();

    final emotion = _getEmotionForCategory(widget.categoryName);
    final altAction = _getAlternativeAction(widget.categoryName);

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bgColor = isDark
        ? LevTheme.levDarkSurface
        : LevTheme.getEmotionBgColor(widget.categoryName);
    final rawAccent = LevTheme.getEmotionAccentColor(widget.categoryName);
    final accentColor = isDark ? Color.lerp(rawAccent, Colors.white, 0.42)! : rawAccent;
    // Acción principal siempre anclada en la paleta oficial de Lev (Matcha o Peach cálido)
    final isWarmEmotion = widget.categoryName.contains('Tristeza') ||
        widget.categoryName.contains('Culpa');
    final primaryActionColor = isDark
        ? (isWarmEmotion ? LevTheme.levPeachNight : LevTheme.levMatchaNight)
        : (isWarmEmotion ? LevTheme.levPeach : LevTheme.levMatcha);
    final primaryOnAction = isDark ? LevTheme.levDarkBg : Colors.white;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Container(
        decoration: BoxDecoration(gradient: LevTheme.storybookBackdrop(isDark)),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                child: Row(
                  children: [
                    LevBounceTap(
                      useSelectionHaptic: true,
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: LevTheme.storybookPill(isDark, radius: 13),
                        child: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 18,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        widget.categoryName.split('/').first.trim(),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Quicksand',
                          fontSize: 19.5,
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(width: 42),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(18, 6, 18, 36),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // --- 1. TARJETA DIRECTA DE CONEXIÓN + ACCIÓN INMEDIATA ---
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: isDark
                                ? [LevTheme.levDarkSurface, LevTheme.levDarkSurfaceVariant]
                                : [bgColor, LevTheme.levPaper],
                          ),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isDark ? LevTheme.levDarkBorder : LevTheme.levPaperBorder,
                            width: 1.8,
                          ),
                          boxShadow: isDark ? LevTheme.darkTactileShadow : LevTheme.tactileShadow,
                        ),
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: LevGlassSurface(
                        borderRadius: LevTheme.pillRadius,
                        blurSigma: 8,
                        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.spa_rounded, size: 13, color: accentColor),
                            const SizedBox(width: 5),
                            Text(
                              'Lev está contigo',
                              style: TextStyle(fontFamily: 'Quicksand', 
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: accentColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Lev tocable
                    GestureDetector(
                      onTap: _onTapLev,
                      behavior: HitTestBehavior.opaque,
                      child: SizedBox(
                        height: 142,
                        child: AnimatedBuilder(
                          animation: Listenable.merge([_animationController, _entranceAnimation]),
                          builder: (context, _) {
                            final enter = _entranceAnimation.value;
                            return FadeTransition(
                              opacity: _entranceAnimation,
                              child: Transform.scale(
                                scale: 0.90 + (0.10 * enter),
                                child: CustomPaint(
                                  size: const Size(144, 142),
                                  painter: LivingSeedSpiritPainter(
                                    animationValue: _animationController.value,
                                    emotion: emotion,
                                    isPetting: _isLevTapped,
                                    growthStage: sanctuary.growthStage,
                                    activeAccessory: sanctuary.activeAccessory,
                                    sizeScale: 0.62,
                                    leafWrapProgress: (emotion == LevEmotion.sheltered ? 1.0 : 0.0) * enter,
                                    sleepProgress: (emotion == LevEmotion.sleeping ? 1.0 : 0.0) * enter,
                                    breathingProgress: (emotion == LevEmotion.breathing ? 1.0 : 0.0) * enter,
                                    curiousProgress: (emotion == LevEmotion.curious ? 1.0 : 0.0) * enter,
                                    happyProgress: (emotion == LevEmotion.happy ? 1.0 : 0.0) * enter,
                                    prayProgress: (emotion == LevEmotion.praying ? 1.0 : 0.0) * enter,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 260),
                      child: Text(
                        _getDirectMessage(widget.categoryName, _intensityIndex),
                        key: ValueKey('msg_${_intensityIndex}_$_isLevTapped'),
                        textAlign: TextAlign.center,
                        style: TextStyle(fontFamily: 'PlusJakartaSans', 
                          fontSize: 14,
                          height: 1.45,
                          fontWeight: FontWeight.w500,
                          color: isDark ? LevTheme.levDarkText : LevTheme.levTextDark,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    // Selector sutil de intensidad
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: isDark
                            ? LevTheme.levDarkBg.withValues(alpha: 0.55)
                            : Colors.white.withValues(alpha: 0.80),
                        borderRadius: LevTheme.pillRadius,
                        border: Border.all(
                          color: isDark ? LevTheme.levDarkBorder : LevTheme.levBorder,
                        ),
                      ),
                      child: Row(
                        children: List.generate(_intensityLabels.length, (i) {
                          final selected = _intensityIndex == i;
                          return Expanded(
                            child: LevBounceTap(
                              useSelectionHaptic: true,
                              pressedScale: 0.94,
                              onTap: () => setState(() => _intensityIndex = i),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 220),
                                curve: Curves.easeOutCubic,
                                padding: const EdgeInsets.symmetric(vertical: 7),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? primaryActionColor
                                      : Colors.transparent,
                                  borderRadius: LevTheme.pillRadius,
                                ),
                                child: Text(
                                  _intensityLabels[i],
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontFamily: 'Quicksand', 
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: selected
                                        ? primaryOnAction
                                        : (isDark
                                            ? LevTheme.levDarkTextMuted
                                            : LevTheme.levTextMuted),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                    if (featuredHabit != null) ...[
                      const SizedBox(height: 16),
                      // Acción directa inmediata anclada a la paleta botánica real de Lev
                      LevBounceTap(
                        onTap: () => _openHabit(featuredHabit),
                        enableHaptics: false,
                        pressedScale: 0.96,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                          decoration: BoxDecoration(
                            color: primaryActionColor,
                            borderRadius: LevTheme.pillRadius,
                            boxShadow: isWarmEmotion
                                ? LevTheme.peachGlowShadow
                                : LevTheme.glowShadow,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.play_arrow_rounded,
                                size: 20,
                                color: primaryOnAction,
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  '${featuredHabit.title} · 60s',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontFamily: 'Quicksand', 
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                    color: primaryOnAction,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // --- 2. UN SOLO ATAJO INTERACTIVO OPCIONAL ---
              LevBounceTap(
                useSelectionHaptic: true,
                pressedScale: 0.97,
                onTap: () => altAction.onTap(context),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: isDark ? LevTheme.levDarkSurface : Colors.white,
                    borderRadius: LevTheme.cardRadius,
                    border: Border.all(
                      color: isDark ? LevTheme.levDarkBorder : LevTheme.levBorder,
                    ),
                    boxShadow: isDark ? LevTheme.darkSoftShadow : LevTheme.softShadow,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: isDark
                              ? LevTheme.levMatchaNight.withValues(alpha: 0.16)
                              : LevTheme.levMatchaLight,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          altAction.icon,
                          size: 20,
                          color: isDark ? LevTheme.levMatchaNight : LevTheme.levMatchaDark,
                        ),
                      ),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              altAction.title,
                              style: TextStyle(fontFamily: 'Quicksand', 
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: theme.colorScheme.onSurface,
                              ),
                            ),
                            Text(
                              altAction.subtitle,
                              style: TextStyle(fontFamily: 'PlusJakartaSans', 
                                fontSize: 12,
                                color: isDark ? LevTheme.levDarkTextMuted : LevTheme.levTextMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 18,
                        color: isDark ? LevTheme.levMatchaNight : LevTheme.levMatchaDark,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 26),

              // --- 3. OTRAS PAUSAS DE 60 SEGUNDOS (LIMPIAS Y SIN RUIDO) ---
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Pausas de 60 segundos',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontFamily: 'Quicksand', 
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: isDark ? LevTheme.levDarkText : LevTheme.levTextDark,
                      ),
                    ),
                  ),
                  if (otherHabits.length > 3)
                    GestureDetector(
                      onTap: () {
                        HapticsHelper.selection();
                        setState(() => _showAllHabits = !_showAllHabits);
                      },
                      child: Text(
                        _showAllHabits ? 'Ver menos' : 'Ver todas (${otherHabits.length})',
                        style: TextStyle(fontFamily: 'PlusJakartaSans', 
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: accentColor,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),

              ...visibleOtherHabits.map((habit) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _buildCalmHabitRow(habit, bgColor, rawAccent, accentColor, isDark, theme),
                );
              }),
            ],
          ),
        ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCalmHabitRow(
    MicroHabit habit,
    Color bgColor,
    Color rawAccent,
    Color accentColor,
    bool isDark,
    ThemeData theme,
  ) {
    return LevBounceTap(
      onTap: () => _openHabit(habit),
      enableHaptics: false,
      pressedScale: 0.97,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: LevTheme.storybookCard(isDark, radius: 16),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: isDark ? rawAccent.withValues(alpha: 0.20) : bgColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(habit.icon, size: 19, color: accentColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                habit.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontFamily: 'Quicksand', 
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: isDark ? LevTheme.levDarkTextMuted : LevTheme.levTextMuted,
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickAltAction {
  final IconData icon;
  final String title;
  final String subtitle;
  final void Function(BuildContext context) onTap;

  const _QuickAltAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
}
