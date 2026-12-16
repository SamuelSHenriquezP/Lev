import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lev/core/theme/lev_theme.dart';
import 'package:lev/core/utils/haptics_helper.dart';

class BubblePopMinigame extends StatefulWidget {
  const BubblePopMinigame({super.key});

  @override
  State<BubblePopMinigame> createState() => _BubblePopMinigameState();
}

class _BubbleItem {
  double x; // 0..1 normalized
  double y; // 0..1 normalized
  final double radius;
  final double speed;
  final double wobblePhase;
  final double wobbleFreq;
  final Color color;
  final Color rimColor;

  _BubbleItem({
    required this.x,
    required this.y,
    required this.radius,
    required this.speed,
    required this.wobblePhase,
    required this.wobbleFreq,
    required this.color,
    required this.rimColor,
  });
}

class _PopBurst {
  final Offset origin;
  final Color color;
  final double baseRadius;
  final String? calmWord;
  double progress = 0.0; // 0..1
  final List<_PopDroplet> droplets;

  _PopBurst({
    required this.origin,
    required this.color,
    required this.baseRadius,
    required this.droplets,
    this.calmWord,
  });
}

class _PopDroplet {
  final double angle;
  final double distance;
  final double size;

  const _PopDroplet({
    required this.angle,
    required this.distance,
    required this.size,
  });
}

