import 'dart:math';
import 'package:flutter/material.dart';
import 'package:lev/features/sanctuary/domain/sanctuary_state.dart';

/// Pintor modular para la colección extendida de 15 accesorios de anime, videojuegos y cultura pop.
/// Mantiene ajuste anatómico para las 6 etapas de Lev, sombras de contacto y reacción emocional C∞.
class LevPopAccessoriesPainter {
  const LevPopAccessoriesPainter._();

  static bool draw(
    Canvas canvas,
    double t,
    LevAccessory accessory, {
    required Offset capPos,
    required double capWidth,
    required double capTilt,
    required Offset crownPos,
    required double crownWidth,
    required double scarfY,
    required double scarfWidth,
    required double scarfCurveDepth,
    required LevGrowthStage growthStage,
    required double joy,
    required double sleep,
    required double sad,
    required double breath,
    required double jumpLagY,
    required double jumpTilt,
    required double anxiousFlutter,
  }) {
    switch (accessory) {
      case LevAccessory.trainerCap:
        _drawTrainerCap(canvas, t, capPos, capWidth, capTilt, joy: joy, sleep: sleep, sad: sad, jumpLagY: jumpLagY, jumpTilt: jumpTilt + anxiousFlutter);
        return true;
      case LevAccessory.wizardHat:
        _drawWizardHat(canvas, t, capPos, capWidth, capTilt, joy: joy, sleep: sleep, sad: sad, jumpLagY: jumpLagY, jumpTilt: jumpTilt + anxiousFlutter);
        return true;
      case LevAccessory.witchBow:
        _drawWitchBow(canvas, t, capPos, capWidth, joy: joy, sleep: sleep, sad: sad, breath: breath, jumpLagY: jumpLagY, jumpTilt: jumpTilt + anxiousFlutter);
        return true;
      case LevAccessory.houseScarf:
        _drawHouseScarf(canvas, t, scarfY, scarfWidth, scarfCurveDepth, joy: joy, sleep: sleep, sad: sad, breath: breath, jumpLagY: jumpLagY, anxiousFlutter: anxiousFlutter);
        return true;
      case LevAccessory.electricEars:
        _drawElectricEars(canvas, t, capPos, capWidth, joy: joy, sleep: sleep, sad: sad, jumpLagY: jumpLagY, jumpTilt: jumpTilt + anxiousFlutter);
        return true;
      case LevAccessory.spiritMask:
        _drawSpiritMask(canvas, t, capPos, capWidth, joy: joy, sleep: sleep, sad: sad, jumpLagY: jumpLagY, jumpTilt: jumpTilt + anxiousFlutter);
        return true;
      case LevAccessory.plumberCap:
        _drawPlumberCap(canvas, t, capPos, capWidth, capTilt, joy: joy, sleep: sleep, sad: sad, jumpLagY: jumpLagY, jumpTilt: jumpTilt + anxiousFlutter);
        return true;
      case LevAccessory.princessCrown:
        _drawPrincessCrown(canvas, t, crownPos, crownWidth, joy: joy, sleep: sleep, sad: sad, breath: breath, jumpLagY: jumpLagY, jumpTilt: jumpTilt + anxiousFlutter);
        return true;
      case LevAccessory.gamerHeadset:
        _drawGamerHeadset(canvas, t, growthStage, capPos, capWidth, joy: joy, sleep: sleep, sad: sad, jumpLagY: jumpLagY, jumpTilt: jumpTilt + anxiousFlutter);
        return true;
      case LevAccessory.explorerBeret:
        _drawExplorerBeret(canvas, t, capPos, capWidth, capTilt, joy: joy, sleep: sleep, sad: sad, jumpLagY: jumpLagY, jumpTilt: jumpTilt + anxiousFlutter);
        return true;
      case LevAccessory.astroHelmet:
        _drawAstroHelmet(canvas, t, growthStage, joy: joy, sleep: sleep, breath: breath, jumpLagY: jumpLagY);
        return true;
      case LevAccessory.catEars:
        _drawCatEars(canvas, t, capPos, capWidth, joy: joy, sleep: sleep, sad: sad, jumpLagY: jumpLagY, jumpTilt: jumpTilt + anxiousFlutter);
        return true;
      case LevAccessory.frogHood:
        _drawFrogHood(canvas, t, capPos, capWidth, joy: joy, sleep: sleep, sad: sad, jumpLagY: jumpLagY, jumpTilt: jumpTilt + anxiousFlutter);
        return true;
      case LevAccessory.flowerCrown:
        _drawFlowerCrown(canvas, t, crownPos, crownWidth, joy: joy, sleep: sleep, sad: sad, breath: breath, jumpLagY: jumpLagY, jumpTilt: jumpTilt + anxiousFlutter);
        return true;
      case LevAccessory.dapperBowtie:
        _drawDapperBowtie(canvas, t, scarfY, scarfWidth, joy: joy, sad: sad, breath: breath, jumpLagY: jumpLagY, jumpTilt: jumpTilt + anxiousFlutter);
        return true;
      default:
        return false;
    }
  }

