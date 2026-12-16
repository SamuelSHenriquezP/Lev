import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lev/core/theme/lev_theme.dart';
import 'package:lev/core/utils/haptics_helper.dart';

class LightTrackerMinigame extends StatefulWidget {
  const LightTrackerMinigame({super.key});

  @override
  State<LightTrackerMinigame> createState() => _LightTrackerMinigameState();
}

class _LightTrackerMinigameState extends State<LightTrackerMinigame>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _isFollowing = false;
  bool _slowPace = false; // false = 6s Sereno, true = 8s Lento
  Size _canvasSize = const Size(360, 420);

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
  }

  void _togglePace() {
    HapticsHelper.selection();
    final currentProgress = _controller.value;
    setState(() => _slowPace = !_slowPace);
    _controller.duration = Duration(seconds: _slowPace ? 8 : 6);
    _controller.forward(from: currentProgress).whenComplete(() {
      if (mounted) _controller.repeat();
    });
  }

  void _checkTouch(Offset localPos) {
    if (_canvasSize.width <= 0 || _canvasSize.height <= 0) return;
    final orbPos = _LightOrbPainter.calculateOrbPosition(
      _controller.value,
      _canvasSize,
    );
    final dist = (localPos - orbPos).distance;
    if (dist < 64) {
      if (!_isFollowing) {
        HapticsHelper.light();
        setState(() => _isFollowing = true);
      }
    } else if (_isFollowing) {
      setState(() => _isFollowing = false);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Selector de ritmo respiratorio
              Flexible(
                child: GestureDetector(
                  onTap: _togglePace,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1D2E28) : Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: isDark ? Colors.white12 : LevTheme.levBorder,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.speed_rounded,
                          size: 14,
                          color: isDark ? const Color(0xFFB5DFB8) : LevTheme.levMatchaDark,
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            _slowPace ? 'Lento · 8s' : 'Sereno · 6s',
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.quicksand(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: isDark ? Colors.white : LevTheme.levTextDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              AnimatedOpacity(
                duration: const Duration(milliseconds: 240),
                opacity: _isFollowing ? 1.0 : 0.0,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: LevTheme.levMatchaLight,
                    borderRadius: LevTheme.pillRadius,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.auto_awesome_rounded, size: 13, color: LevTheme.levMatchaDark),
                      const SizedBox(width: 4),
                      Text(
                        'En sintonía',
                        style: GoogleFonts.quicksand(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: LevTheme.levMatchaDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  _canvasSize = Size(constraints.maxWidth, constraints.maxHeight);
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onPanDown: (details) => _checkTouch(details.localPosition),
                    onPanUpdate: (details) => _checkTouch(details.localPosition),
                    onPanEnd: (_) {
                      if (_isFollowing) setState(() => _isFollowing = false);
                    },
                    onPanCancel: () {
                      if (_isFollowing) setState(() => _isFollowing = false);
                    },
                    child: AnimatedBuilder(
                      animation: _controller,
                      builder: (context, _) {
                        final isInhale = _controller.value < 0.5;
                        return Stack(
                          children: [
                            Positioned.fill(
                              child: CustomPaint(
                                size: _canvasSize,
                                painter: _LightOrbPainter(
                                  progress: _controller.value,
                                  isFollowing: _isFollowing,
                                ),
                              ),
                            ),
                            Positioned(
                              left: 0,
                              right: 0,
                              bottom: 18,
                              child: Center(
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 500),
                                  child: Text(
                                    isInhale
                                        ? 'Inhala suave siguiendo la luz…'
                                        : 'Exhala largo soltando tensión…',
                                    key: ValueKey(isInhale),
                                    style: GoogleFonts.quicksand(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.3,
                                      color: const Color(0xFFFFF8E1).withValues(alpha: 0.72),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _LightOrbPainter extends CustomPainter {
  final double progress;
  final bool isFollowing;

  _LightOrbPainter({required this.progress, required this.isFollowing});

  static Offset calculateOrbPosition(double t, Size size) {
    final centerX = size.width * 0.5;
    final centerY = size.height * 0.47;
    final cycle = t * 2 * pi;

    // Curva de Lissajous armónica C∞ (infinito bilateral EMDR)
    final x = centerX + sin(cycle) * (size.width * 0.36);
    final y = centerY + sin(cycle * 2) * (size.height * 0.25);
    return Offset(x, y);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final cycle = progress * 2 * pi;

    // 1. Fondo bosque nocturno profundo con suave aura central
    final bgPaint = Paint()
      ..shader = const RadialGradient(
        center: Alignment(0, -0.08),
        radius: 1.05,
        colors: [
          Color(0xFF213A32),
          Color(0xFF14241F),
          Color(0xFF0E1916),
        ],
        stops: [0.0, 0.58, 1.0],
      ).createShader(rect);
    canvas.drawRect(rect, bgPaint);

    // 2. Luciérnagas ambientales de fondo (bucle 100% continuo)
    final ambientPaint = Paint()..style = PaintingStyle.fill;
    for (int i = 0; i < 10; i++) {
      final bx = ((i * 37 + 13) % 86 + 7) / 100.0 * size.width;
      final by = ((i * 53 + 17) % 78 + 8) / 100.0 * size.height;
      final driftX = sin(cycle + i * 1.1) * 10.0;
      final driftY = cos(cycle + i * 0.9) * 8.0;
      final twinkle = (sin(cycle * (1 + (i % 2)) + i * 1.7) + 1.0) * 0.5;
      ambientPaint.color = const Color(0xFFFFE57F).withValues(alpha: 0.12 + twinkle * 0.32);
      canvas.drawCircle(Offset(bx + driftX, by + driftY), 1.4 + twinkle * 1.4, ambientPaint);
    }

    // 3. Trazo guía del infinito muy sutil
    final path = Path();
    for (double i = 0; i <= 1.0; i += 0.015) {
      final p = calculateOrbPosition(i, size);
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    path.close();
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFFFFE082).withValues(alpha: 0.13)
        ..strokeWidth = 2.0
        ..style = PaintingStyle.stroke,
    );

    // 4. Estela luminosa de cometa (18 partículas siguiendo la órbita)
    final tailPaint = Paint()..style = PaintingStyle.fill;
    for (int i = 18; i >= 1; i--) {
      final trailT = (progress - i * 0.0085 + 1.0) % 1.0;
      final pt = calculateOrbPosition(trailT, size);
      final frac = 1.0 - (i / 18.0);
      final alpha = (frac * frac * (isFollowing ? 0.62 : 0.38)).clamp(0.0, 0.7);
      tailPaint.color = Color.lerp(
        const Color(0xFF80E2BF),
        const Color(0xFFFFE082),
        frac,
      )!
          .withValues(alpha: alpha);
      canvas.drawCircle(pt, 2.0 + frac * (isFollowing ? 6.5 : 4.5), tailPaint);
    }

    final orbPos = calculateOrbPosition(progress, size);

    // 5. Halo áurico expansivo + anillo de sintonía
    final pulse = sin(cycle * 2.0) * 4.0;
    final haloRadius = (isFollowing ? 62.0 : 42.0) + pulse;
    final haloPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFFFF5C0).withValues(alpha: isFollowing ? 0.78 : 0.48),
          const Color(0xFFFFD166).withValues(alpha: isFollowing ? 0.36 : 0.18),
          const Color(0xFF80E2BF).withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.45, 1.0],
      ).createShader(Rect.fromCircle(center: orbPos, radius: haloRadius));
    canvas.drawCircle(orbPos, haloRadius, haloPaint);

    if (isFollowing) {
      final syncRing = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..color = const Color(0xFFFFE57F).withValues(alpha: 0.55);
      canvas.drawCircle(orbPos, 24.0 + pulse * 0.6, syncRing);
    }

    // 6. Núcleo de la luciérnaga
    canvas.drawCircle(orbPos, isFollowing ? 10.5 : 8.5, Paint()..color = const Color(0xFFFFFDE7));
  }

  @override
  bool shouldRepaint(covariant _LightOrbPainter oldDelegate) => true;
}
