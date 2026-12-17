import 'dart:math';
import 'package:flutter/material.dart';
import 'package:lev/features/sanctuary/domain/sanctuary_state.dart';

/// Pintor vectorial especializado para los ornamentos y animaciones únicas
/// de las 6 etapas reales de Lev:
/// Semilla → Germinando → Brote → Capullo → Lev → Espíritu del Bosque.
class LevStageOrnamentsPainter {
  const LevStageOrnamentsPainter._();

  static void draw(
    Canvas canvas,
    double t,
    double effCelebrate, {
    required LevGrowthStage growthStage,
    required bool effectiveIsPetting,
    required double touchX,
    required double touchY,
    required bool isFingerActive,
  }) {
    final cycle = t * 2 * pi;

    switch (growthStage) {
      case LevGrowthStage.seed:
        // 1. Semilla pura sin ornamentos arriba; al acariciar emite un pulso cálido en la punta
        if (effectiveIsPetting) {
          final pulse = (sin(cycle * 6.0) + 1.0) * 0.5;
          final shimmerPaint = Paint()
            ..color = const Color(0xFFFFE082).withValues(alpha: 0.45 + pulse * 0.35)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
          canvas.drawCircle(const Offset(10, -44), 6.0 + pulse * 4.0, shimmerPaint);
        }
        break;

      case LevGrowthStage.germinating:
        // 2. Germinando: tallo curvo fino con 2 hojitas asimétricas recién nacidas
        _drawGerminatingSprout(
          canvas,
          cycle,
          effectiveIsPetting: effectiveIsPetting,
          touchX: touchX,
          touchY: touchY,
        );
        break;

      case LevGrowthStage.sprout:
        // 3. Brote: tallo erguido con 2 hojitas simétricas redondeadas que aletean
        _drawSproutTwinLeaves(
          canvas,
          cycle,
          effectiveIsPetting: effectiveIsPetting,
          touchX: touchX,
          touchY: touchY,
        );
        break;

      case LevGrowthStage.bud:
        // 4. Capullo: antena curva verde con orbe dorado brillante arriba
        _drawGoldenStamen(
          canvas,
          cycle,
          baseOffset: const Offset(2.0, -84.0),
          stemHeight: 34.0,
          curveX: 14.0,
          orbRadius: 5.5,
          effectiveIsPetting: effectiveIsPetting,
          touchX: touchX,
          touchY: touchY,
          isTallLev: false,
        );
        break;

      case LevGrowthStage.lev:
        // 5. Lev icónico: antena S-curva esbelta con esfera dorada luminosa
        _drawGoldenStamen(
          canvas,
          cycle,
          baseOffset: const Offset(6.0, -94.0),
          stemHeight: 40.0,
          curveX: 8.0,
          orbRadius: 5.2,
          effectiveIsPetting: effectiveIsPetting,
          touchX: touchX,
          touchY: touchY,
          isTallLev: true,
        );
        break;

      case LevGrowthStage.forestSpirit:
        // 6. Espíritu del Bosque: evolución botánica 3D majestuosa (corona de hojas gemelas + estambre dorado)
        _drawForestSpiritCrown(
          canvas,
          cycle,
          effectiveIsPetting: effectiveIsPetting,
          touchX: touchX,
          touchY: touchY,
        );
        _drawCelestialAuraRings(
          canvas,
          t,
          effectiveIsPetting: effectiveIsPetting,
          touchX: touchX,
          touchY: touchY,
          isFingerActive: isFingerActive,
        );
        break;
    }
  }