class _BubblePopMinigameState extends State<BubblePopMinigame>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  final List<_BubbleItem> _bubbles = [];
  final List<_PopBurst> _bursts = [];
  int _poppedCount = 0;
  final Random _rnd = Random();
  Size _canvasSize = const Size(360, 420);

  static const _palettes = [
    (Color(0xFFCDE7F4), Color(0xFF7CB7D8)), // Cielo sereno
    (Color(0xFFE0F0DF), Color(0xFF7A9A60)), // Matcha botánico
    (Color(0xFFFBE2D8), Color(0xFFF4A28C)), // Durazno cálido
    (Color(0xFFE7E1F6), Color(0xFFA997D4)), // Lavanda suave
    (Color(0xFFFFF0C9), Color(0xFFE5B84B)), // Luz dorada
  ];

  static const _calmWords = [
    'suelto',
    'respiro',
    'calma',
    'paz',
    'fluyo',
    'ligero',
    'aquí',
    'descanso',
  ];

  @override
  void initState() {
    super.initState();
    for (int i = 0; i < 10; i++) {
      _bubbles.add(_createRandomBubble(randomY: true));
    }
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )
      ..addListener(_updatePhysics)
      ..repeat();
  }

  _BubbleItem _createRandomBubble({bool randomY = false}) {
    final palette = _palettes[_rnd.nextInt(_palettes.length)];
    return _BubbleItem(
      x: 0.12 + (_rnd.nextDouble() * 0.76),
      y: randomY ? (0.10 + _rnd.nextDouble() * 0.84) : (1.10 + _rnd.nextDouble() * 0.18),
      radius: 26.0 + (_rnd.nextDouble() * 24.0),
      speed: 0.0018 + (_rnd.nextDouble() * 0.0022),
      wobblePhase: _rnd.nextDouble() * 2 * pi,
      wobbleFreq: 5.0 + _rnd.nextDouble() * 4.0,
      color: palette.$1,
      rimColor: palette.$2,
    );
  }

  void _updatePhysics() {
    for (int i = 0; i < _bubbles.length; i++) {
      final b = _bubbles[i];
      b.y -= b.speed;
      b.x = (b.x + sin(b.y * b.wobbleFreq + b.wobblePhase) * 0.0011).clamp(0.08, 0.92);

      if (b.y < -0.14) {
        _bubbles[i] = _createRandomBubble();
      }
    }

    for (int i = _bursts.length - 1; i >= 0; i--) {
      _bursts[i].progress += 0.032;
      if (_bursts[i].progress >= 1.0) {
        _bursts.removeAt(i);
      }
    }

    if (mounted) setState(() {});
  }

  void _tryPopAt(Offset localPos) {
    if (_canvasSize.width <= 0 || _canvasSize.height <= 0) return;

    for (int i = _bubbles.length - 1; i >= 0; i--) {
      final b = _bubbles[i];
      final center = Offset(b.x * _canvasSize.width, b.y * _canvasSize.height);
      if ((localPos - center).distance <= b.radius + 12.0) {
        HapticsHelper.light();
        _poppedCount++;

        final droplets = List.generate(9, (d) {
          final angle = (d * 2 * pi / 9.0) + (_rnd.nextDouble() - 0.5) * 0.35;
          return _PopDroplet(
            angle: angle,
            distance: b.radius * (0.95 + _rnd.nextDouble() * 0.75),
            size: 2.5 + _rnd.nextDouble() * 3.2,
          );
        });

        final showWord = _poppedCount % 2 == 1;
        _bursts.add(
          _PopBurst(
            origin: center,
            color: b.rimColor,
            baseRadius: b.radius,
            droplets: droplets,
            calmWord: showWord ? _calmWords[_poppedCount % _calmWords.length] : null,
          ),
        );

        _bubbles[i] = _createRandomBubble();
        setState(() {});
        break;
      }
    }
  }

  @override
  void dispose() {
    _animController.dispose();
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
                  'Tensión disuelta: $_poppedCount burbujas',
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.quicksand(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: isDark ? const Color(0xFFB5DFB8) : LevTheme.levMatchaDark,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Toca o desliza',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  color: isDark ? Colors.white60 : LevTheme.levTextMuted,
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
                    onTapDown: (d) => _tryPopAt(d.localPosition),
                    onPanUpdate: (d) => _tryPopAt(d.localPosition),
                    child: CustomPaint(
                      size: _canvasSize,
                      painter: _BubblePopPainter(
                        bubbles: _bubbles,
                        bursts: _bursts,
                        isDark: isDark,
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

class _BubblePopPainter extends CustomPainter {
  final List<_BubbleItem> bubbles;
  final List<_PopBurst> bursts;
  final bool isDark;

  _BubblePopPainter({
    required this.bubbles,
    required this.bursts,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    // 1. Fondo atmosférico botánico suave
    final bgPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: isDark
            ? const [Color(0xFF162723), Color(0xFF1F3630)]
            : const [Color(0xFFF3F8FA), Color(0xFFFAF6EE)],
      ).createShader(rect);
    canvas.drawRect(rect, bgPaint);

    // 2. Burbujas iridiscentes con deformación orgánica suave
    for (final b in bubbles) {
      final center = Offset(b.x * size.width, b.y * size.height);
      final wobble = sin(b.y * b.wobbleFreq * 1.4 + b.wobblePhase) * 0.045;
      final rx = b.radius * (1.0 + wobble);
      final ry = b.radius * (1.0 - wobble);
      final ovalRect = Rect.fromCenter(center: center, width: rx * 2, height: ry * 2);

      // Cuerpo translúcido con gradiente radial iridiscente
      final bodyPaint = Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.32, -0.35),
          radius: 0.95,
          colors: [
            Colors.white.withValues(alpha: isDark ? 0.32 : 0.72),
            b.color.withValues(alpha: isDark ? 0.38 : 0.55),
            b.rimColor.withValues(alpha: isDark ? 0.45 : 0.36),
          ],
          stops: const [0.0, 0.55, 1.0],
        ).createShader(ovalRect);
      canvas.drawOval(ovalRect, bodyPaint);

      // Borde cristalino suave
      final rimPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = Colors.white.withValues(alpha: isDark ? 0.42 : 0.85);
      canvas.drawOval(ovalRect, rimPaint);

      // Arco de brillo especular superior-izquierdo
      final highlightRect = Rect.fromCenter(
        center: center,
        width: rx * 1.48,
        height: ry * 1.48,
      );
      final specPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = (b.radius * 0.11).clamp(2.2, 4.5)
        ..color = Colors.white.withValues(alpha: isDark ? 0.55 : 0.88);
      canvas.drawArc(highlightRect, -2.55, 0.95, false, specPaint);

      // Pequeño punto de luz secundario inferior
      final bouncePaint = Paint()
        ..color = Colors.white.withValues(alpha: isDark ? 0.25 : 0.52);
      canvas.drawCircle(
        Offset(center.dx + rx * 0.36, center.dy + ry * 0.38),
        b.radius * 0.10,
        bouncePaint,
      );
    }

    // 3. Estallidos de gotitas, ondas y palabras de calma
    for (final burst in bursts) {
      final p = burst.progress.clamp(0.0, 1.0);
      final ease = Curves.easeOutCubic.transform(p);
      final fade = (1.0 - p).clamp(0.0, 1.0);

      // Onda expansiva pastel
      final ringPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = (2.6 * fade).clamp(0.4, 2.6)
        ..color = burst.color.withValues(alpha: fade * 0.65);
      canvas.drawCircle(burst.origin, burst.baseRadius * (0.75 + ease * 0.95), ringPaint);

      // Gotitas dispersándose con leve gravedad
      final dropPaint = Paint()..style = PaintingStyle.fill;
      for (final d in burst.droplets) {
        final dist = ease * d.distance;
        final dx = burst.origin.dx + cos(d.angle) * dist;
        final dy = burst.origin.dy + sin(d.angle) * dist + (p * p * 14.0);
        dropPaint.color = burst.color.withValues(alpha: fade * 0.85);
        canvas.drawCircle(Offset(dx, dy), d.size * (0.4 + 0.6 * fade), dropPaint);
      }

      // Palabra suave flotando hacia arriba
      if (burst.calmWord != null) {
        final wordAlpha = (sin(p * pi)).clamp(0.0, 1.0) * 0.92;
        final tp = TextPainter(
          text: TextSpan(
            text: burst.calmWord,
            style: TextStyle(
              fontFamily: 'Quicksand',
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: (isDark ? const Color(0xFFEAF2E8) : LevTheme.levMatchaDark)
                  .withValues(alpha: wordAlpha),
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(
          canvas,
          Offset(
            burst.origin.dx - tp.width / 2,
            burst.origin.dy - tp.height / 2 - (ease * 30.0),
          ),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BubblePopPainter oldDelegate) => true;
}