  static bool drawPreview(Canvas canvas, Size size, LevAccessory accessory, {double t = 0.25}) {
    const capPos = Offset(5, -70);
    const capWidth = 52.0;
    const capTilt = 0.11;
    const crownPos = Offset(5, -62);
    const crownWidth = 48.0;
    const scarfY = 38.0;
    const scarfWidth = 88.0;
    const scarfCurveDepth = 13.0;

    canvas.save();
    canvas.translate(size.width * 0.5, size.height * 0.5);

    switch (accessory) {
      case LevAccessory.trainerCap:
      case LevAccessory.plumberCap:
        canvas.scale(0.90, 0.90);
        canvas.translate(-capPos.dx - 4, -capPos.dy + 6);
        break;
      case LevAccessory.wizardHat:
        canvas.scale(0.72, 0.72);
        canvas.translate(-capPos.dx, -capPos.dy + 18);
        break;
      case LevAccessory.witchBow:
      case LevAccessory.explorerBeret:
      case LevAccessory.frogHood:
        canvas.scale(0.92, 0.92);
        canvas.translate(-capPos.dx, -capPos.dy + 8);
        break;
      case LevAccessory.electricEars:
      case LevAccessory.catEars:
        canvas.scale(0.84, 0.84);
        canvas.translate(-capPos.dx, -capPos.dy + 14);
        break;
      case LevAccessory.spiritMask:
        canvas.scale(1.15, 1.15);
        canvas.translate(-capPos.dx - 16, -capPos.dy - 6);
        break;
      case LevAccessory.houseScarf:
        canvas.scale(0.76, 0.76);
        canvas.translate(0, -scarfY - 6);
        break;
      case LevAccessory.princessCrown:
      case LevAccessory.flowerCrown:
        canvas.scale(1.18, 1.18);
        canvas.translate(-crownPos.dx, -crownPos.dy + 6);
        break;
      case LevAccessory.gamerHeadset:
        canvas.scale(0.56, 0.56);
        canvas.translate(0, 12);
        break;
      case LevAccessory.astroHelmet:
        canvas.scale(0.46, 0.46);
        canvas.translate(0, 8);
        break;
      case LevAccessory.dapperBowtie:
        canvas.scale(1.25, 1.25);
        canvas.translate(0, -scarfY + 12);
        break;
      default:
        canvas.restore();
        return false;
    }

    final drawn = draw(
      canvas,
      t,
      accessory,
      capPos: capPos,
      capWidth: capWidth,
      capTilt: capTilt,
      crownPos: crownPos,
      crownWidth: crownWidth,
      scarfY: scarfY,
      scarfWidth: scarfWidth,
      scarfCurveDepth: scarfCurveDepth,
      growthStage: LevGrowthStage.lev,
      joy: 0.4,
      sleep: 0.0,
      sad: 0.0,
      breath: 0.2,
      jumpLagY: 0.0,
      jumpTilt: 0.0,
      anxiousFlutter: 0.0,
    );
    canvas.restore();
    return drawn;
  }