  /// Etapa 2 (Germinando): tallito curvo emergiendo del ápice con dos hojitas asimétricas.
  static void _drawGerminatingSprout(
    Canvas canvas,
    double cycle, {
    required bool effectiveIsPetting,
    required double touchX,
    required double touchY,
  }) {
    final sway = sin(cycle * (effectiveIsPetting ? 6.0 : 1.0) + 0.3) * (effectiveIsPetting ? 6.5 : 3.0);
    final leanX = (touchX * 10.0).clamp(-12.0, 12.0);
    final stretchY = (touchY * 4.0).clamp(-6.0, 4.0);

    const base = Offset(4.0, -56.0);
    final tip = Offset(base.dx + 4.0 + sway * 0.6 + leanX * 0.5, base.dy - 24.0 + stretchY);

    final stemPath = Path()
      ..moveTo(base.dx, base.dy)
      ..quadraticBezierTo(
        base.dx - 4.0 + leanX * 0.3,
        base.dy - 14.0,
        tip.dx,
        tip.dy,
      );

    final stemPaint = Paint()
      ..color = const Color(0xFF4CAF8F)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(stemPath, stemPaint);

    // Hojita izquierda (más baja y redondeada)
    final flutter = effectiveIsPetting ? sin(cycle * 10.0) * 0.18 : sin(cycle + 0.5) * 0.06;
    canvas.save();
    canvas.translate(tip.dx - 1.0, tip.dy + 2.0);
    canvas.rotate(-0.55 + flutter);
    _drawMiniLeaf(canvas, width: 17.0, height: 10.0, isLeft: true);
    canvas.restore();

    // Hojita derecha (un poco más alta y erguida, asimétrica fiel a la referencia)
    canvas.save();
    canvas.translate(tip.dx + 1.0, tip.dy);
    canvas.rotate(0.42 - flutter * 1.15);
    _drawMiniLeaf(canvas, width: 19.0, height: 11.0, isLeft: false);
    canvas.restore();

    // Destellos de rocío al acariciar
    if (effectiveIsPetting) {
      final dewPaint = Paint()
        ..color = const Color(0xFFFFF59D).withValues(alpha: 0.85)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
      canvas.drawCircle(Offset(tip.dx - 14, tip.dy - 8), 2.5, dewPaint);
      canvas.drawCircle(Offset(tip.dx + 16, tip.dy - 12), 2.2, dewPaint);
    }
  }

