import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lev/core/audio/sanctuary_audio_service.dart';
import 'package:lev/core/theme/lev_theme.dart';
import 'package:lev/core/utils/haptics_helper.dart';
import 'package:lev/core/widgets/lev_motion.dart';
import 'package:lev/features/habits/domain/micro_habit.dart';
import 'package:lev/features/habits/presentation/widgets/interactive_habit_widgets.dart';
import 'package:lev/features/habits/presentation/widgets/petal_celebration_overlay.dart';
import 'package:lev/features/habits/presentation/widgets/habit_celebration_modal.dart';
import 'package:lev/features/home/presentation/widgets/sanctuary_audio_dialog.dart';
import 'package:lev/features/sanctuary/domain/sanctuary_state.dart';
import 'package:lev/features/sanctuary/presentation/controllers/sanctuary_controller.dart';
import 'package:lev/features/sanctuary/presentation/widgets/living_seed_spirit_painter.dart';

/// Pantalla de Hábito completamente interactiva.
/// Lev está presente durante todo el hábito, haciendo lo mismo que el usuario.
/// Los pasos se muestran de uno en uno con animación slide.
class HabitTimerScreen extends ConsumerStatefulWidget {
  final MicroHabit habit;

  const HabitTimerScreen({super.key, required this.habit});

  @override
  ConsumerState<HabitTimerScreen> createState() => _HabitTimerScreenState();
}

