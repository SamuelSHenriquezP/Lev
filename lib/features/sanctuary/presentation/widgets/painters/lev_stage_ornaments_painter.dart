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
        // 6. Espíritu del Bosque: forma madura celestial (2ª foto)
        _drawDivineCrown(
          canvas,
          t,
          effectiveIsPetting: effectiveIsPetting,
        );
        _drawSacredForeheadSpiral(canvas);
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

  /// Dibuja una hojita botánica redondeada con degradado menta-esmeralda.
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
    final paint = Paint()
      ..shader = LinearGradient(
        begin: isLeft ? Alignment.centerRight : Alignment.centerLeft,
        end: isLeft ? Alignment.centerLeft : Alignment.centerRight,
        colors: const [Color(0xFF2D8C70), Color(0xFF68CAAE)],
      ).createShader(rect);

    canvas.drawPath(path, paint);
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
      ..color = effectiveIsPetting ? const Color(0xFF5CE0B3) : const Color(0xFF53BA9C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = isTallLev ? 3.0 : 3.4
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(stemPath, stemPaint);

    // Halo suave del orbe dorado
    final pulse = (sin(cycle * (effectiveIsPetting ? 5.0 : 2.0)) + 1.0) * 0.5;
    final haloPaint = Paint()
      ..color = const Color(0xFFFFE082).withValues(alpha: effectiveIsPetting ? 0.65 : (0.35 + pulse * 0.20))
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7);
    canvas.drawCircle(Offset(tipX, tipY), orbRadius * (effectiveIsPetting ? 2.1 : 1.65), haloPaint);

    // Orbe dorado luminoso
    final orbPaint = Paint()
      ..color = effectiveIsPetting ? const Color(0xFFFFEB3B) : const Color(0xFFFFE57F);
    canvas.drawCircle(Offset(tipX, tipY), orbRadius + (effectiveIsPetting ? 1.0 : 0.0), orbPaint);

    // Brillo interior blanco suave
    canvas.drawCircle(
      Offset(tipX - orbRadius * 0.25, tipY - orbRadius * 0.25),
      orbRadius * 0.35,
      Paint()..color = Colors.white.withValues(alpha: 0.85),
    );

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

  static void _drawDivineCrown(
    Canvas canvas,
    double t, {
    required bool effectiveIsPetting,
  }) {
    final crestPath = Path();
    final crestPulse = sin(t * 2 * pi * (effectiveIsPetting ? 3.0 : 1.0)) * (effectiveIsPetting ? 6.0 : 3.0);

    crestPath.moveTo(0, -96);
    crestPath.quadraticBezierTo(-12, -120 - crestPulse, -18, -135 - crestPulse);
    crestPath.quadraticBezierTo(-8, -125, 0, -112);
    crestPath.quadraticBezierTo(8, -125, 18, -135 - crestPulse);
    crestPath.quadraticBezierTo(12, -120 - crestPulse, 0, -96);
    crestPath.close();

    final crestPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: [Color(0xFFFFD54F), Color(0xFFFFF9C4)],
      ).createShader(const Rect.fromLTWH(-20, -140, 40, 50));

    canvas.drawPath(crestPath, crestPaint);
  }

  static void _drawSacredForeheadSpiral(Canvas canvas) {
    final spiralPaint = Paint()
      ..color = const Color(0xFFFFD54F).withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    final path = Path();
    path.moveTo(0, -32);
    path.cubicTo(-4, -34, -4, -38, 0, -38);
    path.cubicTo(4, -38, 4, -32, 0, -30);
    canvas.drawPath(path, spiralPaint);
  }

  static void drawForestSpiritOrbs(Canvas canvas, double t, {required bool inFront}) {
    for (int i = 0; i < 3; i++) {
      final angle = (t * 2 * pi) + (i * (2 * pi / 3));
      final sinA = sin(angle);
      final cosA = cos(angle);

      final isFront = sinA >= 0;
      if (isFront != inFront) continue;

      final ox = cosA * 85.0;
      final oy = -20.0 + sinA * 26.0;
      final orbScale = 0.8 + (sinA + 1.0) * 0.25;

      final orbPaint = Paint()
        ..color = const Color(0xFF80E2BF).withValues(alpha: 0.85)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
      canvas.drawCircle(Offset(ox, oy), 6.0 * orbScale, orbPaint);

      final corePaint = Paint()..color = Colors.white;
      canvas.drawCircle(Offset(ox, oy), 3.0 * orbScale, corePaint);
    }
  }
}
