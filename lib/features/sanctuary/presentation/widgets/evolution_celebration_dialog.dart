import 'dart:math';
import 'package:flutter/material.dart';
import 'package:lev/core/theme/lev_theme.dart';
import 'package:lev/core/utils/haptics_helper.dart';
import 'package:lev/core/widgets/lev_motion.dart';
import 'package:lev/features/sanctuary/domain/sanctuary_state.dart';
import 'living_seed_spirit_painter.dart';

/// Modal cinemático de celebración cuando Lev alcanza una nueva etapa evolutiva.
/// Incluye una coreografía en 3 actos:
///   1. Anticipación con la etapa anterior reuniendo luz dorada.
///   2. Destello botánico con rayos radiales y ondas concéntricas en el cambio de forma.
///   3. Despliegue elástico de la nueva etapa + barra de hitos y entrada escalonada.
class EvolutionCelebrationDialog extends StatefulWidget {
  final LevGrowthStage stage;
  final VoidCallback onDismiss;
  final double? initialRevealProgress;

  const EvolutionCelebrationDialog({
    super.key,
    required this.stage,
    required this.onDismiss,
    this.initialRevealProgress,
  });

  static Future<void> show(
    BuildContext context, {
    required LevGrowthStage stage,
    required VoidCallback onDismiss,
  }) {
    return showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'EvolutionCelebration',
      barrierColor: Colors.black.withValues(alpha: 0.72),
      transitionDuration: const Duration(milliseconds: 500),
      pageBuilder: (context, anim1, anim2) {
        return EvolutionCelebrationDialog(
          stage: stage,
          onDismiss: () {
            Navigator.of(context).pop();
            onDismiss();
          },
        );
      },
      transitionBuilder: (context, anim1, anim2, child) {
        final scaleCurve = CurvedAnimation(parent: anim1, curve: Curves.easeOutCubic);
        return ScaleTransition(
          scale: Tween<double>(begin: 0.90, end: 1.0).animate(scaleCurve),
          child: FadeTransition(opacity: anim1, child: child),
        );
      },
    );
  }

  @override
  State<EvolutionCelebrationDialog> createState() => _EvolutionCelebrationDialogState();
}