  /// Etapa 3 (Brote): tallo vertical con dos hojitas simétricas redondeadas que rebotan.
  static void _drawSproutTwinLeaves(
    Canvas canvas,
    double cycle, {
    required bool effectiveIsPetting,
    required double touchX,
    required double touchY,
  }) {
    final bob = sin(cycle * (effectiveIsPetting ? 6.0 : 2.0)) * (effectiveIsPetting ? 4.5 : 2.4);
    final leanX = (touchX * 12.0).clamp(-14.0, 14.0);
    final stretchY = (touchY * 4.0).clamp(-6.0, 4.0);

    const base = Offset(0.0, -72.0);
    final tip = Offset(base.dx + leanX * 0.45, base.dy - 24.0 + bob + stretchY);

    final stemPath = Path()
      ..moveTo(base.dx, base.dy)
      ..quadraticBezierTo(
        base.dx + leanX * 0.2,
        base.dy - 12.0,
        tip.dx,
        tip.dy,
      );

    final stemPaint = Paint()
      ..color = const Color(0xFF42A88A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(stemPath, stemPaint);

    final flap = effectiveIsPetting
        ? sin(cycle * 12.0) * 0.24
        : sin(cycle * 2.0 + 0.4) * 0.08;

    // Hoja izquierda simétrica
    canvas.save();
    canvas.translate(tip.dx, tip.dy);
    canvas.rotate(-0.48 - flap + leanX * 0.015);
    _drawMiniLeaf(canvas, width: 24.0, height: 15.0, isLeft: true);
    canvas.restore();

    // Hoja derecha simétrica
    canvas.save();
    canvas.translate(tip.dx, tip.dy);
    canvas.rotate(0.48 + flap + leanX * 0.015);
    _drawMiniLeaf(canvas, width: 24.0, height: 15.0, isLeft: false);
    canvas.restore();
  }

  /// Dibuja una hojita botánica redondeada con volumen 3D mate y oclusión en la base.
  static void _drawMiniLeaf(
    Canvas canvas, {
    required double width,
    required double height,
    required bool isLeft,
  }) {
    final sign = isLeft ? -1.0 : 1.0;
    final w = width * sign;
    final h = height;

    final path = Path()
      ..moveTo(0, 0)
      ..cubicTo(w * 0.25, -h * 0.85, w * 0.90, -h * 0.70, w, -h * 0.15)
      ..cubicTo(w * 0.88, h * 0.55, w * 0.25, h * 0.45, 0, 0)
      ..close();

    final rect = Rect.fromCenter(center: Offset(w * 0.5, -h * 0.1), width: width, height: height * 1.4);

    // Sombra suave detrás de la hojita
    canvas.save();
    canvas.translate(0, 1.8);
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFF124233).withValues(alpha: 0.18)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5),
    );
    canvas.restore();

    canvas.save();
    canvas.clipPath(path);
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: const [Color(0xFF6CD1B3), Color(0xFF2F9073), Color(0xFF195744)],
        stops: const [0.0, 0.56, 1.0],
      ).createShader(rect);
    canvas.drawPath(path, paint);

    // Oclusión suave en el nacimiento de la hojita
    canvas.drawCircle(
      Offset.zero,
      h * 0.55,
      Paint()
        ..color = const Color(0xFF113E30).withValues(alpha: 0.32)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.0),
    );
    canvas.restore();
  }

  /// Etapas 4 (Capullo) y 5 (Lev): antena curva verde coronada por un orbe dorado luminoso.
  static void _drawGoldenStamen(
    Canvas canvas,
    double cycle, {
    required Offset baseOffset,
    required double stemHeight,
    required double curveX,
    required double orbRadius,
    required bool effectiveIsPetting,
    required double touchX,
    required double touchY,
    required bool isTallLev,
  }) {
    final swaySpeed = effectiveIsPetting ? 6.0 : (isTallLev ? 1.0 : 2.0);
    final sway = sin(cycle * swaySpeed + (isTallLev ? 0.4 : 0.0)) * (effectiveIsPetting ? 8.0 : 3.2);
    final targetBendX = (touchX * 16.0).clamp(-20.0, 20.0);
    final targetBendY = (touchY * 6.0).clamp(-10.0, 8.0);

    final tipX = baseOffset.dx + curveX + sway + targetBendX * 0.65;
    final tipY = baseOffset.dy - stemHeight + targetBendY * 0.5;

    final stemPath = Path()
      ..moveTo(baseOffset.dx, baseOffset.dy)
      ..cubicTo(
        baseOffset.dx - (isTallLev ? 6.0 : 2.0) + targetBendX * 0.25,
        baseOffset.dy - stemHeight * 0.45,
        baseOffset.dx + curveX * 0.85 + sway * 0.6 + targetBendX * 0.45,
        baseOffset.dy - stemHeight * 0.80,
        tipX,
        tipY,
      );

    final stemPaint = Paint()
      ..color = effectiveIsPetting ? const Color(0xFF42B892) : const Color(0xFF2E8B6E)
      ..style = PaintingStyle.stroke
      ..strokeWidth = isTallLev ? 3.4 : 3.8
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(stemPath, stemPaint);

    // Sutil volumen lateral en el tallo
    canvas.drawPath(
      stemPath,
      Paint()
        ..color = const Color(0xFF91E8CA).withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..strokeCap = StrokeCap.round,
    );

    // Halo suave del orbe dorado
    final pulse = (sin(cycle * (effectiveIsPetting ? 5.0 : 2.0)) + 1.0) * 0.5;
    final haloPaint = Paint()
      ..color = const Color(0xFFFFE082).withValues(alpha: effectiveIsPetting ? 0.58 : (0.30 + pulse * 0.18))
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7);
    final finalRadius = orbRadius + (effectiveIsPetting ? 1.0 : 0.0);
    final orbCenter = Offset(tipX, tipY);
    canvas.drawCircle(orbCenter, finalRadius * (effectiveIsPetting ? 2.1 : 1.7), haloPaint);

    // Orbe dorado esculpido en 3D (esfera cálida mate con sombra inferior)
    final orbPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.35, -0.35),
        radius: 0.95,
        colors: effectiveIsPetting
            ? const [Color(0xFFFFFDE7), Color(0xFFFFEB55), Color(0xFFD99A1E)]
            : const [Color(0xFFFFF8CC), Color(0xFFFFDF6B), Color(0xFFD49622)],
        stops: const [0.0, 0.52, 1.0],
      ).createShader(Rect.fromCircle(center: orbCenter, radius: finalRadius));
    canvas.drawCircle(orbCenter, finalRadius, orbPaint);

    // Chispas solares delicadas al acariciar
    if (effectiveIsPetting) {
      final sparkPaint = Paint()
        ..color = const Color(0xFFFFF59D).withValues(alpha: 0.85)
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      for (int i = 0; i < 4; i++) {
        final a = (cycle * 2.0 + i * (pi / 2));
        final px = tipX + cos(a) * (orbRadius + 7.0);
        final py = tipY + sin(a) * (orbRadius + 7.0);
        canvas.drawLine(
          Offset(tipX + cos(a) * (orbRadius + 2.0), tipY + sin(a) * (orbRadius + 2.0)),
          Offset(px, py),
          sparkPaint,
        );
      }
    }
  }

  static void _drawCelestialAuraRings(
    Canvas canvas,
    double t, {
    required bool effectiveIsPetting,
    required double touchX,
    required double touchY,
    required bool isFingerActive,
  }) {
    final cycle = t * 2 * pi;
    final ringPaint = Paint()
      ..color = const Color(0xFFFFE082).withValues(alpha: (effectiveIsPetting ? 0.45 : 0.28) + sin(cycle) * 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = effectiveIsPetting ? 1.8 : 1.2
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);

    final shift = Offset(touchX * 14.0, touchY * 10.0);

    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, -35) + shift, width: 140, height: 42),
      ringPaint,
    );

    // Segundo anillo orbital celestial ortogonal en modo caricia
    if (effectiveIsPetting) {
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(0, -35) + shift, width: 110, height: 65),
        ringPaint,
      );
    }
  }

  /// Etapa 6 (Espíritu del Bosque): flor botánica 3D en plena floración coronando la cabeza de Lev.
  /// Pétalos crema-dorados esculpidos con sombreado suave mate sobre dos hojitas base y corazón dorado 3D.
  static void _drawForestSpiritCrown(
    Canvas canvas,
    double cycle, {
    required bool effectiveIsPetting,
    required double touchX,
    required double touchY,
  }) {
    final sway = sin(cycle * (effectiveIsPetting ? 4.0 : 1.0)) * (effectiveIsPetting ? 0.09 : 0.035);
    final bloomScale = 1.0 + sin(cycle * 2.0) * 0.03 + (effectiveIsPetting ? 0.08 : 0.0);
    final leanX = (touchX * 8.0).clamp(-10.0, 10.0);
    final leanY = (touchY * 3.0).clamp(-4.0, 4.0);

    canvas.save();
    canvas.translate(6.0 + leanX * 0.45, -96.0 + leanY);
    canvas.rotate(sway + leanX * 0.015);
    canvas.scale(bloomScale, bloomScale);

    // 1. Halo cálido muy suave detrás de la flor
    canvas.drawCircle(
      const Offset(0, -10),
      34,
      Paint()
        ..color = const Color(0xFFFFECA8).withValues(alpha: effectiveIsPetting ? 0.48 : 0.28)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );

    // 2. Dos hojitas esmeralda 3D acunando la base de la flor
    canvas.save();
    canvas.translate(-4, 2);
    canvas.rotate(-0.42);
    _drawMiniLeaf(canvas, width: 20.0, height: 11.0, isLeft: true);
    canvas.restore();

    canvas.save();
    canvas.translate(4, 2);
    canvas.rotate(0.42);
    _drawMiniLeaf(canvas, width: 20.0, height: 11.0, isLeft: false);
    canvas.restore();

    // 3. Flor 3D de 5 pétalos (2 traseros en sombra suave + 3 frontales iluminados)
    void drawPetal(double angle, double length, double width, {required bool isBack}) {
      canvas.save();
      canvas.translate(0, -6);
      canvas.rotate(angle);

      final path = Path()
        ..moveTo(0, 0)
        ..cubicTo(-width * 0.72, -length * 0.36, -width * 0.58, -length * 0.94, 0, -length)
        ..cubicTo(width * 0.58, -length * 0.94, width * 0.72, -length * 0.36, 0, 0)
        ..close();

      // Sombra suave bajo el pétalo
      canvas.save();
      canvas.translate(0, 2.0);
      canvas.drawPath(
        path,
        Paint()
          ..color = const Color(0xFF4F462A).withValues(alpha: isBack ? 0.16 : 0.12)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.0),
      );
      canvas.restore();

      final rect = Rect.fromLTWH(-width, -length, width * 2, length);
      canvas.save();
      canvas.clipPath(path);
      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: isBack
                ? const [Color(0xFFE0B46C), Color(0xFFF9E5B4), Color(0xFFFFF8E3)]
                : const [Color(0xFFF3C87B), Color(0xFFFFF3CC), Color(0xFFFFFDF5)],
            stops: const [0.0, 0.55, 1.0],
          ).createShader(rect),
      );
      // Oclusión suave en el corazón de la flor
      canvas.drawCircle(
        Offset.zero,
        width * 0.55,
        Paint()
          ..color = const Color(0xFFD19645).withValues(alpha: 0.32)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.5),
      );
      canvas.restore();

      canvas.restore();
    }

    // Pétalos traseros (izquierda-arriba y derecha-arriba)
    drawPetal(-0.62, 26.0, 15.0, isBack: true);
    drawPetal(0.62, 26.0, 15.0, isBack: true);

    // Pétalo central erguido y 2 laterales frontales
    drawPetal(0.0, 28.0, 16.5, isBack: false);
    drawPetal(-1.18, 22.0, 14.0, isBack: false);
    drawPetal(1.18, 22.0, 14.0, isBack: false);

    // 4. Corazón dorado 3D de la flor (esfera cálida mate)
    const centerOrb = Offset(0, -10);
    canvas.drawCircle(
      centerOrb + const Offset(0, 1.8),
      7.2,
      Paint()
        ..color = const Color(0xFFA66F1B).withValues(alpha: 0.30)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.0),
    );
    canvas.drawCircle(
      centerOrb,
      7.2,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.35, -0.35),
          colors: [Color(0xFFFFF9D6), Color(0xFFFFD859), Color(0xFFCC8B1F)],
          stops: [0.0, 0.55, 1.0],
        ).createShader(Rect.fromCircle(center: centerOrb, radius: 7.2)),
    );

    canvas.restore();
  }

  static void drawForestSpiritOrbs(Canvas canvas, double t, {required bool inFront}) {
    // Órbita elevada alrededor de la corona y hombros (nunca tapa el rostro ni la nariz de Lev)
    for (int i = 0; i < 3; i++) {
      final angle = (t * 2 * pi) + (i * (2 * pi / 3));
      final sinA = sin(angle);
      final cosA = cos(angle);

      final isFront = sinA >= 0;
      if (isFront != inFront) continue;

      final ox = cosA * 92.0;
      final oy = -64.0 + sinA * 18.0;
      final orbScale = 0.78 + (sinA + 1.0) * 0.22;
      final center = Offset(ox, oy);

      canvas.drawCircle(
        center,
        9.0 * orbScale,
        Paint()
          ..color = const Color(0xFFFFE57F).withValues(alpha: 0.38)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );

      final r = 4.2 * orbScale;
      canvas.drawCircle(
        center,
        r,
        Paint()
          ..shader = const RadialGradient(
            center: Alignment(-0.35, -0.35),
            colors: [Color(0xFFFFFDE7), Color(0xFFFFE680), Color(0xFF4BB596)],
            stops: [0.0, 0.55, 1.0],
          ).createShader(Rect.fromCircle(center: center, radius: r)),
      );
    }
  }
}
