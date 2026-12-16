import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lev/core/theme/lev_theme.dart';
import 'package:lev/core/utils/haptics_helper.dart';

class ZenSandMinigame extends StatefulWidget {
  const ZenSandMinigame({super.key});

  @override
  State<ZenSandMinigame> createState() => _ZenSandMinigameState();
}

class _SandStroke {
  final List<Offset> points;
  final bool isRake; // true = rastrillo 3 dientes, false = dedo suave

  _SandStroke({required this.points, required this.isRake});
}

class _ZenSandMinigameState extends State<ZenSandMinigame>
    with SingleTickerProviderStateMixin {
  final List<_SandStroke> _strokes = [];
  bool _useRake = true;
  late final AnimationController _sweepController;
  double _sweepProgress = -1.0; // -1 = inactivo, 0..1 = barra alisadora cruzando

  @override
  void initState() {
    super.initState();
    _sweepController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )
      ..addListener(() {
        setState(() {
          _sweepProgress = Curves.easeInOutCubic.transform(_sweepController.value);
        });
      })
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          setState(() {
            _strokes.clear();
            _sweepProgress = -1.0;
          });
        }
      });
  }

  void _clearSand() {
    if (_strokes.isEmpty && _sweepProgress < 0) return;
    HapticsHelper.light();
    _sweepController.forward(from: 0.0);
  }

  @override
  void dispose() {
    _sweepController.dispose();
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
            children: [
              // Selector táctil: Rastrillo 3 dientes vs Trazo suave
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    children: [
                      _buildToolChip(
                        label: 'Rastrillo',
                        icon: Icons.dehaze_rounded,
                        selected: _useRake,
                        isDark: isDark,
                        onTap: () {
                          HapticsHelper.selection();
                          setState(() => _useRake = true);
                        },
                      ),
                      const SizedBox(width: 8),
                      _buildToolChip(
                        label: 'Suave',
                        icon: Icons.gesture_rounded,
                        selected: !_useRake,
                        isDark: isDark,
                        onTap: () {
                          HapticsHelper.selection();
                          setState(() => _useRake = false);
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              TextButton.icon(
                onPressed: _clearSand,
                icon: const Icon(Icons.cleaning_services_rounded, size: 15),
                label: const Text('Alisar'),
                style: TextButton.styleFrom(
                  foregroundColor: isDark ? const Color(0xFFB5DFB8) : LevTheme.levMatchaDark,
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  textStyle: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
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
              child: GestureDetector(
                onPanDown: (details) {
                  if (_sweepProgress >= 0) return;
                  HapticsHelper.selection();
                  setState(() {
                    _strokes.add(_SandStroke(
                      points: [details.localPosition],
                      isRake: _useRake,
                    ));
                  });
                },
                onPanUpdate: (details) {
                  if (_sweepProgress >= 0 || _strokes.isEmpty) return;
                  final current = _strokes.last.points;
                  if (current.isEmpty || (details.localPosition - current.last).distance > 3.5) {
                    setState(() {
                      current.add(details.localPosition);
                    });
                  }
                },
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1E9DC),
                    border: Border.all(
                      color: const Color(0xFFD8CCB8),
                      width: 2.0,
                    ),
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: CustomPaint(
                    painter: _ZenSandPainter(
                      strokes: _strokes,
                      sweepProgress: _sweepProgress,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildToolChip({
    required String label,
    required IconData icon,
    required bool selected,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected
              ? LevTheme.levMatcha
              : (isDark ? const Color(0xFF1D2E28) : Colors.white),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected
                ? LevTheme.levMatcha
                : (isDark ? Colors.white12 : LevTheme.levBorder),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: selected
                  ? Colors.white
                  : (isDark ? Colors.white70 : LevTheme.levTextMuted),
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: GoogleFonts.quicksand(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: selected
                    ? Colors.white
                    : (isDark ? Colors.white70 : LevTheme.levTextDark),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ZenSandPainter extends CustomPainter {
  final List<_SandStroke> strokes;
  final double sweepProgress;

  _ZenSandPainter({
    required this.strokes,
    required this.sweepProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    // 1. Base de arena cálida con iluminación suave cenital
    final basePaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFFF6EFE4),
          Color(0xFFECE2D1),
        ],
      ).createShader(rect);
    canvas.drawRect(rect, basePaint);

    // 2. Líneas sutiles de rastrillado base + textura fina de granos de arena
    final baseLineShadow = Paint()
      ..color = const Color(0xFFDFD4C1).withValues(alpha: 0.55)
      ..strokeWidth = 1.1;
    final baseLineLight = Paint()
      ..color = const Color(0xFFFFFBF4).withValues(alpha: 0.65)
      ..strokeWidth = 0.9;
    for (double y = 16; y < size.height; y += 16) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), baseLineShadow);
      canvas.drawLine(Offset(0, y + 1.5), Offset(size.width, y + 1.5), baseLineLight);
    }

    // Granulado fino determinístico (sin parpadeo)
    final grainDark = Paint()..color = const Color(0xFFCBBBA2).withValues(alpha: 0.25);
    final grainLight = Paint()..color = Colors.white.withValues(alpha: 0.35);
    for (int i = 0; i < 95; i++) {
      final gx = ((i * 73 + 19) % 100) / 100.0 * size.width;
      final gy = ((i * 41 + 37) % 100) / 100.0 * size.height;
      canvas.drawCircle(Offset(gx, gy), 0.9 + (i % 2) * 0.4, i.isEven ? grainDark : grainLight);
    }

    // 3. Anillos concéntricos alrededor de las piedras (jardín karesansui)
    final stones = [
      (Offset(size.width * 0.28, size.height * 0.34), 30.0, const Color(0xFF5A636A)),
      (Offset(size.width * 0.72, size.height * 0.58), 25.0, const Color(0xFF4C565E)),
      (Offset(size.width * 0.42, size.height * 0.74), 19.0, const Color(0xFF6B737C)),
    ];

    for (final s in stones) {
      _drawSandHaloRings(canvas, s.$1, s.$2);
    }

    // 4. Trazos del usuario (recortados a la derecha de la barra si se está alisando)
    final sweepX = sweepProgress >= 0 ? sweepProgress * (size.width + 40) - 20 : -100.0;
    canvas.save();
    if (sweepProgress >= 0) {
      canvas.clipRect(Rect.fromLTRB(sweepX.clamp(0.0, size.width), 0, size.width, size.height));
    }
    for (final stroke in strokes) {
      if (stroke.points.length < 2) continue;
      if (stroke.isRake) {
        _drawRakeStroke(canvas, stroke.points);
      } else {
        _drawSmoothStroke(canvas, stroke.points);
      }
    }
    canvas.restore();

    // 5. Piedras de río con sombra suave, volumen 3D y musgo botánico
    for (final s in stones) {
      _drawRiverStone(canvas, s.$1, s.$2, s.$3);
    }

    // 6. Barra de madera alisadora cuando se limpia la arena
    if (sweepProgress >= 0) {
      final barRect = Rect.fromCenter(
        center: Offset(sweepX, size.height * 0.5),
        width: 16,
        height: size.height,
      );
      final barShadow = Paint()
        ..color = const Color(0x28000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
      canvas.drawRect(barRect.shift(const Offset(4, 0)), barShadow);

      final woodPaint = Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFC9A679), Color(0xFF9C7A52), Color(0xFFB89265)],
        ).createShader(barRect);
      canvas.drawRect(barRect, woodPaint);
    }
  }

  void _drawSandHaloRings(Canvas canvas, Offset center, double stoneRadius) {
    for (int r = 1; r <= 2; r++) {
      final rx = stoneRadius * (1.28 + r * 0.36);
      final ry = stoneRadius * (0.94 + r * 0.28);
      final ringRect = Rect.fromCenter(center: center, width: rx * 2, height: ry * 2);
      canvas.drawOval(
        ringRect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0
          ..color = const Color(0xFFD7C9B4).withValues(alpha: 0.60),
      );
      canvas.drawOval(
        ringRect.shift(const Offset(1.2, 1.4)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = const Color(0xFFFFFCF6).withValues(alpha: 0.70),
      );
    }
  }

  Path _buildSmoothPath(List<Offset> pts) {
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (int i = 1; i < pts.length - 1; i++) {
      final mid = Offset(
        (pts[i].dx + pts[i + 1].dx) * 0.5,
        (pts[i].dy + pts[i + 1].dy) * 0.5,
      );
      path.quadraticBezierTo(pts[i].dx, pts[i].dy, mid.dx, mid.dy);
    }
    path.lineTo(pts.last.dx, pts.last.dy);
    return path;
  }

  void _drawSmoothStroke(Canvas canvas, List<Offset> pts) {
    final path = _buildSmoothPath(pts);

    // Cresta iluminada inferior-derecha
    canvas.save();
    canvas.translate(2.0, 2.5);
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFFFFFBF3).withValues(alpha: 0.80)
        ..strokeWidth = 18.0
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );
    canvas.restore();

    // Surco principal
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFFD5C6AE)
        ..strokeWidth = 14.0
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );

    // Sombra profunda interior
    canvas.save();
    canvas.translate(-1.0, -1.0);
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFFC1AF95).withValues(alpha: 0.75)
        ..strokeWidth = 6.0
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );
    canvas.restore();
  }

  void _drawRakeStroke(Canvas canvas, List<Offset> pts) {
    // 3 dientes paralelos perpendiculares a la dirección del trazo
    const offsets = [-12.0, 0.0, 12.0];
    final prongPaths = List.generate(3, (_) => <Offset>[]);

    for (int i = 0; i < pts.length; i++) {
      final prev = i > 0 ? pts[i - 1] : pts[i];
      final next = i < pts.length - 1 ? pts[i + 1] : pts[i];
      final dir = next - prev;
      final len = dir.distance;
      final normal = len > 0.001 ? Offset(-dir.dy / len, dir.dx / len) : const Offset(0, 1);

      for (int p = 0; p < 3; p++) {
        prongPaths[p].add(pts[i] + normal * offsets[p]);
      }
    }

    for (final prongPts in prongPaths) {
      if (prongPts.length < 2) continue;
      final path = _buildSmoothPath(prongPts);

      // Cresta iluminada
      canvas.save();
      canvas.translate(1.5, 1.8);
      canvas.drawPath(
        path,
        Paint()
          ..color = const Color(0xFFFFFBF4).withValues(alpha: 0.85)
          ..strokeWidth = 6.5
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..style = PaintingStyle.stroke,
      );
      canvas.restore();

      // Surco sombreado del diente
      canvas.drawPath(
        path,
        Paint()
          ..color = const Color(0xFFCBBAA0)
          ..strokeWidth = 4.6
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..style = PaintingStyle.stroke,
      );
    }
  }

  void _drawRiverStone(Canvas canvas, Offset center, double radius, Color color) {
    final shadowPaint = Paint()
      ..color = const Color(0x22000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx + 2, center.dy + 5),
        width: radius * 2.15,
        height: radius * 1.48,
      ),
      shadowPaint,
    );

    final stoneRect = Rect.fromCenter(
      center: center,
      width: radius * 2.0,
      height: radius * 1.4,
    );
    final stonePaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.35, -0.40),
        radius: 0.95,
        colors: [
          Color.lerp(color, Colors.white, 0.25)!,
          color,
          Color.lerp(color, Colors.black, 0.28)!,
        ],
      ).createShader(stoneRect);
    canvas.drawOval(stoneRect, stonePaint);

    // Musgo botánico suave
    final mossPaint = Paint()
      ..color = LevTheme.levMatcha.withValues(alpha: 0.78)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx - radius * 0.34, center.dy - radius * 0.18),
        width: radius * 0.76,
        height: radius * 0.44,
      ),
      mossPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ZenSandPainter oldDelegate) => true;
}
