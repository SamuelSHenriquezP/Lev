import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/lev_theme.dart';
import '../../../../core/utils/haptics_helper.dart';

enum BreathPhase {
  inhale,
  hold,
  exhale,
}

class BreathingCircle extends StatefulWidget {
  final int totalSeconds;
  final bool isPhysiologicalSigh;

  const BreathingCircle({
    super.key,
    required this.totalSeconds,
    this.isPhysiologicalSigh = false,
  });

  @override
  State<BreathingCircle> createState() => _BreathingCircleState();
}

class _BreathingCircleState extends State<BreathingCircle>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  BreathPhase _currentPhase = BreathPhase.inhale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..addListener(_onAnimationTick);

    _controller.repeat();
  }

  void _onAnimationTick() {
    final value = _controller.value;
    BreathPhase newPhase;

    if (widget.isPhysiologicalSigh) {
      if (value < 0.25) {
        newPhase = BreathPhase.inhale;
      } else if (value < 0.375) {
        newPhase = BreathPhase.hold;
      } else {
        newPhase = BreathPhase.exhale;
      }
    } else {
      if (value < 0.5) {
        newPhase = BreathPhase.inhale;
      } else {
        newPhase = BreathPhase.exhale;
      }
    }

    if (newPhase != _currentPhase) {
      setState(() => _currentPhase = newPhase);
      HapticsHelper.selection();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String get _phaseLabel {
    switch (_currentPhase) {
      case BreathPhase.inhale:
        return 'Inhala profundo…';
      case BreathPhase.hold:
        return widget.isPhysiologicalSigh ? 'Un sorbo extra de aire…' : 'Sostén con calma…';
      case BreathPhase.exhale:
        return 'Exhala suave y largo…';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final val = _controller.value;
        final double expansion; // 0.0 (vacío) a 1.0 (lleno)
        if (widget.isPhysiologicalSigh) {
          if (val < 0.25) {
            expansion = Curves.easeInOutSine.transform(val / 0.25) * 0.72;
          } else if (val < 0.375) {
            expansion = 0.72 + Curves.easeOutSine.transform((val - 0.25) / 0.125) * 0.28;
          } else {
            expansion = 1.0 - Curves.easeInOutSine.transform((val - 0.375) / 0.625);
          }
        } else {
          expansion = (sin(val * 2 * pi - pi / 2) + 1.0) * 0.5;
        }

        final scale = 0.72 + expansion * 0.38;
        final primaryColor = Color.lerp(
          LevTheme.levSky,
          LevTheme.levMatcha,
          expansion,
        )!;
        final accentColor = _currentPhase == BreathPhase.hold
            ? LevTheme.levPeach
            : Color.lerp(const Color(0xFF80CBC4), LevTheme.levMatchaLight, expansion)!;

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 210,
              height: 210,
              child: CustomPaint(
                painter: _BotanicalBreathPainter(
                  cycle: val * 2 * pi,
                  expansion: expansion,
                  primaryColor: primaryColor,
                  accentColor: accentColor,
                  isDark: isDark,
                ),
                child: Center(
                  child: Transform.scale(
                    scale: 0.88 + expansion * 0.20,
                    child: Icon(
                      Icons.spa_rounded,
                      size: 36,
                      color: Colors.white.withValues(alpha: 0.94),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 350),
              child: Text(
                _phaseLabel,
                key: ValueKey(_phaseLabel),
                style: GoogleFonts.quicksand(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: isDark ? LevTheme.levDarkText : LevTheme.levTextDark,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Sigue el pulso suave · ${(scale * 100).round() > 95 ? "lleno" : "suelta"}',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                color: isDark ? LevTheme.levDarkTextMuted : LevTheme.levTextMuted,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _BotanicalBreathPainter extends CustomPainter {
  final double cycle;
  final double expansion;
  final Color primaryColor;
  final Color accentColor;
  final bool isDark;

  _BotanicalBreathPainter({
    required this.cycle,
    required this.expansion,
    required this.primaryColor,
    required this.accentColor,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final baseR = 46.0 + expansion * 34.0;

    // 1. Halo atmosférico suave
    final haloPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          primaryColor.withValues(alpha: isDark ? 0.28 : 0.22),
          primaryColor.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: baseR * 1.45));
    canvas.drawCircle(center, baseR * 1.45, haloPaint);

    // 2. Flor de 6 pétalos translúcidos que se abren y giran suavemente al respirar
    final petalSpread = 8.0 + expansion * 20.0;
    final petalRadius = 26.0 + expansion * 18.0;
    final petalPaint = Paint()
      ..color = accentColor.withValues(alpha: isDark ? 0.22 : 0.30)
      ..style = PaintingStyle.fill;

    for (int i = 0; i < 6; i++) {
      final angle = (i * pi / 3.0) + sin(cycle) * 0.16;
      final px = center.dx + cos(angle) * petalSpread;
      final py = center.dy + sin(angle) * petalSpread;
      canvas.drawCircle(Offset(px, py), petalRadius, petalPaint);
    }

    // 3. Núcleo somático principal con gradiente luminoso
    final coreRect = Rect.fromCircle(center: center, radius: baseR * 0.78);
    final corePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [accentColor, primaryColor],
      ).createShader(coreRect);
    canvas.drawCircle(center, baseR * 0.78, corePaint);

    // 4. Borde cristalino interior
    canvas.drawCircle(
      center,
      baseR * 0.78,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = Colors.white.withValues(alpha: 0.48),
    );
  }

  @override
  bool shouldRepaint(covariant _BotanicalBreathPainter oldDelegate) => true;
}