class _HabitTimerScreenState extends ConsumerState<HabitTimerScreen>
    with TickerProviderStateMixin {
  late int _remainingSeconds;
  Timer? _timer;
  bool _isRunning = true;
  bool _isCompleted = false;
  bool _rewardClaimed = false;
  bool _triggerPetals = false;
  bool _eyesClosedMode = false;
  bool _showDetails = false;

  // Animaciones de paso y progreso fluido a 60 FPS
  late final AnimationController _stepSlideController;
  late final AnimationController _levController;
  late final AnimationController _progressController;
  bool _isAnimating = false; // Cola anti-colisión
  int _currentStepIndex = 0;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = widget.habit.durationSeconds;

    _stepSlideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _levController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..repeat();

    _progressController = AnimationController(
      vsync: this,
      duration: Duration(seconds: widget.habit.durationSeconds),
    )..forward();

    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 1) {
        final newStep = _getActiveStepIndex;
        if (newStep != _currentStepIndex && !_isAnimating) {
          _animateToStep(newStep);
          // Campanilla auditiva suave al cambiar de paso para poder estar con ojos cerrados
          ref.read(sanctuaryAudioProvider.notifier).playWaterDropSfx();
          HapticsHelper.selection();
        }
        setState(() => _remainingSeconds--);
        if (_remainingSeconds % 15 == 0) HapticsHelper.selection();
      } else {
        setState(() {
          _remainingSeconds = 0;
          _isRunning = false;
          _isCompleted = true;
          _triggerPetals = true;
        });
        _timer?.cancel();
        _onFinish();
      }
    });
  }

  Future<void> _animateToStep(int newStep) async {
    if (_isAnimating) return;
    _isAnimating = true;
    await _stepSlideController.forward(from: 0.0);
    setState(() => _currentStepIndex = newStep);
    await _stepSlideController.reverse();
    _isAnimating = false;
  }

  void _togglePlayPause() {
    HapticsHelper.light();
    setState(() {
      _isRunning = !_isRunning;
      if (_isRunning) {
        _progressController.forward();
        _startTimer();
      } else {
        _progressController.stop();
        _timer?.cancel();
      }
    });
  }

  void _resetTimer() {
    HapticsHelper.light();
    setState(() {
      _timer?.cancel();
      _remainingSeconds = widget.habit.durationSeconds;
      _isRunning = true;
      _isCompleted = false;
      _triggerPetals = false;
      _currentStepIndex = 0;
      _isAnimating = false;
    });
    _progressController.forward(from: 0.0);
    _startTimer();
  }

  void _onFinish() {
    if (_rewardClaimed) return;
    _rewardClaimed = true;
    _timer?.cancel();
    _progressController.stop();
    _progressController.value = 1.0;
    HapticsHelper.timerAlarm();
    ref.read(sanctuaryAudioProvider.notifier).playTimerAlarmSfx();
    setState(() {
      _remainingSeconds = 0;
      _isRunning = false;
      _isCompleted = true;
      _triggerPetals = true;
    });
    ref.read(sanctuaryProvider.notifier).onHabitCompleted(widget.habit.id);
    _showCompletionDialog();
  }

  void _showCompletionDialog() {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'Celebration',
      barrierColor: Colors.black.withValues(alpha: 0.42),
      transitionDuration: const Duration(milliseconds: 400),
      pageBuilder: (dialogContext, anim1, anim2) {
        return HabitCelebrationModal(
          habit: widget.habit,
          onClose: () {
            HapticsHelper.light();
            Navigator.of(dialogContext).pop();
          },
        );
      },
      transitionBuilder: (context, anim1, anim2, child) {
        final curved = CurvedAnimation(parent: anim1, curve: Curves.easeOutBack);
        return FadeTransition(
          opacity: anim1,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.86, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _stepSlideController.dispose();
    _levController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  int get _getActiveStepIndex {
    final totalSteps = widget.habit.steps.length;
    if (totalSteps == 0) return 0;
    final elapsed = widget.habit.durationSeconds - _remainingSeconds;
    final secondsPerStep = widget.habit.durationSeconds / totalSteps;
    return (elapsed / secondsPerStep).floor().clamp(0, totalSteps - 1);
  }

  @override
  Widget build(BuildContext context) {
    final audioState = ref.watch(sanctuaryAudioProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = LevTheme.getEmotionAccentColor(widget.habit.category);

    final currentView = _eyesClosedMode
        ? KeyedSubtree(
            key: const ValueKey('eyes_closed_view'),
            child: _buildEyesClosedView(),
          )
        : KeyedSubtree(
            key: const ValueKey('timer_active_view'),
            child: PetalCelebrationOverlay(
              showCelebration: _triggerPetals,
              child: Scaffold(
                backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: Container(
          decoration: BoxDecoration(
            gradient: LevTheme.storybookBackdrop(isDark),
          ),
          child: SafeArea(
            child: Column(
              children: [
                // Cabecera táctil Storybook 3D (mismo estilo que el Santuario)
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
                            color: isDark ? LevTheme.levDarkText : LevTheme.levTextDark,
                          ),
                        ),
                      ),
                      const Expanded(
                        child: Text(
                          'Pausa Consciente',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Quicksand',
                            fontWeight: FontWeight.w700,
                            fontSize: 18.5,
                          ),
                        ),
                      ),
                      LevBounceTap(
                        useSelectionHaptic: true,
                        onTap: () => SanctuaryAudioDialog.show(context),
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: LevTheme.storybookPill(
                            isDark,
                            color: audioState.isPlaying
                                ? (isDark ? LevTheme.levMatchaNight : LevTheme.levMatchaDark)
                                : null,
                            borderColor: audioState.isPlaying
                                ? (isDark ? LevTheme.levMatchaNight : const Color(0xFF43613B))
                                : null,
                            ledgeColor: audioState.isPlaying
                                ? (isDark ? const Color(0xFF0A120F) : const Color(0xFF3E5B37))
                                : null,
                            radius: 13,
                          ),
                          child: Icon(
                            audioState.isPlaying ? Icons.volume_up_rounded : Icons.music_note_rounded,
                            size: 19,
                            color: audioState.isPlaying
                                ? (isDark ? LevTheme.levDarkBg : Colors.white)
                                : (isDark ? LevTheme.levDarkText : LevTheme.levMatchaDark),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      LevBounceTap(
                        useSelectionHaptic: true,
                        onTap: _resetTimer,
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: LevTheme.storybookPill(isDark, radius: 13),
                          child: Icon(
                            Icons.refresh_rounded,
                            size: 20,
                            color: isDark ? LevTheme.levDarkText : LevTheme.levTextDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Badge + título + toggle Ojos Cerrados
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 5),
                        decoration: BoxDecoration(
                          color: isDark
                              ? accentColor.withValues(alpha: 0.16)
                              : LevTheme.getEmotionBgColor(widget.habit.category),
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(
                            color: accentColor.withValues(alpha: isDark ? 0.35 : 0.32),
                            width: 1.5,
                          ),
                        ),
                        child: Text(
                          widget.habit.category,
                          style: TextStyle(
                            fontFamily: 'Quicksand',
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: isDark ? LevTheme.levMatchaNight : accentColor,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.habit.title,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Quicksand',
                          fontSize: 21,
                          fontWeight: FontWeight.w700,
                          color: isDark ? LevTheme.levDarkText : LevTheme.levTextDark,
                        ),
                      ),
                      const SizedBox(height: 10),
                      LevBounceTap(
                        useSelectionHaptic: true,
                        onTap: () => setState(() => _eyesClosedMode = true),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: LevTheme.storybookPill(isDark, radius: 13),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 22,
                                height: 22,
                                decoration: BoxDecoration(
                                  color: (isDark ? LevTheme.levMatchaNight : LevTheme.levMatchaDark)
                                      .withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(7),
                                ),
                                child: Icon(
                                  Icons.bedtime_outlined,
                                  size: 13,
                                  color: isDark ? LevTheme.levMatchaNight : LevTheme.levMatchaDark,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  'Cerrar Ojos / Dejar Móvil 📵',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontFamily: 'Quicksand',
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: isDark ? LevTheme.levDarkText : LevTheme.levTextDark,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Progreso de tiempo continuo a 60 FPS en cápsula Storybook 3D
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: AnimatedBuilder(
                          animation: _progressController,
                          builder: (context, _) {
                            return Container(
                              height: 12,
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                color: isDark ? LevTheme.levDarkSurface : LevTheme.levPaper,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: isDark ? LevTheme.levDarkBorder : LevTheme.levPaperBorder,
                                  width: 1.5,
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(5),
                                child: LinearProgressIndicator(
                                  value: _progressController.value,
                                  backgroundColor: Colors.transparent,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    isDark ? LevTheme.levMatchaNight : accentColor,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: LevTheme.storybookPill(isDark, radius: 11),
                        child: Text(
                          '$_remainingSeconds s',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Quicksand',
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: isDark ? LevTheme.levDarkText : LevTheme.levTextDark,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Área principal: Presencia de Lev + Timeline unificado de pasos
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
                    child: Column(
                      children: [
                        // Presencia visual zen de Lev o Guía de respiración
                        _buildCompanionVisual(),
                        const SizedBox(height: 14),
                        // Pasos guiados y fundamento somático unificados
                        _buildStepsTimeline(accentColor),
                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                ),

                // Controles táctiles 3D Storybook (misma geometría y relieve que el Santuario)
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
                  child: Row(
                    children: [
                      Expanded(
                        child: LevBounceTap(
                          useSelectionHaptic: true,
                          onTap: _togglePlayPause,
                          child: Container(
                            height: 52,
                            decoration: LevTheme.storybookPill(isDark, radius: 15),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  _isRunning ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                  size: 20,
                                  color: isDark ? LevTheme.levDarkText : LevTheme.levMatchaDark,
                                ),
                                const SizedBox(width: 7),
                                Text(
                                  _isRunning ? 'Pausar' : 'Continuar',
                                  style: TextStyle(
                                    fontFamily: 'Quicksand',
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: isDark ? LevTheme.levDarkText : LevTheme.levTextDark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: LevBounceTap(
                          useSelectionHaptic: true,
                          onTap: _onFinish,
                          child: Container(
                            height: 52,
                            decoration: LevTheme.storybookPill(
                              isDark,
                              color: isDark ? LevTheme.levMatchaNight : LevTheme.levMatchaDark,
                              borderColor: isDark ? LevTheme.levMatchaNight : const Color(0xFF42613A),
                              ledgeColor: isDark ? const Color(0xFF0A120F) : const Color(0xFF3E5B37),
                              radius: 15,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.check_rounded,
                                  size: 20,
                                  color: isDark ? LevTheme.levDarkBg : Colors.white,
                                ),
                                const SizedBox(width: 7),
                                Text(
                                  'Completar',
                                  style: TextStyle(
                                    fontFamily: 'Quicksand',
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: isDark ? LevTheme.levDarkBg : Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 650),
      switchInCurve: Curves.easeInOutCubic,
      switchOutCurve: Curves.easeInOutCubic,
      child: currentView,
    );
  }

  Widget _buildEyesClosedView() {
    return Scaffold(
      backgroundColor: const Color(0xFF0A1310),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: Colors.white70),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Colors.white70),
            onPressed: _resetTimer,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              SizedBox(
                width: 140,
                height: 140,
                child: AnimatedBuilder(
                  animation: _levController,
                  builder: (context, _) => CustomPaint(
                    painter: LivingSeedSpiritPainter(
                      animationValue: _levController.value,
                      emotion: LevEmotion.peaceful,
                      isPetting: false,
                      sizeScale: 0.75,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Ojos Cerrados',
                style: TextStyle(fontFamily: 'Quicksand', 
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Deja tu teléfono a un lado y respira.\nLev te avisará con una campanilla en cada cambio de paso.',
                textAlign: TextAlign.center,
                style: TextStyle(fontFamily: 'PlusJakartaSans', 
                  fontSize: 13,
                  height: 1.45,
                  color: Colors.white70,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                '$_remainingSeconds s',
                style: TextStyle(fontFamily: 'Quicksand', 
                  fontSize: 38,
                  fontWeight: FontWeight.w700,
                  color: LevTheme.levMatchaLight,
                ),
              ),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        HapticsHelper.light();
                        setState(() => _eyesClosedMode = false);
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white70,
                        side: const BorderSide(color: Colors.white24),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      ),
                      icon: const Icon(Icons.visibility_outlined, size: 18),
                      label: Text(
                        'Ver pantalla',
                        style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 12.5, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _onFinish,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: LevTheme.levMatcha,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      ),
                      icon: const Icon(Icons.check_rounded, size: 18),
                      label: Text(
                        'Completar',
                        style: TextStyle(fontFamily: 'Quicksand', fontSize: 13, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCompanionVisual() {
    final sanctuary = ref.watch(sanctuaryProvider);

    if (widget.habit.interactionType == HabitInteractionType.breathGuided) {
      final id = widget.habit.id;
      final title = widget.habit.title.toLowerCase();

      BreathPattern pattern = BreathPattern.standardCalm;
      if (id == 'anx_01' || id == 'anx_06' || title.contains('suspiro')) {
        pattern = BreathPattern.physiologicalSigh;
      } else if (id == 'anx_08' || title.contains('caja') || title.contains('box') || title.contains('cuadrada')) {
        pattern = BreathPattern.boxBreathing;
      } else if (id == 'anx_04' || title.contains('4-7-8') || title.contains('fruncidos')) {
        pattern = BreathPattern.fourSevenEight;
      } else if (title.contains('coherencia') || title.contains('corazón')) {
        pattern = BreathPattern.coherent;
      }

      return BreathGuideWidget(
        pattern: pattern,
      );
    }

    return SizedBox(
      height: 155,
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox(
            width: 155,
            height: 155,
            child: AnimatedBuilder(
              animation: _levController,
              builder: (context, _) => CustomPaint(
                painter: LivingSeedSpiritPainter(
                  animationValue: _levController.value,
                  emotion: LevEmotion.peaceful,
                  isPetting: false,
                  growthStage: sanctuary.growthStage,
                  activeAccessory: sanctuary.activeAccessory,
                  sizeScale: 0.72,
                  taskAction: widget.habit.taskAction,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Tarjeta serena de enfoque en UN SOLO PASO a la vez (cero sobrecarga cognitiva).
  /// El fundamento somático y la lista completa quedan ocultos bajo un toggle discreto.
  Widget _buildStepsTimeline(Color rawAccent) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = isDark ? LevTheme.levMatchaNight : rawAccent;
    final steps = widget.habit.steps;

    if (steps.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
        decoration: LevTheme.storybookCard(isDark, radius: 18),
        child: Text(
          widget.habit.levIntro,
          textAlign: TextAlign.center,
          style: TextStyle(fontFamily: 'PlusJakartaSans', 
            fontSize: 15,
            color: isDark ? LevTheme.levDarkText : LevTheme.levTextDark,
            height: 1.5,
          ),
        ),
      );
    }

    final safeIndex = _currentStepIndex.clamp(0, steps.length - 1);
    final currentText = steps[safeIndex];

    return Column(
      children: [
        // Tarjeta principal: SOLO el paso actual, en estilo Storybook 3D
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
          decoration: LevTheme.storybookCard(isDark, radius: 18),
          child: Column(
            children: [
              // Cabecera discreta: Pasos Guiados + indicador de paso
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Pasos Guiados',
                    style: TextStyle(fontFamily: 'Quicksand', 
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: isDark ? LevTheme.levDarkTextMuted : LevTheme.levTextMuted,
                    ),
                  ),
                  Text(
                    _isCompleted ? '¡Completado!' : 'Paso ${safeIndex + 1} de ${steps.length}',
                    style: TextStyle(fontFamily: 'Quicksand', 
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: accentColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Indicador minimalista de paso con puntos
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(steps.length, (i) {
                  final isCurrent = i == safeIndex;
                  final isDone = i < safeIndex;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 280),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: isCurrent ? 22 : 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: isCurrent
                          ? accentColor
                          : (isDone
                              ? accentColor.withValues(alpha: 0.45)
                              : (isDark
                                  ? LevTheme.levDarkSurfaceVariant
                                  : LevTheme.levMatchaLight)),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 14),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 360),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.10),
                      end: Offset.zero,
                    ).animate(anim),
                    child: child,
                  ),
                ),
                child: Text(
                  currentText,
                  key: ValueKey<int>(safeIndex),
                  textAlign: TextAlign.center,
                  style: TextStyle(fontFamily: 'PlusJakartaSans', 
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: isDark ? LevTheme.levDarkText : LevTheme.levTextDark,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),

        // Toggle discreto opcional para ver el fundamento o el resto de pasos sin saturar
        if (widget.habit.psychologicalBasis.isNotEmpty || steps.length > 1) ...[
          const SizedBox(height: 10),
          LevBounceTap(
            useSelectionHaptic: true,
            pressedScale: 0.96,
            onTap: () => setState(() => _showDetails = !_showDetails),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _showDetails ? Icons.expand_less_rounded : Icons.info_outline_rounded,
                    size: 15,
                    color: isDark ? LevTheme.levDarkTextMuted : LevTheme.levTextMuted,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _showDetails ? 'Ocultar detalles' : '¿Por qué funciona?',
                    style: TextStyle(fontFamily: 'PlusJakartaSans', 
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isDark ? LevTheme.levDarkTextMuted : LevTheme.levTextMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 280),
            crossFadeState: _showDetails ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            firstChild: const SizedBox.shrink(),
            secondChild: Container(
              width: double.infinity,
              margin: const EdgeInsets.only(top: 6),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? LevTheme.levDarkSurfaceVariant : const Color(0xFFF6F4EF),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isDark ? LevTheme.levDarkBorder : LevTheme.levBorder,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (widget.habit.psychologicalBasis.isNotEmpty)
                    Text(
                      widget.habit.psychologicalBasis,
                      style: TextStyle(fontFamily: 'PlusJakartaSans', 
                        fontSize: 12.5,
                        height: 1.45,
                        color: isDark ? LevTheme.levDarkText : LevTheme.levTextDark,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