  // 1. Gorra de Entrenador (Pokémon)
  static void _drawTrainerCap(
    Canvas canvas, double t, Offset capPos, double capWidth, double capTilt, {
    double joy = 0, double sleep = 0, double sad = 0, double jumpLagY = 0, double jumpTilt = 0,
  }) {
    final halfW = capWidth * 0.56;
    final h = capWidth * 0.52;
    canvas.save();
    canvas.translate(capPos.dx, capPos.dy + 6 + jumpLagY * 0.55);
    canvas.rotate(capTilt * 0.6 + jumpTilt + sleep * 0.10 + sad * 0.12);

    // Sombra bajo visera
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(4, 4), width: halfW * 2.2, height: 11),
      Paint()..color = const Color(0x284A1C1C)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );

    // Visera curvada hacia el frente-derecha
    final visor = Path()
      ..moveTo(-halfW * 0.7, 1)
      ..quadraticBezierTo(halfW * 0.4, 9, halfW * 1.45, 2.5)
      ..quadraticBezierTo(halfW * 1.1, -3, halfW * 0.6, -2)
      ..close();
    canvas.drawPath(visor, Paint()..color = const Color(0xFFC63B3B));

    // Copa roja
    final dome = Path()
      ..moveTo(-halfW, 1)
      ..cubicTo(-halfW, -h * 1.08, halfW, -h * 1.08, halfW, 1)
      ..quadraticBezierTo(0, 5, -halfW, 1)
      ..close();
    canvas.drawPath(
      dome,
      Paint()..shader = const LinearGradient(
        begin: Alignment.topLeft, end: Alignment.bottomRight,
        colors: [Color(0xFFEF5350), Color(0xFFC62828)],
      ).createShader(Rect.fromLTWH(-halfW, -h, halfW * 2, h + 6)),
    );

    // Panel frontal blanco + emblema verde en arco
    final frontPanel = Path()
      ..moveTo(-halfW * 0.52, 1.5)
      ..quadraticBezierTo(0, -h * 0.92, halfW * 0.52, 1.5)
      ..quadraticBezierTo(0, 4, -halfW * 0.52, 1.5)
      ..close();
    canvas.drawPath(frontPanel, Paint()..color = const Color(0xFFFFFBF5));
    canvas.drawArc(
      Rect.fromCenter(center: Offset(0, -h * 0.22), width: halfW * 0.62, height: h * 0.42),
      pi, pi, false,
      Paint()..color = const Color(0xFF4CAF50)..strokeWidth = 2.6..strokeCap = StrokeCap.round..style = PaintingStyle.stroke,
    );
    canvas.drawCircle(Offset(0, -h * 0.98), 3.0, Paint()..color = const Color(0xFFB71C1C));
    canvas.restore();
  }

  // 2. Sombrero Mágico (Harry Potter / Hechicero)
  static void _drawWizardHat(
    Canvas canvas, double t, Offset capPos, double capWidth, double capTilt, {
    double joy = 0, double sleep = 0, double sad = 0, double jumpLagY = 0, double jumpTilt = 0,
  }) {
    final cycle = t * 2 * pi;
    final brimW = capWidth * 1.80;
    final coneW = capWidth * 1.05;
    final coneH = capWidth * 1.15;
    final tipSway = sin(cycle) * (3.0 + joy * 3.5);

    canvas.save();
    canvas.translate(capPos.dx, capPos.dy + 6 + jumpLagY * 0.65);
    canvas.rotate(capTilt * 0.5 + jumpTilt + sleep * 0.12 + sad * 0.12);

    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 5), width: brimW * 0.88, height: 13),
      Paint()..color = const Color(0x2A231942)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );

    // Ala ancha ondulada
    final brimRect = Rect.fromCenter(center: const Offset(0, 1), width: brimW, height: brimW * 0.26);
    canvas.drawOval(
      brimRect,
      Paint()..shader = const LinearGradient(
        colors: [Color(0xFF5E548E), Color(0xFF3A305E)],
      ).createShader(brimRect),
    );

    // Cono alto y doblado en la punta
    final cone = Path()
      ..moveTo(-coneW * 0.5, 0)
      ..cubicTo(-coneW * 0.42, -coneH * 0.55, -coneW * 0.08, -coneH * 0.95, coneW * 0.34 + tipSway, -coneH)
      ..cubicTo(coneW * 0.16 + tipSway * 0.5, -coneH * 0.60, coneW * 0.48, -coneH * 0.30, coneW * 0.5, 0)
      ..quadraticBezierTo(0, 5, -coneW * 0.5, 0)
      ..close();
    canvas.drawPath(
      cone,
      Paint()..shader = const LinearGradient(
        begin: Alignment.topLeft, end: Alignment.bottomRight,
        colors: [Color(0xFF7064A6), Color(0xFF473B75), Color(0xFF2D244D)],
      ).createShader(Rect.fromLTWH(-coneW * 0.5, -coneH, coneW * 1.2, coneH + 8)),
    );

    // Cinta dorada con hebilla
    canvas.drawPath(
      Path()..moveTo(-coneW * 0.48, -2)..quadraticBezierTo(0, 3.5, coneW * 0.48, -2),
      Paint()..color = const Color(0xFFE8B443)..strokeWidth = 5.0..strokeCap = StrokeCap.round..style = PaintingStyle.stroke,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromCenter(center: const Offset(0, 0.5), width: 9, height: 7), const Radius.circular(1.5)),
      Paint()..color = const Color(0xFFFFE57F)..style = PaintingStyle.stroke..strokeWidth = 1.6,
    );

    // Estrellitas doradas titilantes en el cono
    final twinkle = 0.65 + sin(cycle * 2.0) * 0.35;
    final starP = Paint()..color = const Color(0xFFFFE57F).withValues(alpha: twinkle);
    canvas.drawCircle(Offset(-coneW * 0.12, -coneH * 0.38), 2.0, starP);
    canvas.drawCircle(Offset(coneW * 0.14, -coneH * 0.62), 1.6, starP);
    canvas.drawCircle(Offset(coneW * 0.24 + tipSway * 0.6, -coneH * 0.85), 1.4, starP);
    canvas.restore();
  }

  // 3. Lazo de Brujita (Kiki / Studio Ghibli)
  static void _drawWitchBow(
    Canvas canvas, double t, Offset capPos, double capWidth, {
    double joy = 0, double sleep = 0, double sad = 0, double breath = 0, double jumpLagY = 0, double jumpTilt = 0,
  }) {
    final cycle = t * 2 * pi;
    final wingW = capWidth * 0.62;
    final wingH = capWidth * 0.44;
    final bounce = sin(cycle) * (0.05 + joy * 0.08) - sad * 0.16;

    canvas.save();
    canvas.translate(capPos.dx, capPos.dy + 4 + jumpLagY * 0.65);
    canvas.rotate(jumpTilt * 0.7);

    // Sombra bajo el lazo
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 6), width: wingW * 1.9, height: 10),
      Paint()..color = const Color(0x246B1E28)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );

    final bowGrad = const LinearGradient(
      begin: Alignment.topCenter, end: Alignment.bottomCenter,
      colors: [Color(0xFFE55353), Color(0xFFB72C33)],
    );

    for (final side in [-1.0, 1.0]) {
      canvas.save();
      canvas.rotate(side * (-0.18 + bounce));
      final loop = Path()
        ..moveTo(0, 0)
        ..cubicTo(side * wingW * 0.45, -wingH * 0.95, side * wingW * 1.15, -wingH * 0.72, side * wingW * 1.05, 0)
        ..cubicTo(side * wingW * 1.10, wingH * 0.62, side * wingW * 0.42, wingH * 0.55, 0, 2)
        ..close();
      canvas.drawPath(loop, Paint()..shader = bowGrad.createShader(Rect.fromLTWH(-wingW, -wingH, wingW * 2, wingH * 2)));
      // Pliegue interno del lazo
      canvas.drawLine(
        Offset(side * 4, 0), Offset(side * wingW * 0.52, -2),
        Paint()..color = const Color(0xFF8C1D24).withValues(alpha: 0.45)..strokeWidth = 1.6..strokeCap = StrokeCap.round,
      );
      canvas.restore();
    }

    // Nudo central acolchado
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromCenter(center: const Offset(0, 1), width: 12, height: 11), const Radius.circular(5)),
      Paint()..color = const Color(0xFFD63B40),
    );
    canvas.restore();
  }

  // 4. Bufanda Mágica (Harry Potter - vino y oro)
  static void _drawHouseScarf(
    Canvas canvas, double t, double scarfY, double scarfWidth, double scarfCurveDepth, {
    double joy = 0, double sleep = 0, double sad = 0, double breath = 0, double jumpLagY = 0, double anxiousFlutter = 0,
  }) {
    final cycle = t * 2 * pi;
    final halfW = scarfWidth * 0.5;
    final y = scarfY + jumpLagY * 0.35 - sad * 1.5;
    final curve = scarfCurveDepth + sin(cycle) * 1.3 * breath;
    final flutter = sin(cycle + 0.4) * (2.6 + joy * 4.0) + anxiousFlutter * 18.0;
    final thickness = (scarfWidth * 0.19).clamp(11.0, 16.0);

    // Sombra de contacto
    canvas.drawPath(
      Path()..moveTo(-halfW + 3, y + 3)..quadraticBezierTo(0, y + curve + 5, halfW - 3, y + 3),
      Paint()..color = const Color(0x2D3B1219)..strokeWidth = thickness + 2..strokeCap = StrokeCap.round..style = PaintingStyle.stroke..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.5),
    );

    // Extremo colgante a rayas vino y oro
    final tx = halfW * 0.34;
    final ty = y + curve * 0.65;
    final tLen = (scarfWidth * 0.34).clamp(20.0, 30.0);
    final tail = Path()
      ..moveTo(tx - 6, ty)
      ..quadraticBezierTo(tx - 2 + flutter * 0.4, ty + tLen * 0.5, tx + flutter, ty + tLen + jumpLagY)
      ..lineTo(tx + 12 + flutter, ty + tLen - 1 + jumpLagY)
      ..quadraticBezierTo(tx + 9 + flutter * 0.4, ty + tLen * 0.45, tx + 7, ty - 1)
      ..close();
    canvas.drawPath(tail, Paint()..color = const Color(0xFF8E2430));
    // Rayas doradas en el extremo
    final goldStripe = Paint()..color = const Color(0xFFF0BE42)..strokeWidth = 3.2..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(tx - 1 + flutter * 0.45, ty + tLen * 0.38), Offset(tx + 9 + flutter * 0.45, ty + tLen * 0.35), goldStripe);
    canvas.drawLine(Offset(tx + flutter * 0.80, ty + tLen * 0.74), Offset(tx + 11 + flutter * 0.80, ty + tLen * 0.71), goldStripe);

    // Banda curva principal vino
    final band = Path()..moveTo(-halfW, y)..quadraticBezierTo(0, y + curve, halfW, y);
    canvas.drawPath(
      band,
      Paint()..color = const Color(0xFF8E2430)..strokeWidth = thickness..strokeCap = StrokeCap.round..style = PaintingStyle.stroke,
    );

    // Rayas doradas siguiendo el cuello
    for (final u in [0.22, 0.50, 0.78]) {
      final px = -halfW + u * scarfWidth;
      final py = y + 4 * u * (1 - u) * (curve * 0.5);
      canvas.drawLine(
        Offset(px, py - thickness * 0.38),
        Offset(px, py + thickness * 0.38),
        Paint()..color = const Color(0xFFF0BE42)..strokeWidth = 4.2..strokeCap = StrokeCap.round,
      );
    }
  }

  // 5. Orejitas Rayo (Pikachu)
  static void _drawElectricEars(
    Canvas canvas, double t, Offset capPos, double capWidth, {
    double joy = 0, double sleep = 0, double sad = 0, double jumpLagY = 0, double jumpTilt = 0,
  }) {
    final cycle = t * 2 * pi;
    final earLen = capWidth * 0.76;
    final spread = capWidth * 0.32;

    canvas.save();
    canvas.translate(capPos.dx, capPos.dy + 6 + jumpLagY * 0.6);

    for (final side in [-1.0, 1.0]) {
      final wiggle = sin(cycle * 2.0 + side) * (0.04 + joy * 0.10);
      final droop = sad * 0.42 + sleep * 0.25;
      canvas.save();
      canvas.translate(side * spread, 0);
      canvas.rotate(side * (0.42 + droop) + wiggle + jumpTilt);

      final ear = Path()
        ..moveTo(-5.5, 4)
        ..cubicTo(-7.5, -earLen * 0.45, -3.5, -earLen * 0.92, 0, -earLen)
        ..cubicTo(3.5, -earLen * 0.92, 7.5, -earLen * 0.45, 5.5, 4)
        ..close();

      canvas.save();
      canvas.clipPath(ear);
      canvas.drawPath(ear, Paint()..color = const Color(0xFFFFD54F));
      // Punta negra clásica
      canvas.drawRect(Rect.fromLTWH(-10, -earLen - 2, 20, earLen * 0.34), Paint()..color = const Color(0xFF2D3136));
      canvas.restore();

      canvas.restore();
    }
    canvas.restore();
  }

  // 6. Máscara Kitsune (Demon Slayer / Espíritu del Bosque) llevada de lado
  static void _drawSpiritMask(
    Canvas canvas, double t, Offset capPos, double capWidth, {
    double joy = 0, double sleep = 0, double sad = 0, double jumpLagY = 0, double jumpTilt = 0,
  }) {
    final cycle = t * 2 * pi;
    final s = (capWidth / 52.0).clamp(0.65, 1.05);
    canvas.save();
    canvas.translate(capPos.dx + capWidth * 0.42, capPos.dy + 12 + jumpLagY * 0.5);
    canvas.rotate(0.42 + sin(cycle) * 0.04 + jumpTilt);
    canvas.scale(s, s);

    // Sombra
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 3), width: 26, height: 24),
      Paint()..color = const Color(0x2837474F)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );

    // Silueta zorrito blanco crema
    final mask = Path()
      ..moveTo(-11, -12) // oreja izq
      ..lineTo(-5, -6)
      ..lineTo(5, -6)
      ..lineTo(11, -12) // oreja der
      ..lineTo(12, 2)
      ..quadraticBezierTo(0, 16, -12, 2)
      ..close();
    canvas.drawPath(mask, Paint()..color = const Color(0xFFFFFBF5));
    canvas.drawPath(mask, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.2..color = const Color(0xFFD7CCC8));

    // Marcas carmesí tradicionales kitsune
    final red = Paint()..color = const Color(0xFFD64545)..strokeWidth = 1.6..strokeCap = StrokeCap.round..style = PaintingStyle.stroke;
    canvas.drawLine(const Offset(-9, -8), const Offset(-7, -5), red);
    canvas.drawLine(const Offset(9, -8), const Offset(7, -5), red);
    // Ojitos cerrados serenos de la máscara
    final eyeP = Paint()..color = const Color(0xFF263238)..strokeWidth = 1.5..strokeCap = StrokeCap.round..style = PaintingStyle.stroke;
    canvas.drawArc(const Rect.fromLTWH(-8, -1, 5.5, 4), 0.2, pi - 0.4, false, eyeP);
    canvas.drawArc(const Rect.fromLTWH(2.5, -1, 5.5, 4), 0.2, pi - 0.4, false, eyeP);
    // Bigotitos rojos en las mejillas
    canvas.drawLine(const Offset(-9, 4), const Offset(-5, 5), red..strokeWidth = 1.2);
    canvas.drawLine(const Offset(9, 4), const Offset(5, 5), red);
    canvas.restore();
  }

  // 7. Gorra "L" de Lev (homenaje Super Mario)
  static void _drawPlumberCap(
    Canvas canvas, double t, Offset capPos, double capWidth, double capTilt, {
    double joy = 0, double sleep = 0, double sad = 0, double jumpLagY = 0, double jumpTilt = 0,
  }) {
    final halfW = capWidth * 0.58;
    final h = capWidth * 0.54;
    canvas.save();
    canvas.translate(capPos.dx, capPos.dy + 6 + jumpLagY * 0.6);
    canvas.rotate(capTilt * 0.5 + jumpTilt + sleep * 0.10 + sad * 0.12);

    canvas.drawOval(
      Rect.fromCenter(center: const Offset(3, 5), width: halfW * 2.2, height: 11),
      Paint()..color = const Color(0x28541A1A)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );

    // Visera roja
    final visor = Path()
      ..moveTo(-halfW * 0.75, 1)
      ..quadraticBezierTo(halfW * 0.35, 9, halfW * 1.42, 2)
      ..quadraticBezierTo(halfW * 0.9, -2.5, halfW * 0.5, -1)
      ..close();
    canvas.drawPath(visor, Paint()..color = const Color(0xFFB72424));

    // Copa abultada roja
    final dome = Path()
      ..moveTo(-halfW, 1)
      ..cubicTo(-halfW * 1.12, -h * 1.12, halfW * 1.05, -h * 1.12, halfW, 1)
      ..quadraticBezierTo(0, 5.5, -halfW, 1)
      ..close();
    canvas.drawPath(
      dome,
      Paint()..shader = const LinearGradient(
        begin: Alignment.topLeft, end: Alignment.bottomRight,
        colors: [Color(0xFFF04E4E), Color(0xFFC62828)],
      ).createShader(Rect.fromLTWH(-halfW, -h, halfW * 2, h + 6)),
    );

    // Medallón blanco con "L" verde de Lev
    final badgeCenter = Offset(0, -h * 0.44);
    canvas.drawCircle(badgeCenter, halfW * 0.34, Paint()..color = Colors.white);
    final lPath = Path()
      ..moveTo(badgeCenter.dx - 3.2, badgeCenter.dy - 4.5)
      ..lineTo(badgeCenter.dx - 3.2, badgeCenter.dy + 3.8)
      ..lineTo(badgeCenter.dx + 4.0, badgeCenter.dy + 3.8);
    canvas.drawPath(
      lPath,
      Paint()..color = const Color(0xFF4CAF50)..strokeWidth = 2.6..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..style = PaintingStyle.stroke,
    );
    canvas.restore();
  }

  // 8. Corona Real (Princesa Peach / Zelda)
  static void _drawPrincessCrown(
    Canvas canvas, double t, Offset crownPos, double crownWidth, {
    double joy = 0, double sleep = 0, double sad = 0, double breath = 0, double jumpLagY = 0, double jumpTilt = 0,
  }) {
    final halfW = crownWidth * 0.42;
    final h = crownWidth * 0.42;
    canvas.save();
    canvas.translate(crownPos.dx, crownPos.dy - 2 + jumpLagY * 0.6 - sin(t * 2 * pi) * breath);
    canvas.rotate(jumpTilt * 0.8 + sad * 0.08);

    // Halo suave
    canvas.drawCircle(
      Offset(0, -h * 0.4), halfW * 1.2,
      Paint()..color = const Color(0xFFFFE082).withValues(alpha: 0.28 + joy * 0.16)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
    );

    // Cuerpo de la corona de 3 puntas
    final crown = Path()
      ..moveTo(-halfW, 2)
      ..lineTo(-halfW * 1.08, -h * 0.82)
      ..lineTo(-halfW * 0.42, -h * 0.38)
      ..lineTo(0, -h * 1.10)
      ..lineTo(halfW * 0.42, -h * 0.38)
      ..lineTo(halfW * 1.08, -h * 0.82)
      ..lineTo(halfW, 2)
      ..quadraticBezierTo(0, 5.5, -halfW, 2)
      ..close();
    canvas.drawPath(
      crown,
      Paint()..shader = const LinearGradient(
        begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: [Color(0xFFFFE57F), Color(0xFFE5A935)],
      ).createShader(Rect.fromLTWH(-halfW, -h * 1.1, halfW * 2, h * 1.3)),
    );

    // Bolitas en las 3 puntas
    final gold = Paint()..color = const Color(0xFFFFD54F);
    canvas.drawCircle(Offset(-halfW * 1.08, -h * 0.84), 2.5, gold);
    canvas.drawCircle(Offset(0, -h * 1.12), 3.0, gold);
    canvas.drawCircle(Offset(halfW * 1.08, -h * 0.84), 2.5, gold);

    // Gemas rosada central y celestes laterales
    canvas.drawOval(Rect.fromCenter(center: Offset(0, -h * 0.28), width: 5.5, height: 7.0), Paint()..color = const Color(0xFFF06292));
    canvas.drawCircle(Offset(-halfW * 0.56, -h * 0.18), 2.3, Paint()..color = const Color(0xFF4FC3F7));
    canvas.drawCircle(Offset(halfW * 0.56, -h * 0.18), 2.3, Paint()..color = const Color(0xFF4FC3F7));
    canvas.restore();
  }

  // 9. Audífonos Lo-Fi / Gamer con aro acolchado y notitas flotantes
  static void _drawGamerHeadset(
    Canvas canvas, double t, LevGrowthStage stage, Offset capPos, double capWidth, {
    double joy = 0, double sleep = 0, double sad = 0, double jumpLagY = 0, double jumpTilt = 0,
  }) {
    final cycle = t * 2 * pi;
    final sideX = stage == LevGrowthStage.seed ? 29.0 : (stage == LevGrowthStage.germinating ? 41.0 : (stage == LevGrowthStage.sprout ? 48.0 : 55.0));
    final earY = stage == LevGrowthStage.seed ? 2.0 : -4.0;
    final bandTopY = capPos.dy - 14.0;

    canvas.save();
    canvas.translate(0, jumpLagY * 0.35);
    canvas.rotate(jumpTilt * 0.35);

    // Diadema curva superior acolchada
    final band = Path()
      ..moveTo(-sideX, earY)
      ..cubicTo(-sideX, bandTopY, sideX, bandTopY, sideX, earY);
    canvas.drawPath(
      band,
      Paint()..color = const Color(0xFF4C7D68)..strokeWidth = 6.5..strokeCap = StrokeCap.round..style = PaintingStyle.stroke,
    );
    canvas.drawPath(
      band,
      Paint()..color = const Color(0xFF9AD4B8)..strokeWidth = 2.0..strokeCap = StrokeCap.round..style = PaintingStyle.stroke,
    );

    // Almohadillas laterales con aro LED pastel
    final ledAlpha = 0.65 + sin(cycle * 2.0) * 0.35;
    for (final side in [-1.0, 1.0]) {
      final cx = side * sideX;
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(cx - side * 3, earY), width: 10, height: 24), const Radius.circular(6)),
        Paint()..color = const Color(0xFFFFF8EE),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(cx + side * 2, earY), width: 12, height: 22), const Radius.circular(6)),
        Paint()..color = const Color(0xFF5A947B),
      );
      canvas.drawCircle(
        Offset(cx + side * 3, earY),
        4.2,
        Paint()..style = PaintingStyle.stroke..strokeWidth = 1.8..color = const Color(0xFFFFE082).withValues(alpha: ledAlpha),
      );
    }

    // Notitas musicales flotantes al ritmo lo-fi cuando está feliz o tranquilo
    if (sleep < 0.5) {
      final phase = (t) % 1.0;
      final nx = sideX + 12 + sin(phase * 2 * pi) * 5;
      final ny = earY - 10 - phase * 26;
      final alpha = sin(phase * pi) * (0.65 + joy * 0.30);
      final noteP = Paint()..color = const Color(0xFF7A9A60).withValues(alpha: alpha);
      canvas.drawCircle(Offset(nx, ny), 3.0, noteP);
      canvas.drawLine(Offset(nx + 2.5, ny), Offset(nx + 2.5, ny - 10), noteP..strokeWidth = 1.6);
      canvas.drawLine(Offset(nx + 2.5, ny - 10), Offset(nx + 7.5, ny - 8), noteP);
    }
    canvas.restore();
  }

  // 10. Boina de Artista / Explorador (Animal Crossing / Cozy)
  static void _drawExplorerBeret(
    Canvas canvas, double t, Offset capPos, double capWidth, double capTilt, {
    double joy = 0, double sleep = 0, double sad = 0, double jumpLagY = 0, double jumpTilt = 0,
  }) {
    final w = capWidth * 1.48;
    final h = capWidth * 0.58;
    canvas.save();
    canvas.translate(capPos.dx - 2, capPos.dy + 5 + jumpLagY * 0.55);
    canvas.rotate(-0.16 + jumpTilt + sleep * 0.10 + sad * 0.12);

    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 5), width: w * 0.85, height: 11),
      Paint()..color = const Color(0x264E342E)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );

    // Boina mullida color terracota-canela
    final beret = Path()
      ..moveTo(-w * 0.45, 2)
      ..cubicTo(-w * 0.72, -h * 0.45, -w * 0.38, -h * 1.08, 0, -h * 0.96)
      ..cubicTo(w * 0.45, -h * 1.05, w * 0.68, -h * 0.38, w * 0.46, 2)
      ..quadraticBezierTo(0, 6.5, -w * 0.45, 2)
      ..close();
    canvas.drawPath(
      beret,
      Paint()..shader = const LinearGradient(
        begin: Alignment.topLeft, end: Alignment.bottomRight,
        colors: [Color(0xFFD98A6C), Color(0xFFB5664C), Color(0xFF944D38)],
      ).createShader(Rect.fromLTWH(-w * 0.6, -h, w * 1.2, h + 8)),
    );

    // Rabito tierno arriba de la boina
    canvas.drawPath(
      Path()..moveTo(0, -h * 0.94)..quadraticBezierTo(2, -h * 1.25, 6, -h * 1.18),
      Paint()..color = const Color(0xFF8C4632)..strokeWidth = 2.8..strokeCap = StrokeCap.round..style = PaintingStyle.stroke,
    );
    canvas.restore();
  }

  // 11. Casco Espacial translúcido con mini planeta orbitando
  static void _drawAstroHelmet(
    Canvas canvas, double t, LevGrowthStage stage, {
    double joy = 0, double sleep = 0, double breath = 0, double jumpLagY = 0,
  }) {
    final cycle = t * 2 * pi;
    final r = stage == LevGrowthStage.seed ? 44.0 : (stage == LevGrowthStage.germinating ? 58.0 : (stage == LevGrowthStage.sprout ? 68.0 : 78.0));
    final cy = stage == LevGrowthStage.seed ? -4.0 : -12.0;

    canvas.save();
    canvas.translate(0, cy + jumpLagY * 0.2);

    // Aro metálico inferior del traje
    canvas.drawArc(
      Rect.fromCenter(center: Offset(0, r * 0.72), width: r * 1.25, height: 18),
      0.1, pi - 0.2, false,
      Paint()..color = const Color(0xFFE0E7EC)..strokeWidth = 6.5..strokeCap = StrokeCap.round..style = PaintingStyle.stroke,
    );

    // Burbuja de cristal espacial
    final domeRect = Rect.fromCircle(center: Offset.zero, radius: r);
    canvas.drawCircle(
      Offset.zero, r,
      Paint()..shader = RadialGradient(
        center: const Alignment(-0.35, -0.35),
        colors: [
          Colors.white.withValues(alpha: 0.24),
          const Color(0xFFB3E5FC).withValues(alpha: 0.12),
          const Color(0xFF81D4FA).withValues(alpha: 0.26),
        ],
      ).createShader(domeRect),
    );
    canvas.drawCircle(
      Offset.zero, r,
      Paint()..style = PaintingStyle.stroke..strokeWidth = 2.0..color = Colors.white.withValues(alpha: 0.72),
    );

    // Arco de reflejo brillante del cristal
    canvas.drawArc(
      Rect.fromCircle(center: Offset.zero, radius: r * 0.84),
      -2.45, 0.85, false,
      Paint()..style = PaintingStyle.stroke..strokeCap = StrokeCap.round..strokeWidth = 3.8..color = Colors.white.withValues(alpha: 0.78),
    );

    // Mini planeta con anillo orbitando el casco (bucle C∞)
    final px = cos(cycle) * (r + 10);
    final py = sin(cycle) * (r * 0.35) - r * 0.35;
    canvas.save();
    canvas.translate(px, py);
    canvas.rotate(-0.3);
    canvas.drawCircle(Offset.zero, 5.0, Paint()..color = const Color(0xFFF4A28C));
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 16, height: 5),
      Paint()..style = PaintingStyle.stroke..strokeWidth = 1.4..color = const Color(0xFFFFE082),
    );
    canvas.restore();

    canvas.restore();
  }

  // 12. Orejitas de Gato acolchadas que se mueven con caricias
  static void _drawCatEars(
    Canvas canvas, double t, Offset capPos, double capWidth, {
    double joy = 0, double sleep = 0, double sad = 0, double jumpLagY = 0, double jumpTilt = 0,
  }) {
    final cycle = t * 2 * pi;
    final spread = capWidth * 0.42;
    final size = capWidth * 0.40;

    canvas.save();
    canvas.translate(capPos.dx, capPos.dy + 10 + jumpLagY * 0.45);

    for (final side in [-1.0, 1.0]) {
      final twitch = sin(cycle * 2.0 + side) * (0.04 + joy * 0.14);
      canvas.save();
      canvas.translate(side * spread, 0);
      canvas.rotate(side * (0.36 + sad * 0.28 + sleep * 0.14) + twitch + jumpTilt);

      final outer = Path()
        ..moveTo(-size * 0.55, 4)
        ..quadraticBezierTo(-size * 0.42, -size * 0.78, 0, -size)
        ..quadraticBezierTo(size * 0.42, -size * 0.78, size * 0.55, 4)
        ..close();
      canvas.drawPath(outer, Paint()..color = const Color(0xFFFFF6EA));
      canvas.drawPath(outer, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.2..color = const Color(0xFFE6D5C3));

      final inner = Path()
        ..moveTo(-size * 0.30, 2)
        ..quadraticBezierTo(-size * 0.22, -size * 0.48, 0, -size * 0.64)
        ..quadraticBezierTo(size * 0.22, -size * 0.48, size * 0.30, 2)
        ..close();
      canvas.drawPath(inner, Paint()..color = const Color(0xFFFFB5C2));
      canvas.restore();
    }
    canvas.restore();
  }

  // 13. Gorrito de Rana matcha con ojitos curiosos
  static void _drawFrogHood(
    Canvas canvas, double t, Offset capPos, double capWidth, {
    double joy = 0, double sleep = 0, double sad = 0, double jumpLagY = 0, double jumpTilt = 0,
  }) {
    final halfW = capWidth * 0.56;
    final h = capWidth * 0.44;
    canvas.save();
    canvas.translate(capPos.dx, capPos.dy + 7 + jumpLagY * 0.5);
    canvas.rotate(jumpTilt * 0.6 + sad * 0.08);

    // Sombra suave
    canvas.drawPath(
      Path()..moveTo(-halfW, 4)..quadraticBezierTo(0, 9, halfW, 4),
      Paint()..color = const Color(0x262B5434)..strokeWidth = 8..strokeCap = StrokeCap.round..style = PaintingStyle.stroke..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );

    // Gorrito verde matcha curvo
    final hood = Path()
      ..moveTo(-halfW, 2)
      ..cubicTo(-halfW, -h * 1.05, halfW, -h * 1.05, halfW, 2)
      ..quadraticBezierTo(0, 6.5, -halfW, 2)
      ..close();
    canvas.drawPath(hood, Paint()..color = const Color(0xFF7BB369));

    // Dos ojitos saltones de ranita arriba
    for (final side in [-1.0, 1.0]) {
      final ex = side * halfW * 0.52;
      final ey = -h * 0.72;
      canvas.drawCircle(Offset(ex, ey), 8.2, Paint()..color = const Color(0xFF7BB369));
      canvas.drawCircle(Offset(ex, ey), 5.6, Paint()..color = Colors.white);
      if (sleep > 0.5) {
        canvas.drawLine(Offset(ex - 3, ey), Offset(ex + 3, ey), Paint()..color = const Color(0xFF1E3A24)..strokeWidth = 1.6..strokeCap = StrokeCap.round);
      } else {
        canvas.drawCircle(Offset(ex, ey), 3.0, Paint()..color = const Color(0xFF1E3A24));
        canvas.drawCircle(Offset(ex - 1.1, ey - 1.1), 1.1, Paint()..color = Colors.white);
      }
      // Chapita rosada de la ranita
      canvas.drawOval(Rect.fromCenter(center: Offset(ex * 1.18, -h * 0.25), width: 6, height: 3.5), Paint()..color = const Color(0xFFFFB5C2).withValues(alpha: 0.7));
    }
    canvas.restore();
  }

  // 14. Corona de Flores silvestres tejidas
  static void _drawFlowerCrown(
    Canvas canvas, double t, Offset crownPos, double crownWidth, {
    double joy = 0, double sleep = 0, double sad = 0, double breath = 0, double jumpLagY = 0, double jumpTilt = 0,
  }) {
    final halfW = crownWidth * 0.54;
    canvas.save();
    canvas.translate(crownPos.dx, crownPos.dy + 2 + jumpLagY * 0.5 - sin(t * 2 * pi) * breath);
    canvas.rotate(jumpTilt * 0.6);

    // Tallito trenzado verde
    canvas.drawPath(
      Path()..moveTo(-halfW, 2)..quadraticBezierTo(0, 7.5, halfW, 2),
      Paint()..color = const Color(0xFF5D9457)..strokeWidth = 3.2..strokeCap = StrokeCap.round..style = PaintingStyle.stroke,
    );

    // 5 florecitas botánicas a lo largo de la corona
    const colors = [
      Color(0xFFFFB7C5), // sakura
      Color(0xFFFFF59D), // botón de oro
      Color(0xFFFFFFFF), // margarita
      Color(0xFFC5B4E3), // lavanda
      Color(0xFFFFCCBC), // durazno
    ];
    for (int i = 0; i < 5; i++) {
      final u = i / 4.0;
      final fx = -halfW * 0.88 + u * (halfW * 1.76);
      final fy = 2.0 + 4 * u * (1 - u) * 3.0;
      final petalP = Paint()..color = colors[i];
      for (int p = 0; p < 5; p++) {
        final a = p * 2 * pi / 5;
        canvas.drawCircle(Offset(fx + cos(a) * 3.4, fy + sin(a) * 3.4), 2.8, petalP);
      }
      canvas.drawCircle(Offset(fx, fy), 2.2, Paint()..color = const Color(0xFFFFD54F));
    }
    canvas.restore();
  }

  // 15. Corbatín de Gala coral con nudo dorado
  static void _drawDapperBowtie(
    Canvas canvas, double t, double scarfY, double scarfWidth, {
    double joy = 0, double sad = 0, double breath = 0, double jumpLagY = 0, double jumpTilt = 0,
  }) {
    final s = (scarfWidth / 88.0).clamp(0.55, 1.05) * (1.0 + joy * 0.08);
    canvas.save();
    canvas.translate(0, scarfY - 12 + jumpLagY * 0.35);
    canvas.rotate(jumpTilt * 0.4 + sin(t * 2 * pi) * 0.03 * joy);
    canvas.scale(s, s);

    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 3), width: 32, height: 14),
      Paint()..color = const Color(0x265E2129)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.5),
    );

    final bowPaint = Paint()..shader = const LinearGradient(
      colors: [Color(0xFFF07167), Color(0xFFD1495B)],
    ).createShader(const Rect.fromLTWH(-16, -9, 32, 18));

    for (final side in [-1.0, 1.0]) {
      final wing = Path()
        ..moveTo(0, 0)
        ..lineTo(side * 15, -8.5)
        ..quadraticBezierTo(side * 18, 0, side * 15, 8.5)
        ..close();
      canvas.drawPath(wing, bowPaint);
    }

    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: 7.5, height: 8.5), const Radius.circular(3.5)),
      Paint()..color = const Color(0xFFFFD166),
    );
    canvas.restore();
  }
}