class _EvolutionCelebrationDialogState extends State<EvolutionCelebrationDialog>
    with TickerProviderStateMixin {
  late final AnimationController _ambientController;
  late final AnimationController _revealController;
  bool _hasSwapped = false;

  LevGrowthStage get _previousStage => widget.stage.index > 0
      ? LevGrowthStage.values[widget.stage.index - 1]
      : widget.stage;

  @override
  void initState() {
    super.initState();
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    )..repeat();

    _revealController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1850),
    );

    if (widget.initialRevealProgress != null) {
      _revealController.value = widget.initialRevealProgress!.clamp(0.0, 1.0);
      _hasSwapped = _revealController.value >= 0.35;
    } else {
      _revealController.addListener(_onRevealTick);
      _revealController.forward();
    }
  }

  void _onRevealTick() {
    if (!_hasSwapped && _revealController.value >= 0.35) {
      _hasSwapped = true;
      HapticsHelper.heavy();
    }
  }

  @override
  void dispose() {
    _revealController.removeListener(_onRevealTick);
    _revealController.dispose();
    _ambientController.dispose();
    super.dispose();
  }

  String _getStageName(LevGrowthStage stage) {
    switch (stage) {
      case LevGrowthStage.seed:
        return 'Semilla';
      case LevGrowthStage.germinating:
        return 'Germinando';
      case LevGrowthStage.sprout:
        return 'Brote';
      case LevGrowthStage.bud:
        return 'Capullo';
      case LevGrowthStage.lev:
        return 'Lev';
      case LevGrowthStage.forestSpirit:
        return 'Espíritu del Bosque';
    }
  }

  String _getStageDescription(LevGrowthStage stage) {
    switch (stage) {
      case LevGrowthStage.seed:
        return 'En la quietud de la tierra descansa la promesa de toda la vida.';
      case LevGrowthStage.germinating:
        return 'Tus primeras pausas han abierto la semilla. Dos hojitas tiernas buscan la luz.';
      case LevGrowthStage.sprout:
        return 'Lev despierta con una sonrisa serena. Tus momentos de calma le dan fuerza.';
      case LevGrowthStage.bud:
        return 'Un capullo lleno de luz con su antena dorada. Tu autocuidado está floreciendo.';
      case LevGrowthStage.lev:
        return 'Lev despliega sus alas verdes y su luz plena. Tu constancia ha creado armonía.';
      case LevGrowthStage.forestSpirit:
        return 'La cúspide de la maduración botánica. Eres calma viva, guardián y florecimiento eterno.';
    }
  }

  double _stagger(double value, double start, double end) {
    if (value <= start) return 0.0;
    if (value >= end) return 1.0;
    return Curves.easeOutCubic.transform((value - start) / (end - start));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final stageName = _getStageName(widget.stage);
    final stageDesc = _getStageDescription(widget.stage);
    final dialogWidth = min(MediaQuery.of(context).size.width * 0.88, 372.0);

    return Center(
      child: Material(
        color: Colors.transparent,
        child: AnimatedBuilder(
          animation: Listenable.merge([_ambientController, _revealController]),
          builder: (context, _) {
            final reveal = _revealController.value;
            final ambient = _ambientController.value;
            final pulse = sin(ambient * 2 * pi);

            // Cambio de etapa en el punto 0.35 del arco de metamorfosis
            final isRevealed = reveal >= 0.35;
            final shownStage = isRevealed ? widget.stage : _previousStage;
            final evoProgress = reveal < 0.82 ? (reveal / 0.82).clamp(0.0, 1.0) : 0.0;

            final textFade = _stagger(reveal, 0.36, 0.68);
            final milestoneFade = _stagger(reveal, 0.48, 0.78);
            final ctaFade = _stagger(reveal, 0.58, 0.88);
            final rayIntensity = isRevealed
                ? (0.45 + 0.55 * (1.0 - _stagger(reveal, 0.35, 0.90)))
                : (0.15 + 0.35 * (reveal / 0.35));

            return Container(
              width: dialogWidth,
              padding: const EdgeInsets.fromLTRB(24, 26, 24, 24),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF14211D) : const Color(0xFFFFFDF8),
                borderRadius: BorderRadius.circular(32),
                border: Border.all(
                  color: isDark ? LevTheme.levMatchaNight.withValues(alpha: 0.45) : const Color(0xFFBDD4B5),
                  width: 2.2,
                ),
                boxShadow: isDark
                    ? LevTheme.darkTactileShadow
                    : [
                        const BoxShadow(
                          color: Color(0xFFBDD4B5),
                          blurRadius: 0,
                          offset: Offset(0, 6),
                        ),
                        BoxShadow(
                          color: LevTheme.levMatcha.withValues(alpha: 0.24),
                          blurRadius: 36,
                          offset: const Offset(0, 14),
                        ),
                      ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Badge superior
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: isDark
                          ? LevTheme.levMatcha.withValues(alpha: 0.20)
                          : LevTheme.levMatchaLight,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: LevTheme.levMatcha.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.auto_awesome_rounded,
                          size: 14,
                          color: isDark ? const Color(0xFFB5DFB8) : LevTheme.levMatchaDark,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'NUEVA ETAPA · ${widget.stage.index + 1}/${LevGrowthStage.values.length}',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontFamily: 'Quicksand', 
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.7,
                              color: isDark ? const Color(0xFFD5F0D7) : LevTheme.levMatchaDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Escenario central de metamorfosis con rayos solares botánicos
                  SizedBox(
                    width: 224,
                    height: 224,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Rayos radiales rotando suavemente (bucle 100% continuo)
                        CustomPaint(
                          size: const Size(224, 224),
                          painter: _EvolutionSunburstPainter(
                            animationValue: ambient,
                            intensity: rayIntensity,
                            isDark: isDark,
                          ),
                        ),

                        // Halo respiratorio
                        Container(
                          width: 186 + pulse * 10,
                          height: 186 + pulse * 10,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                const Color(0xFFFFE57F).withValues(
                                  alpha: (0.24 + pulse * 0.05) * rayIntensity,
                                ),
                                LevTheme.levMatcha.withValues(alpha: 0.0),
                              ],
                            ),
                          ),
                        ),

                        // Medallón botánico
                        Container(
                          width: 164,
                          height: 164,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isDark ? const Color(0xFF1B2E28) : LevTheme.levCream,
                            border: Border.all(
                              color: LevTheme.levMatcha.withValues(alpha: 0.32),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: LevTheme.levMatcha.withValues(alpha: 0.14),
                                blurRadius: 20,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                        ),

                        // Lev con coreografía de metamorfosis completa (overflow permitido para pétalos)
                        SizedBox(
                          width: 210,
                          height: 210,
                          child: CustomPaint(
                            size: const Size(210, 210),
                            painter: LivingSeedSpiritPainter(
                              animationValue: ambient,
                              emotion: isRevealed ? LevEmotion.celebrating : LevEmotion.peaceful,
                              isPetting: false,
                              growthStage: shownStage,
                              sizeScale: 0.86,
                              evolutionProgress: evoProgress,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Título y descripción con entrada escalonada suave
                  Opacity(
                    opacity: textFade,
                    child: Transform.translate(
                      offset: Offset(0, (1.0 - textFade) * 12),
                      child: Column(
                        children: [
                          Text(
                            stageName,
                            textAlign: TextAlign.center,
                            style: TextStyle(fontFamily: 'Quicksand', 
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              color: isDark ? Colors.white : LevTheme.levTextDark,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: Text(
                              stageDesc,
                              textAlign: TextAlign.center,
                              style: TextStyle(fontFamily: 'PlusJakartaSans', 
                                fontSize: 13.5,
                                height: 1.48,
                                color: isDark ? Colors.white70 : LevTheme.levTextMuted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Indicador de progreso de las 6 etapas botánicas
                  Opacity(
                    opacity: milestoneFade,
                    child: _buildStageMilestones(isDark),
                  ),
                  const SizedBox(height: 22),

                  // Botón CTA táctil con LevBounceTap
                  Opacity(
                    opacity: ctaFade,
                    child: Transform.translate(
                      offset: Offset(0, (1.0 - ctaFade) * 10),
                      child: LevBounceTap(
                        onTap: () {
                          HapticsHelper.medium();
                          widget.onDismiss();
                        },
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [LevTheme.levMatcha, LevTheme.levMatchaDark],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: LevTheme.levMatcha.withValues(alpha: 0.34),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.spa_rounded, size: 18, color: Colors.white),
                              const SizedBox(width: 8),
                              Text(
                                'Continuar Floreciendo',
                                style: TextStyle(fontFamily: 'Quicksand', 
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ],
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
    );
  }

  Widget _buildStageMilestones(bool isDark) {
    final currentIdx = widget.stage.index;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(LevGrowthStage.values.length, (i) {
        final isReached = i <= currentIdx;
        final isCurrent = i == currentIdx;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 420),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: isCurrent ? 26 : 9,
          height: 9,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(99),
            color: isCurrent
                ? LevTheme.levMatcha
                : isReached
                    ? LevTheme.levMatcha.withValues(alpha: 0.50)
                    : (isDark
                        ? Colors.white.withValues(alpha: 0.14)
                        : LevTheme.levMatcha.withValues(alpha: 0.16)),
          ),
        );
      }),
    );
  }
}

/// Rayos solares botánicos sutiles que rotan de forma continua C∞ detrás de Lev.
class _EvolutionSunburstPainter extends CustomPainter {
  final double animationValue;
  final double intensity;
  final bool isDark;

  const _EvolutionSunburstPainter({
    required this.animationValue,
    required this.intensity,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.width * 0.50;
    const rayCount = 12;
    final baseRotation = animationValue * 2.0 * pi;

    final rayPaint = Paint()..style = PaintingStyle.fill;

    for (int i = 0; i < rayCount; i++) {
      final angle = baseRotation + (i * 2.0 * pi / rayCount);
      final halfSpread = i.isEven ? 0.10 : 0.065;
      final rayLen = maxRadius * (i.isEven ? 1.0 : 0.84);

      final path = Path()
        ..moveTo(center.dx, center.dy)
        ..lineTo(
          center.dx + cos(angle - halfSpread) * rayLen,
          center.dy + sin(angle - halfSpread) * rayLen,
        )
        ..lineTo(
          center.dx + cos(angle + halfSpread) * rayLen,
          center.dy + sin(angle + halfSpread) * rayLen,
        )
        ..close();

      final alpha = ((isDark ? 0.16 : 0.22) * intensity * (i.isEven ? 1.0 : 0.65))
          .clamp(0.0, 0.35);

      rayPaint.shader = RadialGradient(
        colors: [
          const Color(0xFFFFE57F).withValues(alpha: alpha),
          LevTheme.levMatcha.withValues(alpha: alpha * 0.35),
          LevTheme.levMatcha.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: rayLen));

      canvas.drawPath(path, rayPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _EvolutionSunburstPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue ||
        oldDelegate.intensity != intensity ||
        oldDelegate.isDark != isDark;
  }
}
