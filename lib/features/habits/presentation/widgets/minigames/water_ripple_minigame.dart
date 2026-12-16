import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lev/core/theme/lev_theme.dart';
import 'package:lev/core/utils/haptics_helper.dart';

class WaterRippleMinigame extends StatefulWidget {
  const WaterRippleMinigame({super.key});

  @override
  State<WaterRippleMinigame> createState() => _WaterRippleMinigameState();
}

class _WaterRipple {
  final Offset center;
  double radius = 0.0;
  final double maxRadius;
  double alpha = 0.85;
  final double speed;
  final Color color;

  _WaterRipple({
    required this.center,
    required this.maxRadius,
    required this.speed,
    required this.color,
  });
}

class _WaterRippleMinigameState extends State<WaterRippleMinigame>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  final List<_WaterRipple> _ripples = [];
  final Random _rnd = Random();
  int _dropsCount = 0;
  bool _isRainActive = false;
  int _rainTick = 0;
  Offset? _lastDragPoint;
  Size _canvasSize = const Size(360, 420);

  final List<Color> _rippleColors = [
    const Color(0xFF90CAF9),
    const Color(0xFF80DEEA),
    const Color(0xFF80CBC4),
    const Color(0xFFB2DFDB),
    const Color(0xFFE0F7FA),
  ];

  @override
  void initState() {
    super.initState();
    // Ciclo lento de 12s para nado sereno de peces koi y reflejos C∞
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )
      ..addListener(_tick)
      ..repeat();
  }

  void _tick() {
    for (int i = _ripples.length - 1; i >= 0; i--) {
      final r = _ripples[i];
      r.radius += r.speed;
      final t = (r.radius / r.maxRadius).clamp(0.0, 1.0);
      r.alpha = (1.0 - Curves.easeOutQuad.transform(t)).clamp(0.0, 1.0) * 0.88;
      if (r.radius >= r.maxRadius) {
        _ripples.removeAt(i);
      }
    }

    if (_isRainActive && _canvasSize.width > 80 && _canvasSize.height > 80) {
      _rainTick++;
      if (_rainTick % 24 == 0) {
        final x = 36.0 + _rnd.nextDouble() * (_canvasSize.width - 72.0);
        final y = 36.0 + _rnd.nextDouble() * (_canvasSize.height - 72.0);
        _spawnRipple(Offset(x, y), isRain: true);
      }
    }

    if (mounted) setState(() {});
  }

  void _spawnRipple(Offset point, {bool isRain = false}) {
    if (!isRain) {
      HapticsHelper.selection();
    }
    _dropsCount++;
    final color = _rippleColors[_rnd.nextInt(_rippleColors.length)];
    _ripples.add(
      _WaterRipple(
        center: point,
        maxRadius: 115.0 + _rnd.nextDouble() * 55.0,
        speed: 1.7 + _rnd.nextDouble() * 0.9,
        color: color,
      ),
    );
    if (_ripples.length > 26) {
      _ripples.removeRange(0, _ripples.length - 26);
    }
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (_lastDragPoint == null || (details.localPosition - _lastDragPoint!).distance > 36) {
      _lastDragPoint = details.localPosition;
      _spawnRipple(details.localPosition);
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
              Expanded(
                child: Text(
                  'Gotas de calma: $_dropsCount',
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.quicksand(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: isDark ? const Color(0xFFB5DFB8) : LevTheme.levMatchaDark,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: () {
                  HapticsHelper.light();
                  setState(() => _isRainActive = !_isRainActive);
                },
                icon: Icon(
                  _isRainActive ? Icons.pause_circle_rounded : Icons.grain_rounded,
                  size: 16,
                  color: _isRainActive
                      ? (isDark ? const Color(0xFFB5DFB8) : LevTheme.levMatchaDark)
                      : (isDark ? Colors.white60 : LevTheme.levTextMuted),
                ),
                label: Text(
                  _isRainActive ? 'Pausar lluvia' : 'Lluvia serena',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _isRainActive
                        ? (isDark ? const Color(0xFFB5DFB8) : LevTheme.levMatchaDark)
                        : (isDark ? Colors.white60 : LevTheme.levTextMuted),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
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
                    onTapDown: (details) {
                      _lastDragPoint = details.localPosition;
                      _spawnRipple(details.localPosition);
                    },
                    onPanUpdate: _onPanUpdate,
                    onPanEnd: (_) => _lastDragPoint = null,
                    child: CustomPaint(
                      size: _canvasSize,
                      painter: _WaterRipplePainter(
                        ripples: List.from(_ripples),
                        timeProgress: _controller.value,
                      ),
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

class _WaterRipplePainter extends CustomPainter {
  final List<_WaterRipple> ripples;
  final double timeProgress;

  _WaterRipplePainter({required this.ripples, required this.timeProgress});

  @override
  void paint(Canvas canvas, Size size) {
    final cycle = timeProgress * 2 * pi;

    // 1. Gradiente profundo del estanque botánico
    final bgPaint = Paint()
      ..shader = const RadialGradient(
        center: Alignment(0.0, -0.15),
        radius: 1.15,
        colors: [
          Color(0xFF1E3F39),
          Color(0xFF132C28),
          Color(0xFF0C1E1B),
        ],
        stops: [0.0, 0.55, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    // 2. Reflejos suaves de luz lunar sobre el agua (bucle C∞)
    final shimmerPaint = Paint()
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18);
    for (int i = 0; i < 4; i++) {
      final sx = size.width * (0.22 + i * 0.20) + sin(cycle + i * 1.4) * 14.0;
      final sy = size.height * (0.22 + (i % 2) * 0.36) + cos(cycle + i * 1.1) * 10.0;
      shimmerPaint.color = const Color(0xFF80CBC4).withValues(alpha: 0.055 + sin(cycle * 2 + i) * 0.02);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(sx, sy), width: 90, height: 34),
        shimmerPaint,
      );
    }

    // 3. Dos peces koi serenos nadando bajo la superficie
    _drawKoiFish(
      canvas,
      size,
      cycle: cycle,
      center: Offset(size.width * 0.50, size.height * 0.52),
      rx: size.width * 0.30,
      ry: size.height * 0.22,
      phaseOffset: 0.0,
      bodyColor: const Color(0xFFF4A28C),
      accentColor: const Color(0xFFFFE0B2),
      scale: 1.0,
    );
    _drawKoiFish(
      canvas,
      size,
      cycle: -cycle,
      center: Offset(size.width * 0.48, size.height * 0.56),
      rx: size.width * 0.22,
      ry: size.height * 0.16,
      phaseOffset: pi * 0.85,
      bodyColor: const Color(0xFFFFE5B4),
      accentColor: const Color(0xFFE58C76),
      scale: 0.82,
    );

    // 4. Ondas concéntricas orgánicas (triple aro + brillo especular)
    for (final r in ripples) {
      if (r.radius <= 0) continue;

      final mainWidth = (2.6 * (1.0 - (r.radius / r.maxRadius) * 0.55)).clamp(0.7, 2.6);
      canvas.drawCircle(
        r.center,
        r.radius,
        Paint()
          ..color = r.color.withValues(alpha: r.alpha)
          ..strokeWidth = mainWidth
          ..style = PaintingStyle.stroke,
      );

      if (r.radius > 14) {
        canvas.drawCircle(
          r.center,
          r.radius * 0.72,
          Paint()
            ..color = Colors.white.withValues(alpha: r.alpha * 0.45)
            ..strokeWidth = 1.2
            ..style = PaintingStyle.stroke,
        );
      }

      if (r.radius > 28) {
        canvas.drawCircle(
          r.center,
          r.radius * 0.46,
          Paint()
            ..color = r.color.withValues(alpha: r.alpha * 0.30)
            ..strokeWidth = 0.9
            ..style = PaintingStyle.stroke,
        );
      }

      if (r.radius < 24) {
        final flashAlpha = (1.0 - (r.radius / 24)).clamp(0.0, 1.0) * 0.85;
        canvas.drawCircle(
          r.center,
          3.8,
          Paint()..color = Colors.white.withValues(alpha: flashAlpha),
        );
      }
    }

    // 5. Hojas de loto flotantes y flor rosada por encima del agua
    _drawLilyPad(canvas, Offset(size.width * 0.22, size.height * 0.28), 36, 0.4, 0, cycle);
    _drawLilyPad(canvas, Offset(size.width * 0.78, size.height * 0.40), 42, -0.6, 1, cycle);
    _drawLilyPad(canvas, Offset(size.width * 0.34, size.height * 0.78), 32, 1.2, 2, cycle);
    _drawLotusFlower(canvas, Offset(size.width * 0.78, size.height * 0.38), cycle);

    // 6. Pétalos botánicos flotando suavemente
    final petalPaint = Paint()..color = const Color(0xFFF8BBD0).withValues(alpha: 0.65);
    for (int i = 0; i < 4; i++) {
      final px = size.width * (0.18 + i * 0.21) + sin(cycle + i * 1.8) * 16.0;
      final py = size.height * (0.62 - (i % 2) * 0.38) + cos(cycle + i * 1.3) * 10.0;
      canvas.save();
      canvas.translate(px, py);
      canvas.rotate(sin(cycle + i) * 0.6 + i);
      canvas.drawOval(const Rect.fromLTWH(-4.5, -2.5, 9, 5), petalPaint);
      canvas.restore();
    }
  }

  void _drawKoiFish(
    Canvas canvas,
    Size size, {
    required double cycle,
    required Offset center,
    required double rx,
    required double ry,
    required double phaseOffset,
    required Color bodyColor,
    required Color accentColor,
    required double scale,
  }) {
    final theta = cycle + phaseOffset;
    final x = center.dx + cos(theta) * rx;
    final y = center.dy + sin(theta) * ry;
    // Tangente exacta de la elipse para orientar la cabeza del koi
    final dx = -sin(theta) * rx * (cycle >= 0 ? 1.0 : -1.0);
    final dy = cos(theta) * ry * (cycle >= 0 ? 1.0 : -1.0);
    final heading = atan2(dy, dx);
    final tailWag = sin(cycle * 6.0 + phaseOffset) * 0.28;

    canvas.save();
    canvas.translate(x, y);
    canvas.rotate(heading);
    canvas.scale(scale, scale);

    // Sombra sumergida
    canvas.drawOval(
      const Rect.fromLTWH(-18, -3, 34, 12),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.20)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );

    // Aletas laterales translúcidas
    final finPaint = Paint()..color = bodyColor.withValues(alpha: 0.32);
    canvas.save();
    canvas.rotate(0.45 + tailWag * 0.3);
    canvas.drawOval(const Rect.fromLTWH(-4, 3, 12, 6), finPaint);
    canvas.restore();
    canvas.save();
    canvas.rotate(-0.45 - tailWag * 0.3);
    canvas.drawOval(const Rect.fromLTWH(-4, -9, 12, 6), finPaint);
    canvas.restore();

    // Cola ondulante
    canvas.save();
    canvas.translate(-14, 0);
    canvas.rotate(tailWag);
    final tailPath = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(-10, -7, -15, -5)
      ..quadraticBezierTo(-11, 0, -15, 5)
      ..quadraticBezierTo(-10, 7, 0, 0)
      ..close();
    canvas.drawPath(tailPath, Paint()..color = accentColor.withValues(alpha: 0.45));
    canvas.restore();

    // Cuerpo del koi suavizado bajo el agua
    final bodyPath = Path()
      ..moveTo(16, 0)
      ..cubicTo(12, -8, -4, -7, -15, 0)
      ..cubicTo(-4, 7, 12, 8, 16, 0)
      ..close();
    canvas.drawPath(bodyPath, Paint()..color = bodyColor.withValues(alpha: 0.56));

    // Mancha dorsal elegante
    canvas.drawOval(
      const Rect.fromLTWH(0, -3.2, 9, 6.4),
      Paint()..color = accentColor.withValues(alpha: 0.48),
    );

    canvas.restore();
  }

  void _drawLilyPad(Canvas canvas, Offset baseCenter, double radius, double angle, int id, double cycle) {
    final bobY = sin(cycle * 2.0 + id * 1.4) * 2.5;
    final bobX = cos(cycle + id * 1.2) * 1.8;
    final center = Offset(baseCenter.dx + bobX, baseCenter.dy + bobY);

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle + sin(cycle + id) * 0.05);

    canvas.drawCircle(
      const Offset(2, 5),
      radius,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.25)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );

    final padPath = Path()
      ..moveTo(0, 0)
      ..arcTo(Rect.fromCircle(center: Offset.zero, radius: radius), 0.25, 2 * pi - 0.5, false)
      ..close();

    canvas.drawPath(
      padPath,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.2, -0.2),
          colors: [Color(0xFF5A8D61), Color(0xFF2D5B3E)],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: radius)),
    );

    final veinPaint = Paint()
      ..color = const Color(0xFF8EC292).withValues(alpha: 0.35)
      ..strokeWidth = 1.0;
    for (int i = 0; i < 6; i++) {
      final a = 0.65 + (i * 0.92);
      canvas.drawLine(Offset.zero, Offset(cos(a) * radius * 0.85, sin(a) * radius * 0.85), veinPaint);
    }

    canvas.restore();
  }

  void _drawLotusFlower(Canvas canvas, Offset baseCenter, double cycle) {
    final bob = sin(cycle * 2.0 + 1.4) * 2.5;
    final center = Offset(baseCenter.dx, baseCenter.dy + bob);

    canvas.save();
    canvas.translate(center.dx, center.dy);

    final petalPaint = Paint()
      ..color = const Color(0xFFF8BBD0).withValues(alpha: 0.92)
      ..style = PaintingStyle.fill;

    for (int i = 0; i < 8; i++) {
      canvas.save();
      canvas.rotate((i * pi / 4) + sin(cycle) * 0.04);
      final p = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(6, -12, 0, -21)
        ..quadraticBezierTo(-6, -12, 0, 0);
      canvas.drawPath(p, petalPaint);
      canvas.restore();
    }

    canvas.drawCircle(Offset.zero, 5.2, Paint()..color = const Color(0xFFFFD54F));
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _WaterRipplePainter oldDelegate) => true;
}
