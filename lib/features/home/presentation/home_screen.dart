import 'dart:math';
import 'dart:ui' show lerpDouble;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lev/core/theme/lev_theme.dart';
import 'package:lev/core/utils/haptics_helper.dart';
import 'package:lev/core/widgets/lev_motion.dart';
import 'package:lev/features/detox/presentation/phone_down_screen.dart';
import 'package:lev/features/habits/data/habits_database.dart';
import 'package:lev/features/habits/presentation/habit_timer_screen.dart';
import 'package:lev/features/home/presentation/widgets/sanctuary_audio_dialog.dart';
import 'package:lev/features/sanctuary/domain/sanctuary_state.dart';
import 'package:lev/features/sanctuary/presentation/controllers/sanctuary_controller.dart';
import 'package:lev/features/sanctuary/presentation/widgets/sanctuary_pond_painter.dart';
import 'package:lev/features/sanctuary/presentation/widgets/daily_greeting_dialog.dart';
import 'package:lev/features/sanctuary/presentation/widgets/evolution_celebration_dialog.dart';
import 'package:lev/features/crisis/presentation/crisis_sos_modal.dart';
import 'package:lev/features/sanctuary/presentation/widgets/sanctuary_weather_sheet.dart';
import 'package:lev/features/sanctuary/presentation/widgets/sanctuary_growth_dialog.dart';
import 'package:lev/features/settings/presentation/widgets/privacy_offline_dialog.dart';
import 'package:lev/features/profile/domain/user_profile.dart';
import 'package:lev/features/profile/presentation/user_profile_sheet.dart';
import 'package:lev/core/services/widget_sync_service.dart';
import 'package:lev/features/habits/presentation/widgets/somatic_focus_minigames.dart';

/// Pantalla Principal del Santuario:
/// Lev como protagonista absoluto en el centro con transiciones somáticas orgánicas
/// a 60 FPS, los 8 sprites de crecimiento y barra de acciones táctiles limpias.
class HomeScreen extends ConsumerStatefulWidget {
  final void Function(int)? onNavigateToTab;
  const HomeScreen({super.key, this.onNavigateToTab});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with TickerProviderStateMixin {
  Offset? _touchPosition;
  bool _isFingerActive = false;
  bool _hasCheckedGreeting = false;
  DateTime _lastPetTime = DateTime.fromMillisecondsSinceEpoch(0);

  // Física continua de seguimiento suave con inercia acuática y muelle de retorno orgánico
  Offset _currentSmoothedOffset = Offset.zero;
  Offset _targetOffset = Offset.zero;
  Offset _touchVelocity = Offset.zero;
  double _currentInfluence = 0.0;
  double _targetInfluence = 0.0;
  final DateTime _animStartTime = DateTime.now();
  double get _continuousTime =>
      DateTime.now().difference(_animStartTime).inMicroseconds / 3600000.0;

  late final AnimationController _ambientController;
  late final AnimationController _wrapController;
  late final AnimationController _sleepController;
  late final AnimationController _happyController;
  late final AnimationController _breathingController;
  late final AnimationController _jumpController;
  late final AnimationController _curiousController;
  late final AnimationController _sadController;
  late final AnimationController _anxiousController;
  late final AnimationController _tiredController;
  late final AnimationController _celebrateController;
  late final AnimationController _prayController;
  late final AnimationController _evolutionController;
  LevGrowthStage? _displayedStage;
  LevGrowthStage? _targetStage;

  @override
  void initState() {
    super.initState();
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    )..addListener(_onAmbientTick)..repeat();

    _wrapController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    );

    _sleepController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _happyController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );

    _breathingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _jumpController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    );

    _curiousController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _sadController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _anxiousController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _tiredController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _celebrateController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _prayController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );

    _evolutionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1450),
    )..addListener(() {
        // Intercambia el sprite justo en el pico de luz (0.35) para una metamorfosis sin corte
        if (_targetStage != null &&
            _displayedStage != _targetStage &&
            _evolutionController.value >= 0.35) {
          HapticsHelper.medium();
          setState(() => _displayedStage = _targetStage);
        }
      });

    // Escucha de acciones provenientes del Widget de Android
    WidgetsBinding.instance.addPostFrameCallback((_) {
      WidgetSyncService.init(
        onAction: (action) {
          if (!mounted) return;
          if (action == 'sos_rescue') {
            _triggerTripleTapAnxietyRescue();
          } else if (action == 'habit_pause') {
            ref.read(sanctuaryProvider.notifier).triggerAnxietyRescue(forcedTechniqueIndex: 1);
          }
        },
      );
    });
  }

  /// Triple toque anti-ansiedad o acción rápida desde el Widget:
  /// Dispara biofeedback somático triple, cambia el diálogo/emoción de Lev y abre el recurso calmante.
  Future<void> _triggerTripleTapAnxietyRescue() async {
    // Triple biofeedback háptico distintivo
    HapticsHelper.heavy();
    await Future.delayed(const Duration(milliseconds: 90));
    HapticsHelper.medium();
    await Future.delayed(const Duration(milliseconds: 90));
    HapticsHelper.light();

    if (!mounted) return;
    final controller = ref.read(sanctuaryProvider.notifier);
    final rescue = await controller.triggerAnxietyRescue();
    final technique = rescue['technique'] as int;
    final title = rescue['title'] as String;
    final dialogue = rescue['dialogue'] as String;

    if (!mounted) return;

    // Si la técnica seleccionada es el minijuego somático interactivo, abrir el modal
    if (technique == 0) {
      final minigameIdx = rescue['minigameIndex'] as int? ?? 0;
      SomaticMinigameModal.open(context, initialGameIndex: minigameIdx);
    }

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 4),
        behavior: SnackBarBehavior.floating,
        backgroundColor: LevTheme.levMatchaDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                color: Color(0x33FFFFFF),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.bolt_rounded,
                color: Color(0xFFFFD54F),
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'SOS Ansiedad: $title',
                    style: TextStyle(fontFamily: 'Quicksand', 
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    dialogue,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontFamily: 'PlusJakartaSans', 
                      fontSize: 12,
                      color: const Color(0xFFE0F2E9),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onAmbientTick() {
    if (!mounted) return;

    Offset nextOffset;
    if (_isFingerActive) {
      // Seguimiento suave del dedo mientras está activo en pantalla
      nextOffset = Offset.lerp(_currentSmoothedOffset, _targetOffset, 0.20)!;
      _touchVelocity = nextOffset - _currentSmoothedOffset;
    } else {
      // Retorno físico elástico con muelle amortiguado (damped spring return)
      // Lev acelera, desacelera suavemente y reposa de forma orgánica en el centro
      const double springStiffness = 0.12;
      const double fluidDamping = 0.82;
      _touchVelocity = (_touchVelocity + (_targetOffset - _currentSmoothedOffset) * springStiffness) * fluidDamping;
      if (_touchVelocity.distance > 0.12) {
        _touchVelocity = (_touchVelocity / _touchVelocity.distance) * 0.12;
      }
      nextOffset = _currentSmoothedOffset + _touchVelocity;

      if (nextOffset.distanceSquared < 0.00002 && _touchVelocity.distanceSquared < 0.00002) {
        nextOffset = Offset.zero;
        _touchVelocity = Offset.zero;
      }
    }

    final nextInfluence = (lerpDouble(_currentInfluence, _targetInfluence, 0.14) ?? 0.0);

    if ((nextOffset - _currentSmoothedOffset).distanceSquared > 0.000001 ||
        (nextInfluence - _currentInfluence).abs() > 0.001) {
      setState(() {
        _currentSmoothedOffset = nextOffset;
        _currentInfluence = nextInfluence;
      });
    }
  }

  @override
  void dispose() {
    _ambientController.removeListener(_onAmbientTick);
    _ambientController.dispose();
    _wrapController.dispose();
    _sleepController.dispose();
    _happyController.dispose();
    _breathingController.dispose();
    _jumpController.dispose();
    _curiousController.dispose();
    _sadController.dispose();
    _anxiousController.dispose();
    _tiredController.dispose();
    _celebrateController.dispose();
    _prayController.dispose();
    _evolutionController.dispose();
    super.dispose();
  }

  void _triggerRandomHabit() {
    HapticsHelper.light();
    final randHabit = HabitsDatabase.getRandomHabit();
    Navigator.push(
      context,
      LevPageRoute(builder: (context) => HabitTimerScreen(habit: randHabit)),
    );
  }

  void _checkDailyGreetingAndEvolution(SanctuaryState sanctuary, SanctuaryController controller) {
    if (sanctuary.pendingEvolutionStage != null) {
      final stage = sanctuary.pendingEvolutionStage!;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        controller.clearPendingEvolution();
        EvolutionCelebrationDialog.show(
          context,
          stage: stage,
          onDismiss: () {},
        );
      });
      return;
    }

    if (!_hasCheckedGreeting) {
      _hasCheckedGreeting = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        final greeting = await controller.checkDailyGreeting();
        if (greeting != null && mounted) {
          DailyGreetingDialog.show(
            context,
            title: greeting['title'] as String,
            message: greeting['body'] as String,
            rewardDrops: greeting['rewardDrops'] as int,
            onClaim: () {},
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final sanctuary = ref.watch(sanctuaryProvider);
    final controller = ref.read(sanctuaryProvider.notifier);

    // Escucha de cambios de estado emocional y metamorfosis de crecimiento
    ref.listen<SanctuaryState>(sanctuaryProvider, (previous, next) {
      // Metamorfosis animada en 3 fases al cambiar de etapa de crecimiento
      if (previous != null && previous.growthStage != next.growthStage) {
        HapticsHelper.light();
        _displayedStage = previous.growthStage;
        _targetStage = next.growthStage;
        _evolutionController.forward(from: 0.0).then((_) {
          if (mounted) {
            setState(() {
              _displayedStage = next.growthStage;
              _targetStage = null;
            });
            _evolutionController.reset();
          }
        });
      }
      // Abrazo protector
      if (next.emotion == LevEmotion.sheltered) {
        _wrapController.animateTo(1.0, curve: Curves.easeInOutCubic);
      } else {
        _wrapController.animateTo(0.0, curve: Curves.easeInOutCubic);
      }

      // Siesta
      if (next.emotion == LevEmotion.sleeping) {
        _sleepController.animateTo(1.0, curve: Curves.easeInOutCubic);
      } else {
        _sleepController.animateTo(0.0, curve: Curves.easeInOutCubic);
      }

      // Respiración
      if (next.emotion == LevEmotion.breathing) {
        _breathingController.animateTo(1.0, curve: Curves.easeInOutCubic);
      } else {
        _breathingController.animateTo(0.0, curve: Curves.easeInOutCubic);
      }

      // Cosquillas / Alegría
      if (next.isPetting || next.emotion == LevEmotion.happy) {
        _happyController.animateTo(1.0, curve: Curves.easeOutBack);
      } else {
        _happyController.animateTo(0.0, curve: Curves.easeInOutCubic);
      }

      // Curiosidad
      if (next.emotion == LevEmotion.curious) {
        _curiousController.animateTo(1.0, curve: Curves.easeOutBack);
      } else {
        _curiousController.animateTo(0.0, curve: Curves.easeInOutCubic);
      }

      // Tristeza
      if (next.emotion == LevEmotion.sad) {
        _sadController.animateTo(1.0, curve: Curves.easeInOutCubic);
      } else {
        _sadController.animateTo(0.0, curve: Curves.easeInOutCubic);
      }

      // Ansiedad
      if (next.emotion == LevEmotion.anxious) {
        _anxiousController.animateTo(1.0, curve: Curves.easeIn);
      } else {
        _anxiousController.animateTo(0.0, curve: Curves.easeInOutCubic);
      }

      // Cansancio
      if (next.emotion == LevEmotion.tired) {
        _tiredController.animateTo(1.0, curve: Curves.easeInOut);
      } else {
        _tiredController.animateTo(0.0, curve: Curves.easeInOutCubic);
      }

      // Celebración
      if (next.emotion == LevEmotion.celebrating) {
        _celebrateController.animateTo(1.0, curve: Curves.easeOutBack);
      } else {
        _celebrateController.animateTo(0.0, curve: Curves.easeInOutCubic);
      }

      // Oración y devoción
      if (next.emotion == LevEmotion.praying) {
        _prayController.animateTo(1.0, curve: Curves.easeInOutCubic);
      } else {
        _prayController.animateTo(0.0, curve: Curves.easeInOutCubic);
      }

      // Salto elástico con física de 4 fases
      if (next.emotion == LevEmotion.joyJump) {
        _jumpController.forward(from: 0.0).then((_) {
          if (mounted) _jumpController.reset();
        });
      }
    });

    _checkDailyGreetingAndEvolution(sanctuary, controller);

    return AnimatedBuilder(
      animation: _sleepController,
      builder: (context, _) {
        final sleepVal = _sleepController.value;
        final baseScaffoldBg = Theme.of(context).scaffoldBackgroundColor;
        final scaffoldBg = Color.lerp(baseScaffoldBg, LevTheme.levDarkBg, sleepVal)!;
        final isDarkEffective = Theme.of(context).brightness == Brightness.dark || sleepVal > 0.5;

        return Scaffold(
          backgroundColor: scaffoldBg,
          body: SafeArea(
            child: Column(
              children: [
                // --- CABECERA ---
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Etapa de crecimiento de Lev
                      Flexible(
                        child: LevBounceTap(
                          onTap: () => showSanctuaryGrowthDialog(context, ref, sanctuary, onNavigateToTab: widget.onNavigateToTab),
                          useSelectionHaptic: true,
                          child: LevGlassSurface(
                            borderRadius: LevTheme.pillRadius,
                            blurSigma: 10,
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            color: Color.lerp(
                              Theme.of(context).brightness == Brightness.dark
                                  ? LevTheme.levDarkSurface.withValues(alpha: 0.86)
                                  : Colors.white.withValues(alpha: 0.88),
                              LevTheme.levDarkSurface.withValues(alpha: 0.86),
                              sleepVal,
                            ),
                            borderColor: Color.lerp(
                              Theme.of(context).brightness == Brightness.dark
                                  ? LevTheme.levDarkBorder
                                  : const Color(0xFFC5D8BE),
                              LevTheme.levDarkBorder,
                              sleepVal,
                            ),
                            borderWidth: 1.8,
                            boxShadow: isDarkEffective
                                ? LevTheme.darkTactileShadow
                                : LevTheme.tactileShadow,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  sanctuary.stageMaterialIcon,
                                  size: 15,
                                  color: isDarkEffective
                                      ? LevTheme.levMatchaNight
                                      : LevTheme.levMatchaDark,
                                ),
                                const SizedBox(width: 5),
                                Flexible(
                                  child: Text(
                                    sanctuary.stageName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontFamily: 'Quicksand',
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: -0.1,
                                      color: Color.lerp(
                                        Theme.of(context).colorScheme.onSurface,
                                        LevTheme.levDarkText,
                                        sleepVal,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 2),
                                Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  size: 14,
                                  color: Color.lerp(LevTheme.levTextMuted, LevTheme.levDarkTextMuted, sleepVal),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),

                      // Botones de acción derecha
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Gotas de cuidado -> Navegar a la Tienda
                          LevBounceTap(
                            useSelectionHaptic: true,
                            onTap: () {
                              if (widget.onNavigateToTab != null) {
                                widget.onNavigateToTab!(2);
                              } else {
                                showSanctuaryGrowthDialog(context, ref, sanctuary, initialTab: 1, onNavigateToTab: widget.onNavigateToTab);
                              }
                            },
                            child: LevGlassSurface(
                              borderRadius: LevTheme.pillRadius,
                              blurSigma: 10,
                              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                              color: Color.lerp(
                                Theme.of(context).brightness == Brightness.dark
                                    ? LevTheme.levDarkSurface.withValues(alpha: 0.86)
                                    : Colors.white.withValues(alpha: 0.88),
                                LevTheme.levDarkSurface.withValues(alpha: 0.86),
                                sleepVal,
                              ),
                              borderColor: Color.lerp(
                                Theme.of(context).brightness == Brightness.dark
                                    ? LevTheme.levDarkBorder
                                    : const Color(0xFFBDD8E6),
                                LevTheme.levDarkBorder,
                                sleepVal,
                              ),
                              borderWidth: 1.8,
                              boxShadow: isDarkEffective
                                  ? LevTheme.darkTactileShadow
                                  : LevTheme.tactileColorShadow(const Color(0xFFCDE1EC)),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.water_drop_rounded,
                                    size: 14,
                                    color: Color(0xFF2B90C9),
                                  ),
                                  const SizedBox(width: 3),
                                  LevAnimatedNumber(
                                    value: sanctuary.careDrops,
                                    style: TextStyle(
                                      fontFamily: 'Quicksand',
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: Color.lerp(
                                        Theme.of(context).brightness == Brightness.dark
                                            ? LevTheme.levDarkText
                                            : LevTheme.levTextDark,
                                        LevTheme.levDarkText,
                                        sleepVal,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),

                          // Cápsula unificada moderna para herramientas del santuario
                          LevGlassSurface(
                            borderRadius: LevTheme.pillRadius,
                            blurSigma: 10,
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
                            color: Color.lerp(
                              Theme.of(context).brightness == Brightness.dark
                                  ? LevTheme.levDarkSurface.withValues(alpha: 0.86)
                                  : Colors.white.withValues(alpha: 0.88),
                              LevTheme.levDarkSurface.withValues(alpha: 0.86),
                              sleepVal,
                            ),
                            borderColor: Color.lerp(
                              Theme.of(context).brightness == Brightness.dark
                                  ? LevTheme.levDarkBorder
                                  : const Color(0xFFC5D8BE),
                              LevTheme.levDarkBorder,
                              sleepVal,
                            ),
                            borderWidth: 1.8,
                            boxShadow: isDarkEffective
                                ? LevTheme.darkTactileShadow
                                : LevTheme.tactileShadow,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _HeaderIconBtn(
                                  icon: Icons.graphic_eq_rounded,
                                  tooltip: 'Sonidos del Santuario',
                                  sleepProgress: sleepVal,
                                  onTap: () => showDialog(
                                    context: context,
                                    builder: (context) => const SanctuaryAudioDialog(),
                                  ),
                                ),
                                _HeaderIconBtn(
                                  icon: sanctuary.weather.icon,
                                  tooltip: 'Clima: ${sanctuary.weather.label}',
                                  sleepProgress: sleepVal,
                                  onTap: () => showSanctuaryWeatherSheet(context, controller, sanctuary.weather),
                                ),
                                _HeaderIconBtn(
                                  icon: Icons.person_outline_rounded,
                                  tooltip: 'Perfil: ${sanctuary.userProfile.name} (${sanctuary.userProfile.stage.shortLabel})',
                                  sleepProgress: sleepVal,
                                  onTap: () => UserProfileSheet.show(context),
                                ),
                                _HeaderIconBtn(
                                  icon: Icons.shield_outlined,
                                  iconColor: isDarkEffective ? LevTheme.levMatchaNight : LevTheme.levMatchaDark,
                                  tooltip: 'Privacidad y datos',
                                  sleepProgress: sleepVal,
                                  onTap: () => showPrivacyOfflineDialog(context),
                                ),
                                _HeaderIconBtn(
                                  icon: Icons.health_and_safety_rounded,
                                  iconColor: const Color(0xFFE57373),
                                  tooltip: 'Líneas de ayuda y SOS',
                                  sleepProgress: sleepVal,
                                  onTap: () => CrisisSosModal.show(context),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

            // --- ESPACIO CENTRAL: LEV COMO PROTAGONISTA ---
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final areaWidth = constraints.maxWidth;
                  final areaHeight = constraints.maxHeight;
                  final centerX = areaWidth * 0.5;
                  final centerY = areaHeight * 0.48;

                  double touchDist = 999.0;
                  if (_touchPosition != null) {
                    final dx = _touchPosition!.dx - centerX;
                    final dy = _touchPosition!.dy - centerY;
                    touchDist = sqrt(dx * dx + dy * dy);
                  }

                  void handleTouch(Offset localPos, {bool allowPetTrigger = true}) {
                    _touchPosition = localPos;
                    _isFingerActive = true;
                    _targetInfluence = 1.0;

                    final dx = localPos.dx - centerX;
                    final dy = localPos.dy - centerY;
                    _targetOffset = Offset(
                      (dx / (areaWidth * 0.5)).clamp(-1.0, 1.0),
                      (dy / (areaHeight * 0.48)).clamp(-1.0, 1.0),
                    );

                    final dist = sqrt(dx * dx + dy * dy);
                    if (allowPetTrigger && dist < 110.0) {
                      final now = DateTime.now();
                      // Caricia serena con pausa de 1.4s: solo acaricia a Lev sin disparar juegos ni SOS
                      if (now.difference(_lastPetTime).inMilliseconds > 1400) {
                        _lastPetTime = now;
                        controller.petLev();
                      }
                    }
                  }

                  void handleTouchEnd() {
                    _isFingerActive = false;
                    _targetInfluence = 0.0;
                    _targetOffset = Offset.zero;
                    _touchPosition = null;
                  }

                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onPanDown: (details) => handleTouch(details.localPosition, allowPetTrigger: true),
                    onPanUpdate: (details) => handleTouch(details.localPosition, allowPetTrigger: true),
                    onPanEnd: (_) => handleTouchEnd(),
                    onPanCancel: () => handleTouchEnd(),
                    onTapDown: (details) => handleTouch(details.localPosition, allowPetTrigger: false),
                    onTapUp: (_) => handleTouchEnd(),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Canvas continuo a 60 FPS con todas las animaciones y sprites
                        AnimatedBuilder(
                          animation: Listenable.merge([
                            _ambientController,
                            _wrapController,
                            _sleepController,
                            _happyController,
                            _breathingController,
                            _jumpController,
                            _curiousController,
                            _sadController,
                            _anxiousController,
                            _tiredController,
                            _celebrateController,
                            _prayController,
                            _evolutionController,
                          ]),
                          builder: (context, child) {
                            return CustomPaint(
                              size: Size.infinite,
                              painter: SanctuaryPondPainter(
                                animationValue: _continuousTime,
                                timeOfDay: sanctuary.effectiveTimeOfDay,
                                emotion: sanctuary.emotion,
                                bloomingFlowers: sanctuary.bloomingFlowers,
                                careDrops: sanctuary.careDrops,
                                isPetting: sanctuary.isPetting,
                                growthStage: _displayedStage ?? sanctuary.growthStage,
                                growthFactor: sanctuary.growthFactor,
                                activeDecors: sanctuary.activeDecors,
                                activeAccessory: sanctuary.activeAccessory,
                                touchNormalizedOffset: _currentSmoothedOffset,
                                touchLocalPosition: _touchPosition,
                                isFingerActive: _isFingerActive,
                                touchDistance: _touchPosition != null ? touchDist : (_currentSmoothedOffset.distance * 100.0),
                                weather: sanctuary.weather,
                                isWatering: sanctuary.isWatering,
                                leafWrapProgress: _wrapController.value,
                                sleepProgress: _sleepController.value,
                                happyProgress: _happyController.value,
                                breathingProgress: _breathingController.value,
                                jumpProgress: _jumpController.value,
                                curiousProgress: _curiousController.value,
                                sadProgress: _sadController.value,
                                anxiousProgress: _anxiousController.value,
                                tiredProgress: _tiredController.value,
                                celebrateProgress: _celebrateController.value,
                                prayProgress: _prayController.value,
                                evolutionProgress: _evolutionController.value,
                              ),
                            );
                          },
                        ),

                    // Indicador animado de modo activo (Oración / Respiración / Calma)
                    Positioned(
                      top: 14,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 360),
                        switchInCurve: Curves.easeOutBack,
                        switchOutCurve: Curves.easeInCubic,
                        transitionBuilder: (child, anim) {
                          return FadeTransition(
                            opacity: anim,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: const Offset(0, -0.35),
                                end: Offset.zero,
                              ).animate(anim),
                              child: child,
                            ),
                          );
                        },
                        child: sanctuary.emotion == LevEmotion.praying
                            ? LevGlassSurface(
                                key: const ValueKey('badge_praying'),
                                borderRadius: LevTheme.pillRadius,
                                blurSigma: 12,
                                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
                                color: isDarkEffective
                                    ? LevTheme.levDarkSurface.withValues(alpha: 0.90)
                                    : Colors.white.withValues(alpha: 0.92),
                                borderColor: const Color(0xFFFFD54F),
                                borderWidth: 1.5,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.auto_awesome_rounded,
                                      size: 17,
                                      color: Color(0xFFD4AF37),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Momento de Oración y Confianza',
                                      style: TextStyle(fontFamily: 'PlusJakartaSans', 
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: isDarkEffective
                                            ? const Color(0xFFFFE082)
                                            : const Color(0xFF8D6E00),
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : (sanctuary.emotion == LevEmotion.breathing ||
                                    sanctuary.emotion == LevEmotion.anxious)
                                ? LevGlassSurface(
                                    key: ValueKey('badge_${sanctuary.emotion.name}'),
                                    borderRadius: LevTheme.pillRadius,
                                    blurSigma: 12,
                                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
                                    color: isDarkEffective
                                        ? LevTheme.levDarkSurface.withValues(alpha: 0.90)
                                        : Colors.white.withValues(alpha: 0.90),
                                    borderColor: isDarkEffective
                                        ? LevTheme.levMatchaNight.withValues(alpha: 0.5)
                                        : LevTheme.levMatchaLight,
                                    borderWidth: 1.5,
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.air_rounded,
                                          size: 17,
                                          color: isDarkEffective
                                              ? LevTheme.levMatchaNight
                                              : LevTheme.levMatchaDark,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          sanctuary.emotion == LevEmotion.anxious
                                              ? 'Respirando contigo para calmarte'
                                              : 'Respiración somática guiada',
                                          style: TextStyle(fontFamily: 'PlusJakartaSans', 
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: isDarkEffective
                                                ? LevTheme.levMatchaNight
                                                : LevTheme.levMatchaDark,
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                : const SizedBox.shrink(key: ValueKey('badge_empty')),
                      ),
                    ),

                    // Bocadillo de diálogo orgánico de Lev con espacio libre para el botón de chat
                    Positioned(
                      bottom: 22,
                      left: 18,
                      right: 76,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: AnimatedSize(
                          duration: const Duration(milliseconds: 280),
                          curve: Curves.easeOutCubic,
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 340),
                            transitionBuilder: (child, animation) {
                              return FadeTransition(
                                opacity: animation,
                                child: SlideTransition(
                                  position: Tween<Offset>(
                                    begin: const Offset(0, 0.12),
                                    end: Offset.zero,
                                  ).animate(CurvedAnimation(
                                    parent: animation,
                                    curve: Curves.easeOutCubic,
                                  )),
                                  child: child,
                                ),
                              );
                            },
                            child: LevGlassSurface(
                              key: ValueKey(sanctuary.dialogue),
                              constraints: const BoxConstraints(maxWidth: 344),
                              borderRadius: BorderRadius.circular(26),
                              blurSigma: 16,
                              padding: const EdgeInsets.fromLTRB(14, 13, 18, 13),
                              color: Color.lerp(
                                Theme.of(context).brightness == Brightness.dark
                                    ? const Color(0xE8162520)
                                    : const Color(0xF5FFFDF8),
                                const Color(0xEB162520),
                                sleepVal,
                              ),
                              borderColor: Color.lerp(
                                Theme.of(context).brightness == Brightness.dark
                                    ? LevTheme.levMatchaNight.withValues(alpha: 0.38)
                                    : const Color(0xFFC5D8BE),
                                LevTheme.levMatchaNight.withValues(alpha: 0.35),
                                sleepVal,
                              ),
                              borderWidth: 1.8,
                              boxShadow: isDarkEffective
                                  ? LevTheme.darkTactileShadow
                                  : LevTheme.tactileShadow,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // Medallón sutil izquierdo con color emocional
                                  Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      color: _getDialogueIconColor(sanctuary.emotion, sanctuary.isPetting)
                                          .withValues(alpha: isDarkEffective ? 0.20 : 0.14),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      _getDialogueIcon(sanctuary.emotion, sanctuary.isPetting),
                                      size: 17,
                                      color: _getDialogueIconColor(sanctuary.emotion, sanctuary.isPetting),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Flexible(
                                    child: Text(
                                      sanctuary.dialogue,
                                      style: TextStyle(
                                        fontFamily: 'PlusJakartaSans',
                                        fontSize: 13.8,
                                        fontWeight: FontWeight.w500,
                                        color: Color.lerp(
                                          Theme.of(context).brightness == Brightness.dark
                                              ? LevTheme.levDarkText
                                              : LevTheme.levTextDark,
                                          LevTheme.levDarkText,
                                          sleepVal,
                                        ),
                                        height: 1.44,
                                      ),
                                      textAlign: TextAlign.left,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // --- BARRA DE ACCIONES CON ICONOS, FADE LATERAL Y MICRO-ANIMACIONES ---
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 8, 0, 14),
              child: ShaderMask(
                shaderCallback: (Rect bounds) {
                  return const LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      Colors.transparent,
                      Colors.white,
                      Colors.white,
                      Colors.transparent,
                    ],
                    stops: [0.0, 0.04, 0.96, 1.0],
                  ).createShader(bounds);
                },
                blendMode: BlendMode.dstIn,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 2, 16, 10),
                  clipBehavior: Clip.none,
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    children: [
                      _buildPillAction(
                        icon: Icons.phone_android_rounded,
                        label: 'Soltar Móvil',
                        accentColor: LevTheme.levMatchaDark,
                        isActive: false,
                        sleepProgress: sleepVal,
                        onTap: () {
                          HapticsHelper.selection();
                          Navigator.of(context).push(
                            LevPageRoute(
                              builder: (_) => const PhoneDownScreen(),
                            ),
                          );
                        },
                      ),
                    const SizedBox(width: 8),
                    _buildPillAction(
                      icon: Icons.air_rounded,
                      label: 'Respirar',
                      accentColor: const Color(0xFF428496),
                      isActive: sanctuary.emotion == LevEmotion.breathing,
                      sleepProgress: sleepVal,
                      onTap: () {
                        if (sanctuary.emotion == LevEmotion.breathing) {
                          controller.setPeacefulState();
                        } else {
                          controller.startBreathing();
                        }
                      },
                    ),
                    const SizedBox(width: 10),
                    _buildPillAction(
                      icon: Icons.auto_awesome_rounded,
                      label: 'Orar',
                      accentColor: const Color(0xFFC79B2D),
                      isActive: sanctuary.emotion == LevEmotion.praying,
                      sleepProgress: sleepVal,
                      onTap: () {
                        if (sanctuary.emotion == LevEmotion.praying) {
                          controller.setPeacefulState();
                        } else {
                          controller.prayWithLev();
                        }
                      },
                    ),
                    const SizedBox(width: 10),
                    _buildPillAction(
                      icon: Icons.favorite_rounded,
                      label: 'Acariciar',
                      accentColor: const Color(0xFFD96F56),
                      isActive: sanctuary.isPetting || sanctuary.emotion == LevEmotion.happy,
                      sleepProgress: sleepVal,
                      onTap: () => controller.petLev(),
                    ),
                    const SizedBox(width: 10),
                    _buildPillAction(
                      icon: Icons.spa_rounded,
                      label: 'Abrazo',
                      accentColor: LevTheme.levMatchaDark,
                      isActive: sanctuary.emotion == LevEmotion.sheltered,
                      sleepProgress: sleepVal,
                      onTap: () {
                        if (sanctuary.emotion == LevEmotion.sheltered) {
                          controller.setPeacefulState();
                        } else {
                          controller.hugLev();
                        }
                      },
                    ),
                    const SizedBox(width: 10),
                    _buildPillAction(
                      icon: Icons.lightbulb_outline_rounded,
                      label: 'Curioso',
                      accentColor: const Color(0xFFC88A32),
                      isActive: sanctuary.emotion == LevEmotion.curious,
                      sleepProgress: sleepVal,
                      onTap: () {
                        if (sanctuary.emotion == LevEmotion.curious) {
                          controller.setPeacefulState();
                        } else {
                          controller.setCuriousState();
                        }
                      },
                    ),
                    const SizedBox(width: 10),
                    _buildPillAction(
                      icon: Icons.bedtime_rounded,
                      label: 'Dormir',
                      accentColor: const Color(0xFF6E5D94),
                      isActive: sanctuary.emotion == LevEmotion.sleeping,
                      sleepProgress: sleepVal,
                      onTap: () {
                        if (sanctuary.emotion == LevEmotion.sleeping) {
                          controller.petLev();
                        } else {
                          controller.putToSleep();
                        }
                      },
                    ),
                    const SizedBox(width: 10),
                    _buildPillAction(
                      icon: Icons.auto_awesome_rounded,
                      label: 'Alegrar',
                      accentColor: const Color(0xFFD98A36),
                      isActive: sanctuary.emotion == LevEmotion.joyJump,
                      sleepProgress: sleepVal,
                      onTap: () => controller.triggerJoyJump(),
                    ),
                    const SizedBox(width: 10),
                    _buildPillAction(
                      icon: Icons.celebration_rounded,
                      label: 'Celebrar',
                      accentColor: const Color(0xFFE06D58),
                      isActive: sanctuary.emotion == LevEmotion.celebrating,
                      sleepProgress: sleepVal,
                      onTap: () => controller.setCelebratingState(),
                    ),
                    const SizedBox(width: 8),
                    _buildPillAction(
                      icon: Icons.bolt_rounded,
                      label: 'Pausa 60s',
                      isActive: false,
                      accentColor: LevTheme.levMatcha,
                      sleepProgress: sleepVal,
                      onTap: _triggerRandomHabit,
                    ),
                  ],
                ),
              ),
              ),
            ),
          ],
        ),
      ),
    );
  },
);
  }


  IconData _getDialogueIcon(LevEmotion emotion, bool isPetting) {
    if (isPetting) return Icons.favorite_rounded;
    switch (emotion) {
      case LevEmotion.breathing:
      case LevEmotion.anxious:
        return Icons.air_rounded;
      case LevEmotion.sheltered:
      case LevEmotion.sad:
        return Icons.spa_rounded;
      case LevEmotion.curious:
        return Icons.lightbulb_outline_rounded;
      case LevEmotion.sleeping:
      case LevEmotion.tired:
        return Icons.bedtime_rounded;
      case LevEmotion.joyJump:
      case LevEmotion.celebrating:
      case LevEmotion.praying:
        return Icons.auto_awesome_rounded;
      case LevEmotion.happy:
        return Icons.favorite_rounded;
      default:
        return Icons.chat_bubble_outline_rounded;
    }
  }

  Color _getDialogueIconColor(LevEmotion emotion, bool isPetting) {
    if (isPetting) return LevTheme.levPeach;
    switch (emotion) {
      case LevEmotion.praying:
        return const Color(0xFFD4AF37);
      case LevEmotion.sad:
        return const Color(0xFF5C85A0);
      case LevEmotion.anxious:
        return const Color(0xFF8B5E8E);
      case LevEmotion.curious:
        return const Color(0xFFFFA000);
      case LevEmotion.celebrating:
      case LevEmotion.joyJump:
        return const Color(0xFFB7A648);
      default:
        return LevTheme.levMatchaDark;
    }
  }

  Widget _buildPillAction({
    required IconData icon,
    required String label,
    required bool isActive,
    required VoidCallback onTap,
    Color? accentColor,
    double sleepProgress = 0.0,
  }) {
    final activeColor = accentColor ?? LevTheme.levMatchaDark;
    final isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    final baseBg = isDarkTheme ? LevTheme.levDarkSurface : const Color(0xFFFFFDF9);
    final targetBg = LevTheme.levDarkSurface;
    final baseText = isDarkTheme ? LevTheme.levDarkText : LevTheme.levTextDark;
    final targetText = LevTheme.levDarkText;
    final baseIcon = isDarkTheme ? LevTheme.levMatchaNight : (accentColor ?? LevTheme.levMatchaDark);
    final targetIcon = LevTheme.levMatchaNight;

    return LevBounceTap(
      onTap: onTap,
      pressedScale: 0.94,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.fromLTRB(7, 7, 15, 7),
        decoration: BoxDecoration(
          color: isActive
              ? activeColor
              : Color.lerp(baseBg, targetBg, sleepProgress),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: isActive
                ? Color.lerp(activeColor, Colors.black, 0.16)!
                : Color.lerp(
                    isDarkTheme ? LevTheme.levDarkBorder : const Color(0xFFCDE0C6),
                    LevTheme.levDarkBorder,
                    sleepProgress,
                  )!,
            width: 1.8,
          ),
          boxShadow: isActive
              ? LevTheme.tactileColorShadow(Color.lerp(activeColor, Colors.black, 0.24)!)
              : (isDarkTheme || sleepProgress > 0.5
                  ? LevTheme.darkTactileShadow
                  : LevTheme.tactileShadow),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Medallón circular que da jerarquía visual y equilibrio al botón frente a la letra
            AnimatedContainer(
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOutCubic,
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isActive
                    ? Colors.white.withValues(alpha: 0.22)
                    : Color.lerp(
                        baseIcon.withValues(alpha: isDarkTheme ? 0.18 : 0.12),
                        targetIcon.withValues(alpha: 0.18),
                        sleepProgress,
                      ),
              ),
              child: AnimatedScale(
                scale: isActive ? 1.10 : 1.0,
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutBack,
                child: Icon(
                  icon,
                  size: 16,
                  color: isActive
                      ? Colors.white
                      : Color.lerp(baseIcon, targetIcon, sleepProgress),
                ),
              ),
            ),
            const SizedBox(width: 9),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Quicksand',
                fontSize: 14,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.1,
                color: isActive
                    ? Colors.white
                    : Color.lerp(baseText, targetText, sleepProgress),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderIconBtn extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final String tooltip;
  final VoidCallback onTap;
  final double sleepProgress;

  const _HeaderIconBtn({
    required this.icon,
    this.iconColor,
    required this.tooltip,
    required this.onTap,
    this.sleepProgress = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    final baseText = isDarkTheme ? LevTheme.levDarkText : LevTheme.levTextDark;
    final targetText = LevTheme.levDarkText;

    return Tooltip(
      message: tooltip,
      child: LevBounceTap(
        onTap: onTap,
        pressedScale: 0.85,
        child: SizedBox(
          width: 30,
          height: 28,
          child: Center(
            child: Icon(
              icon,
              size: 16,
              color: iconColor ?? Color.lerp(baseText, targetText, sleepProgress),
            ),
          ),
        ),
      ),
    );
  }
}
