import 'dart:math';
import 'package:flutter/material.dart';
import 'package:lev/features/sanctuary/domain/sanctuary_state.dart';
import 'lev_pop_accessories_painter.dart';

/// Geometría anatómica por etapa para que cada accesorio abrace la curva real de Lev
/// en todas sus 6 etapas (Semilla → Espíritu del Bosque) sin flotar ni tapar su rostro.
class _StageFit {
  final Offset sakuraPos;
  final double sakuraScale;
  final Offset cloverPos;
  final double cloverScale;
  final double scarfY;
  final double scarfWidth;
  final double scarfCurveDepth;
  final Offset capPos;
  final double capWidth;
  final double capTilt;
  final Offset crownPos;
  final double crownWidth;

  const _StageFit({
    required this.sakuraPos,
    required this.sakuraScale,
    required this.cloverPos,
    required this.cloverScale,
    required this.scarfY,
    required this.scarfWidth,
    required this.scarfCurveDepth,
    required this.capPos,
    required this.capWidth,
    required this.capTilt,
    required this.crownPos,
    required this.crownWidth,
  });

  static _StageFit forStage(LevGrowthStage stage) {
    switch (stage) {
      case LevGrowthStage.seed:
        return const _StageFit(
          sakuraPos: Offset(19, -18),
          sakuraScale: 0.72,
          cloverPos: Offset(8, -42),
          cloverScale: 0.75,
          scarfY: 16,
          scarfWidth: 46,
          scarfCurveDepth: 7,
          capPos: Offset(8, -32),
          capWidth: 32,
          capTilt: 0.14,
          crownPos: Offset(7, -30),
          crownWidth: 28,
        );
      case LevGrowthStage.germinating:
        return const _StageFit(
          sakuraPos: Offset(25, -24),
          sakuraScale: 0.84,
          cloverPos: Offset(-16, -34),
          cloverScale: 0.82,
          scarfY: 26,
          scarfWidth: 64,
          scarfCurveDepth: 10,
          capPos: Offset(4, -44),
          capWidth: 42,
          capTilt: 0.10,
          crownPos: Offset(4, -40),
          crownWidth: 36,
        );
      case LevGrowthStage.sprout:
        return const _StageFit(
          sakuraPos: Offset(29, -34),
          sakuraScale: 0.92,
          cloverPos: Offset(-22, -40),
          cloverScale: 0.88,
          scarfY: 32,
          scarfWidth: 74,
          scarfCurveDepth: 11,
          capPos: Offset(2, -54),
          capWidth: 46,
          capTilt: 0.10,
          crownPos: Offset(0, -48),
          crownWidth: 42,
        );
      case LevGrowthStage.bud:
        return const _StageFit(
          sakuraPos: Offset(31, -44),
          sakuraScale: 0.98,
          cloverPos: Offset(-24, -48),
          cloverScale: 0.95,
          scarfY: 36,
          scarfWidth: 82,
          scarfCurveDepth: 12,
          capPos: Offset(3, -64),
          capWidth: 50,
          capTilt: 0.10,
          crownPos: Offset(2, -56),
          crownWidth: 46,
        );
      case LevGrowthStage.lev:
      case LevGrowthStage.forestSpirit:
        return const _StageFit(
          sakuraPos: Offset(32, -48),
          sakuraScale: 1.04,
          cloverPos: Offset(-24, -52),
          cloverScale: 1.0,
          scarfY: 38,
          scarfWidth: 88,
          scarfCurveDepth: 13,
          capPos: Offset(5, -70),
          capWidth: 52,
          capTilt: 0.11,
          crownPos: Offset(5, -62),
          crownWidth: 48,
        );
    }
  }
}

/// Dibujador vivo de accesorios botánicos y de abrigo para Lev.
/// Cada accesorio:
///   • Se adapta anatómicamente a la silueta de las 6 etapas de crecimiento.
///   • Proyecta sombra de contacto suave sobre el cuerpo de Lev (integración real).
///   • Reacciona a emociones (alegría, sueño, tristeza, ansiedad, celebración, caricias)
///     y posee física de inercia secundaria al saltar o respirar.
class LevAccessoryPainter {
  const LevAccessoryPainter._();

  static void draw(
    Canvas canvas,
    double t,
    LevAccessory accessory, {
    LevGrowthStage growthStage = LevGrowthStage.lev,
    double effHappy = 0.0,
    double effSleep = 0.0,
    double effSad = 0.0,
    double effAnxious = 0.0,
    double effCelebrate = 0.0,
    double effBreath = 0.0,
    double jumpProgress = 0.0,
    bool isPetting = false,
  }) {
    if (accessory == LevAccessory.none) return;

    final fit = _StageFit.forStage(growthStage);
    final joy = max(effHappy, max(effCelebrate, isPetting ? 0.9 : 0.0));

    // Inercia secundaria durante el salto (retraso orgánico al caer y ligero rebote)
    double jumpLagY = 0.0;
    double jumpTilt = 0.0;
    if (jumpProgress > 0.0 && jumpProgress < 1.0) {
      jumpLagY = -sin(jumpProgress * 2.0 * pi) * 4.5;
      jumpTilt = sin(jumpProgress * 2.0 * pi) * 0.12;
    }

    // Temblor empático sutil si Lev siente ansiedad
    final anxiousFlutter = effAnxious > 0.05 ? sin(t * 24 * pi) * 0.04 * effAnxious : 0.0;

    switch (accessory) {
      case LevAccessory.none:
        break;
      case LevAccessory.sakuraFlower:
        _drawSakuraAccessory(
          canvas,
          t,
          fit,
          joy: joy,
          sleep: effSleep,
          sad: effSad,
          breath: effBreath,
          jumpLagY: jumpLagY,
          jumpTilt: jumpTilt + anxiousFlutter,
        );
        break;
      case LevAccessory.cloverSprout:
        _drawCloverAccessory(
          canvas,
          t,
          fit,
          joy: joy,
          sleep: effSleep,
          sad: effSad,
          breath: effBreath,
          jumpLagY: jumpLagY,
          jumpTilt: jumpTilt + anxiousFlutter,
        );
        break;
      case LevAccessory.lavenderScarf:
        _drawLavenderScarf(
          canvas,
          t,
          fit,
          joy: joy,
          sleep: effSleep,
          sad: effSad,
          breath: effBreath,
          jumpLagY: jumpLagY,
          anxiousFlutter: anxiousFlutter,
        );
        break;
      case LevAccessory.nightCap:
        _drawNightCap(
          canvas,
          t,
          fit,
          joy: joy,
          sleep: effSleep,
          sad: effSad,
          breath: effBreath,
          jumpLagY: jumpLagY,
          jumpTilt: jumpTilt + anxiousFlutter,
        );
        break;
      case LevAccessory.goldenCrown:
        _drawGoldenCrown(
          canvas,
          t,
          fit,
          joy: joy,
          sleep: effSleep,
          sad: effSad,
          breath: effBreath,
          jumpLagY: jumpLagY,
          jumpTilt: jumpTilt + anxiousFlutter,
        );
        break;
      case LevAccessory.mushroomHat:
        _drawMushroomHat(
          canvas,
          t,
          fit,
          joy: joy,
          sleep: effSleep,
          sad: effSad,
          breath: effBreath,
          jumpLagY: jumpLagY,
          jumpTilt: jumpTilt + anxiousFlutter,
        );
        break;
      case LevAccessory.cozyGlasses:
        _drawCozyGlasses(
          canvas,
          t,
          growthStage,
          joy: joy,
          sleep: effSleep,
          sad: effSad,
          jumpLagY: jumpLagY,
          jumpTilt: jumpTilt + anxiousFlutter,
        );
        break;
      case LevAccessory.leafCape:
        _drawLeafCape(
          canvas,
          t,
          fit,
          joy: joy,
          sleep: effSleep,
          sad: effSad,
          breath: effBreath,
          jumpLagY: jumpLagY,
          anxiousFlutter: anxiousFlutter,
        );
        break;
      case LevAccessory.starlightHalo:
        _drawStarlightHalo(
          canvas,
          t,
          fit,
          joy: joy,
          sleep: effSleep,
          sad: effSad,
          breath: effBreath,
          jumpLagY: jumpLagY,
        );
        break;
      case LevAccessory.strawHat:
        _drawStrawHat(
          canvas,
          t,
          fit,
          joy: joy,
          sleep: effSleep,
          sad: effSad,
          breath: effBreath,
          jumpLagY: jumpLagY,
          jumpTilt: jumpTilt + anxiousFlutter,
        );
        break;
      case LevAccessory.heroTunicCap:
        _drawHeroTunicCap(
          canvas,
          t,
          fit,
          joy: joy,
          sleep: effSleep,
          sad: effSad,
          breath: effBreath,
          jumpLagY: jumpLagY,
          jumpTilt: jumpTilt + anxiousFlutter,
        );
        break;
      case LevAccessory.ninjaHeadband:
        _drawNinjaHeadband(
          canvas,
          t,
          fit,
          joy: joy,
          sleep: effSleep,
          sad: effSad,
          jumpLagY: jumpLagY,
          jumpTilt: jumpTilt + anxiousFlutter,
        );
        break;
      case LevAccessory.forestLeafHat:
        _drawForestLeafHat(
          canvas,
          t,
          fit,
          joy: joy,
          sleep: effSleep,
          sad: effSad,
          breath: effBreath,
          jumpLagY: jumpLagY,
          jumpTilt: jumpTilt + anxiousFlutter,
        );
        break;
      case LevAccessory.pixelShades:
        _drawPixelShades(
          canvas,
          t,
          growthStage,
          joy: joy,
          sleep: effSleep,
          sad: effSad,
          jumpLagY: jumpLagY,
          jumpTilt: jumpTilt + anxiousFlutter,
        );
        break;
      default:
        LevPopAccessoriesPainter.draw(
          canvas,
          t,
          accessory,
          capPos: fit.capPos,
          capWidth: fit.capWidth,
          capTilt: fit.capTilt,
          crownPos: fit.crownPos,
          crownWidth: fit.crownWidth,
          scarfY: fit.scarfY,
          scarfWidth: fit.scarfWidth,
          scarfCurveDepth: fit.scarfCurveDepth,
          growthStage: growthStage,
          joy: joy,
          sleep: effSleep,
          sad: effSad,
          breath: effBreath,
          jumpLagY: jumpLagY,
          jumpTilt: jumpTilt,
          anxiousFlutter: anxiousFlutter,
        );
        break;
    }
  }

  /// Dibuja una miniatura centrada y ampliada del accesorio para las tarjetas de la Tienda.
  static void drawPreview(Canvas canvas, Size size, LevAccessory accessory, {double t = 0.25}) {
    if (accessory == LevAccessory.none) return;
    final fit = _StageFit.forStage(LevGrowthStage.lev);
    canvas.save();
    canvas.translate(size.width * 0.5, size.height * 0.5);

    switch (accessory) {
      case LevAccessory.sakuraFlower:
        canvas.scale(1.50, 1.50);
        canvas.translate(-fit.sakuraPos.dx, -fit.sakuraPos.dy);
        _drawSakuraAccessory(canvas, t, fit, joy: 0.35);
        break;
      case LevAccessory.cloverSprout:
        canvas.scale(1.55, 1.55);
        canvas.translate(-fit.cloverPos.dx, -fit.cloverPos.dy + 4);
        _drawCloverAccessory(canvas, t, fit, joy: 0.35);
        break;
      case LevAccessory.lavenderScarf:
        canvas.scale(0.76, 0.76);
        canvas.translate(0, -fit.scarfY - 6);
        _drawLavenderScarf(canvas, t, fit, joy: 0.25);
        break;
      case LevAccessory.nightCap:
        canvas.scale(0.95, 0.95);
        canvas.translate(-fit.capPos.dx - 4, -fit.capPos.dy + 8);
        _drawNightCap(canvas, t, fit, sleep: 0.35);
        break;
      case LevAccessory.goldenCrown:
        canvas.scale(1.22, 1.22);
        canvas.translate(-fit.crownPos.dx, -fit.crownPos.dy + 6);
        _drawGoldenCrown(canvas, t, fit, joy: 0.45);
        break;
      case LevAccessory.mushroomHat:
        canvas.scale(0.82, 0.82);
        canvas.translate(-fit.capPos.dx, -fit.capPos.dy + 14);
        _drawMushroomHat(canvas, t, fit, joy: 0.35);
        break;
      case LevAccessory.cozyGlasses:
        canvas.scale(1.05, 1.05);
        canvas.translate(0, 4);
        _drawCozyGlasses(canvas, t, LevGrowthStage.lev, joy: 0.35);
        break;
      case LevAccessory.leafCape:
        canvas.scale(0.68, 0.68);
        canvas.translate(0, -fit.scarfY - 12);
        _drawLeafCape(canvas, t, fit, joy: 0.25);
        break;
      case LevAccessory.starlightHalo:
        canvas.scale(0.95, 0.95);
        canvas.translate(-fit.crownPos.dx, -fit.crownPos.dy + 34);
        _drawStarlightHalo(canvas, t, fit, joy: 0.45);
        break;
      case LevAccessory.strawHat:
        canvas.scale(0.76, 0.76);
        canvas.translate(-fit.capPos.dx, -fit.capPos.dy + 10);
        _drawStrawHat(canvas, t, fit, joy: 0.35);
        break;
      case LevAccessory.heroTunicCap:
        canvas.scale(0.84, 0.84);
        canvas.translate(-fit.capPos.dx - 2, -fit.capPos.dy + 8);
        _drawHeroTunicCap(canvas, t, fit, joy: 0.45);
        break;
      case LevAccessory.ninjaHeadband:
        canvas.scale(0.92, 0.92);
        canvas.translate(-fit.crownPos.dx - 4, -fit.crownPos.dy - 4);
        _drawNinjaHeadband(canvas, t, fit, joy: 0.35);
        break;
      case LevAccessory.forestLeafHat:
        canvas.scale(0.84, 0.84);
        canvas.translate(-fit.capPos.dx, -fit.capPos.dy + 12);
        _drawForestLeafHat(canvas, t, fit, joy: 0.35);
        break;
      case LevAccessory.pixelShades:
        canvas.scale(1.02, 1.02);
        canvas.translate(0, 4);
        _drawPixelShades(canvas, t, LevGrowthStage.lev, joy: 0.55);
        break;
      case LevAccessory.none:
        break;
      default:
        canvas.restore();
        LevPopAccessoriesPainter.drawPreview(canvas, size, accessory, t: t);
        return;
    }
    canvas.restore();
  }

  /// 1. Flor de Sakura acoplada al contorno de Lev: florece y suelta pétalos al alegrarse.
  static void _drawSakuraAccessory(
    Canvas canvas,
    double t,
    _StageFit fit, {
    double joy = 0.0,
    double sleep = 0.0,
    double sad = 0.0,
    double breath = 0.0,
    double jumpLagY = 0.0,
    double jumpTilt = 0.0,
  }) {
    final cycle = t * 2 * pi;
    final sway = sin(cycle) * (0.06 + joy * 0.07) + jumpTilt + sad * 0.20 + sleep * 0.10;
    final bloomScale = fit.sakuraScale * (1.0 + joy * 0.12 + sin(cycle) * 0.03 * breath - sad * 0.07);

    canvas.save();
    canvas.translate(fit.sakuraPos.dx, fit.sakuraPos.dy + jumpLagY * 0.6 + sad * 3.0);
    canvas.rotate(0.28 + sway);
    canvas.scale(bloomScale, bloomScale);

    // Sombra de contacto proyectada sobre la mejilla/frente de Lev
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(-2.5, 4.5), width: 22, height: 15),
      Paint()
        ..color = const Color(0x285E3A47)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.5),
    );

    // Hojita salvia asomando suavemente detrás
    canvas.save();
    canvas.rotate(0.72 - sad * 0.18);
    final leafPath = Path()
      ..moveTo(3, 0)
      ..quadraticBezierTo(14, -7.5, 21, 0)
      ..quadraticBezierTo(14, 7.5, 3, 0)
      ..close();
    canvas.drawPath(leafPath, Paint()..color = const Color(0xFF7CB276));
    canvas.restore();

    // 5 pétalos sakura con muesca de corazón
    for (int i = 0; i < 5; i++) {
      canvas.save();
      canvas.rotate(i * 2 * pi / 5 - pi / 2);
      final petalPath = Path()
        ..moveTo(0, -1.5)
        ..cubicTo(-7.5, -5.0, -8.5, -14.5, -2.2, -15.2)
        ..lineTo(0, -12.6)
        ..lineTo(2.2, -15.2)
        ..cubicTo(8.5, -14.5, 7.5, -5.0, 0, -1.5)
        ..close();

      final petalPaint = Paint()
        ..shader = const LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [Color(0xFFFFA5C0), Color(0xFFFFDBE6), Color(0xFFFFF5F8)],
        ).createShader(const Rect.fromLTWH(-9, -16, 18, 16));
      canvas.drawPath(petalPath, petalPaint);
      canvas.restore();
    }

    // Centro dorado cálido con estambres
    canvas.drawCircle(Offset.zero, 4.4, Paint()..color = const Color(0xFFFFD54F));
    canvas.drawCircle(const Offset(-1, -1), 1.6, Paint()..color = const Color(0xFFFFFDE7));
    final stamenPaint = Paint()..color = const Color(0xFFE57399);
    for (int i = 0; i < 5; i++) {
      final a = i * 2 * pi / 5 + 0.3;
      canvas.drawCircle(Offset(cos(a) * 5.6, sin(a) * 5.6), 0.9, stamenPaint);
    }

    // Mini pétalos flotantes cuando Lev está feliz o celebrando (bucle C∞)
    if (joy > 0.25) {
      for (int i = 0; i < 2; i++) {
        final phase = (t + i * 0.5) % 1.0;
        final px = 12.0 + sin(phase * 2 * pi + i) * 8.0 + phase * 12.0;
        final py = -4.0 - phase * 24.0;
        final alpha = sin(phase * pi) * 0.80 * joy;
        canvas.save();
        canvas.translate(px, py);
        canvas.rotate(phase * 2 * pi);
        canvas.drawOval(
          const Rect.fromLTWH(-3.5, -2.0, 7, 4),
          Paint()..color = const Color(0xFFFFBDD0).withValues(alpha: alpha),
        );
        canvas.restore();
      }
    }

    canvas.restore();
  }

  /// 2. Trébol de 4 hojas que brota del contorno de Lev: se anima con alegría y se inclina con tristeza.
  static void _drawCloverAccessory(
    Canvas canvas,
    double t,
    _StageFit fit, {
    double joy = 0.0,
    double sleep = 0.0,
    double sad = 0.0,
    double breath = 0.0,
    double jumpLagY = 0.0,
    double jumpTilt = 0.0,
  }) {
    final cycle = t * 2 * pi;
    final sway = sin(cycle) * (0.09 + joy * 0.09) + jumpTilt - sad * 0.34 - sleep * 0.16;
    final scale = fit.cloverScale * (1.0 + joy * 0.10 + sin(cycle) * 0.04 * breath);

    canvas.save();
    canvas.translate(fit.cloverPos.dx, fit.cloverPos.dy + jumpLagY * 0.7);
    canvas.rotate(-0.22 + sway);
    canvas.scale(scale, scale);

    // Sombra sutil en la base del tallito
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 12), width: 10, height: 4),
      Paint()
        ..color = const Color(0x26285A34)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5),
    );

    // Tallito orgánico flexible que se inclina con la emoción
    final stemPath = Path()
      ..moveTo(0, 12)
      ..quadraticBezierTo(-3.5 - sad * 4.0, 6, 0, 0);
    canvas.drawPath(
      stemPath,
      Paint()
        ..color = const Color(0xFF4B8B51)
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke,
    );

    // 4 hojitas de corazón con leve aleteo al alegrarse
    for (int i = 0; i < 4; i++) {
      canvas.save();
      canvas.rotate(i * pi / 2 + pi / 4 + sin(cycle * 2.0 + i) * 0.04 * joy);
      final heart = Path()
        ..moveTo(0, 0)
        ..cubicTo(-7.5, -3.5, -8.5, -12.0, -2.5, -12.5)
        ..cubicTo(-0.5, -12.6, 0, -10.5, 0, -9.8)
        ..cubicTo(0, -10.5, 0.5, -12.6, 2.5, -12.5)
        ..cubicTo(8.5, -12.0, 7.5, -3.5, 0, 0)
        ..close();

      final leafPaint = Paint()
        ..shader = const LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [Color(0xFF56985B), Color(0xFF9AD48E)],
        ).createShader(const Rect.fromLTWH(-8, -13, 16, 13));
      canvas.drawPath(heart, leafPaint);

      canvas.drawLine(
        const Offset(0, -2),
        const Offset(0, -8.5),
        Paint()
          ..color = const Color(0xFFD9F3D2).withValues(alpha: 0.65)
          ..strokeWidth = 1.0
          ..strokeCap = StrokeCap.round,
      );
      canvas.restore();
    }

    // Gotita de rocío brillante
    canvas.drawCircle(const Offset(5.5, -6.5), 2.0, Paint()..color = const Color(0xFFE0F7FA));
    canvas.drawCircle(const Offset(5.0, -7.0), 0.8, Paint()..color = Colors.white);

    // Chispitas de buena suerte si está feliz o recibiendo caricias
    if (joy > 0.25) {
      final sparkAlpha = (0.45 + sin(cycle * 2.0) * 0.35) * joy;
      canvas.drawCircle(
        const Offset(-10, -14),
        2.0,
        Paint()..color = const Color(0xFFFFF59D).withValues(alpha: sparkAlpha),
      );
      canvas.drawCircle(
        const Offset(12, -12),
        1.5,
        Paint()..color = const Color(0xFFB9F6CA).withValues(alpha: sparkAlpha),
      );
    }

    canvas.restore();
  }

  /// 3. Bufanda tejida de lavanda CURVA que abraza la silueta redondita de Lev con sombra real.
  static void _drawLavenderScarf(
    Canvas canvas,
    double t,
    _StageFit fit, {
    double joy = 0.0,
    double sleep = 0.0,
    double sad = 0.0,
    double breath = 0.0,
    double jumpLagY = 0.0,
    double anxiousFlutter = 0.0,
  }) {
    final cycle = t * 2 * pi;
    final halfW = fit.scarfWidth * 0.5;
    final y = fit.scarfY + jumpLagY * 0.35 - sad * 1.5; // Se arropa un poquito más al estar triste
    final curve = fit.scarfCurveDepth + sin(cycle) * 1.4 * breath;
    final flutter = sin(cycle + 0.5) * (2.6 + joy * 4.0) + anxiousFlutter * 20.0;
    final thickness = (fit.scarfWidth * 0.19).clamp(11.0, 16.5);

    // 1. Sombra de contacto curva proyectada sobre la pancita menta de Lev
    final shadowPath = Path()
      ..moveTo(-halfW + 3, y + 3)
      ..quadraticBezierTo(0, y + curve + 5, halfW - 3, y + 3);
    canvas.drawPath(
      shadowPath,
      Paint()
        ..color = const Color(0x2D31224D)
        ..strokeWidth = thickness + 2
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.5),
    );

    final scarfGrad = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFCBB9EA), Color(0xFF9E87CA), Color(0xFF8A72B8)],
    );

    // 2. Extremo colgante ondulante con inercia de salto y alegría
    final tailStartX = halfW * 0.34;
    final tailStartY = y + curve * 0.65;
    final tailLen = (fit.scarfWidth * 0.32).clamp(18.0, 28.0);
    final tailEndY = tailStartY + tailLen + jumpLagY * 1.1;
    final tailPath = Path()
      ..moveTo(tailStartX - 6, tailStartY)
      ..quadraticBezierTo(tailStartX - 3 + flutter * 0.4, tailStartY + tailLen * 0.55, tailStartX - 1 + flutter, tailEndY)
      ..quadraticBezierTo(tailStartX + 5 + flutter, tailEndY + 3.5, tailStartX + 11 + flutter, tailEndY - 1)
      ..quadraticBezierTo(tailStartX + 9 + flutter * 0.4, tailStartY + tailLen * 0.48, tailStartX + 7, tailStartY - 1)
      ..close();
    canvas.drawPath(
      tailPath,
      Paint()..shader = scarfGrad.createShader(Rect.fromLTWH(tailStartX - 8, tailStartY, 28, tailLen + 8)),
    );

    // Rayita crema tejida y 3 pompones de lana
    canvas.drawLine(
      Offset(tailStartX + flutter * 0.85, tailEndY - 5),
      Offset(tailStartX + 10 + flutter * 0.85, tailEndY - 6),
      Paint()
        ..color = const Color(0xFFFFF8EE).withValues(alpha: 0.88)
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round,
    );
    final pomPaint = Paint()..color = const Color(0xFFFFF8EE);
    canvas.drawCircle(Offset(tailStartX + 0.5 + flutter, tailEndY + 1.5), 2.1, pomPaint);
    canvas.drawCircle(Offset(tailStartX + 5.2 + flutter, tailEndY + 2.4), 2.1, pomPaint);
    canvas.drawCircle(Offset(tailStartX + 9.8 + flutter, tailEndY + 1.0), 2.1, pomPaint);

    // 3. Banda curva principal que abraza el cuerpo de Lev
    final bandPath = Path()
      ..moveTo(-halfW, y)
      ..quadraticBezierTo(0, y + curve, halfW, y);
    canvas.drawPath(
      bandPath,
      Paint()
        ..shader = scarfGrad.createShader(Rect.fromLTWH(-halfW, y - 8, fit.scarfWidth, curve + 20))
        ..strokeWidth = thickness
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke,
    );

    // 4. Puntadas tejidas siguiendo la curva exacta
    final knitPaint = Paint()
      ..color = const Color(0xFF7B62AB).withValues(alpha: 0.42)
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round;
    const steps = 7;
    for (int i = 1; i < steps; i++) {
      final u = i / steps;
      final px = -halfW + u * fit.scarfWidth;
      final py = y + 4 * u * (1 - u) * (curve * 0.5);
      canvas.drawLine(Offset(px, py - thickness * 0.28), Offset(px + 2, py), knitPaint);
      canvas.drawLine(Offset(px + 2, py), Offset(px, py + thickness * 0.28), knitPaint);
    }

    // 5. Brillo acolchado superior siguiendo la curva
    final highlightPath = Path()
      ..moveTo(-halfW + 6, y - thickness * 0.22)
      ..quadraticBezierTo(0, y + curve - thickness * 0.22, halfW - 6, y - thickness * 0.22);
    canvas.drawPath(
      highlightPath,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.28 + sleep * 0.08)
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke,
    );
  }

  /// 4. Gorrito de noche curvo abrazando la cabecita de Lev: estrellas que brillan al dormir y pompón vivo.
  static void _drawNightCap(
    Canvas canvas,
    double t,
    _StageFit fit, {
    double joy = 0.0,
    double sleep = 0.0,
    double sad = 0.0,
    double breath = 0.0,
    double jumpLagY = 0.0,
    double jumpTilt = 0.0,
  }) {
    final cycle = t * 2 * pi;
    final halfW = fit.capWidth * 0.5;
    final bob = sin(cycle) * (2.2 + joy * 3.0) + jumpLagY * 0.9;
    final tilt = fit.capTilt + jumpTilt + sleep * 0.08 + sad * 0.12;
    final starGlow = 0.55 + sleep * 0.45 + sin(cycle * 2.0) * 0.20;

    canvas.save();
    canvas.translate(fit.capPos.dx, fit.capPos.dy + jumpLagY * 0.45 + sleep * 2.0);
    canvas.rotate(tilt);

    // Sombra de contacto curva proyectada sobre la frente dorada de Lev
    final shadowPath = Path()
      ..moveTo(-halfW, 4)
      ..quadraticBezierTo(0, 10, halfW, 4);
    canvas.drawPath(
      shadowPath,
      Paint()
        ..color = const Color(0x28212B4F)
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );

    // Cuerpo del gorrito aterciopelado con caída suave
    final tipX = halfW * 1.25 + bob * 0.7;
    final tipY = -halfW * 0.65 + bob * 0.5 + sad * 5.0;
    final capPath = Path()
      ..moveTo(-halfW * 0.88, 2)
      ..cubicTo(-halfW * 0.70, -halfW * 0.98, halfW * 0.25, -halfW * 1.22, tipX, tipY)
      ..cubicTo(halfW * 0.92, -halfW * 0.22, halfW * 0.76, -1, halfW * 0.88, 2)
      ..quadraticBezierTo(0, 6.5, -halfW * 0.88, 2)
      ..close();

    final capPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF7B89CE), Color(0xFF4E5C9E), Color(0xFF364178)],
      ).createShader(Rect.fromLTWH(-halfW, -halfW * 1.2, halfW * 2.4, halfW * 1.5));
    canvas.drawPath(capPath, capPaint);

    // Estrellitas bordadas que brillan con más calidez cuando Lev duerme
    final starPaint = Paint()..color = const Color(0xFFFFE57F).withValues(alpha: starGlow.clamp(0.3, 1.0));
    canvas.drawCircle(Offset(-halfW * 0.22, -halfW * 0.44), 1.8, starPaint);
    canvas.drawCircle(Offset(halfW * 0.28, -halfW * 0.60), 1.5, starPaint);
    canvas.drawCircle(Offset(halfW * 0.58, -halfW * 0.34), 1.2, starPaint);

    // Borde nube curvo abrazando la frente de Lev
    final fluffPaint = Paint()..color = const Color(0xFFFFFBF5);
    const puffs = 6;
    for (int i = 0; i <= puffs; i++) {
      final u = i / puffs;
      final px = -halfW * 0.86 + u * (halfW * 1.72);
      final py = 2.0 + 4 * u * (1 - u) * 3.5; // Arco suave abrazando el contorno
      canvas.drawCircle(Offset(px, py), (fit.capWidth * 0.125).clamp(4.8, 6.8), fluffPaint);
    }

    // Pompón esponjoso luminoso en la punta
    final pomCenter = Offset(tipX, tipY);
    canvas.drawCircle(
      pomCenter,
      9.5 + sleep * 3.0,
      Paint()
        ..color = const Color(0xFFFFF3C4).withValues(alpha: (0.40 + sleep * 0.30).clamp(0.0, 0.8))
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    final pomR = (fit.capWidth * 0.12).clamp(4.6, 6.4);
    canvas.drawCircle(pomCenter, pomR, fluffPaint);
    canvas.drawCircle(pomCenter + Offset(-pomR * 0.4, -pomR * 0.3), pomR * 0.55, fluffPaint);
    canvas.drawCircle(pomCenter + Offset(pomR * 0.4, pomR * 0.25), pomR * 0.52, fluffPaint);

    canvas.restore();
  }

  /// 5. Corona/tiara botánica curva de laurel dorado: brilla en celebración y se atenúa al dormir.
  static void _drawGoldenCrown(
    Canvas canvas,
    double t,
    _StageFit fit, {
    double joy = 0.0,
    double sleep = 0.0,
    double sad = 0.0,
    double breath = 0.0,
    double jumpLagY = 0.0,
    double jumpTilt = 0.0,
  }) {
    final cycle = t * 2 * pi;
    final halfW = fit.crownWidth * 0.5;
    final shimmer = (0.78 + sin(cycle * 2.0) * 0.18 + joy * 0.25 - sleep * 0.30).clamp(0.25, 1.0);

    canvas.save();
    canvas.translate(fit.crownPos.dx, fit.crownPos.dy + jumpLagY * 0.55 - sin(cycle) * 1.2 * breath);
    canvas.rotate(jumpTilt * 0.85 + sad * 0.08);

    // Halo dorado emocional
    canvas.drawCircle(
      const Offset(0, -5),
      halfW * 0.95 + joy * 5.0,
      Paint()
        ..color = const Color(0xFFFFE082).withValues(alpha: 0.34 * shimmer)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );

    // Sombra fina sobre la frente de Lev
    final shadowArc = Path()
      ..moveTo(-halfW * 0.92, 5)
      ..quadraticBezierTo(0, 9.5, halfW * 0.92, 5);
    canvas.drawPath(
      shadowArc,
      Paint()
        ..color = const Color(0x267A5616)
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5),
    );

    // Arco curvo 3D abrazando la frente de Lev
    final bandPath = Path()
      ..moveTo(-halfW, 3)
      ..quadraticBezierTo(0, 7.5, halfW, 3);
    canvas.drawPath(
      bandPath,
      Paint()
        ..color = const Color(0xFFE5A93B)
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke,
    );

    // Hojitas de laurel doradas simétricas siguiendo la curvatura
    final leafPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: [Color(0xFFE5A636), Color(0xFFFFE88A)],
      ).createShader(Rect.fromLTWH(-halfW, -16, fit.crownWidth, 24));

    for (final side in [-1.0, 1.0]) {
      for (int i = 1; i <= 3; i++) {
        canvas.save();
        final frac = i / 3.2;
        final x = side * halfW * frac;
        final y = 3.0 + (1.0 - frac * frac) * 2.5 - (4 - i) * 2.0;
        canvas.translate(x, y);
        canvas.rotate(side * (0.24 + i * 0.24));
        final s = (fit.crownWidth / 48.0).clamp(0.65, 1.05);
        canvas.scale(s, s);
        final leaf = Path()
          ..moveTo(0, 3)
          ..quadraticBezierTo(-4.2, -3, 0, -9.8)
          ..quadraticBezierTo(4.2, -3, 0, 3)
          ..close();
        canvas.drawPath(leaf, leafPaint);
        canvas.restore();
      }
    }

    // Gema central con destello de luz
    canvas.drawCircle(const Offset(0, -6.5), 4.6, Paint()..color = const Color(0xFFFFD54F));
    canvas.drawCircle(const Offset(0, -6.5), 2.5, Paint()..color = const Color(0xFFFFFDE7));
    canvas.drawCircle(Offset(-halfW * 0.45, -1.5), 1.8, Paint()..color = const Color(0xFFFFF8E1));
    canvas.drawCircle(Offset(halfW * 0.45, -1.5), 1.8, Paint()..color = const Color(0xFFFFF8E1));

    // Destellos de estrellitas cuando Lev está feliz o celebrando
    if (joy > 0.25) {
      final sparkPaint = Paint()..color = const Color(0xFFFFFDE7).withValues(alpha: 0.85 * shimmer);
      canvas.drawCircle(Offset(-halfW * 0.72, -11 + sin(cycle * 2.0) * 2.0), 1.8, sparkPaint);
      canvas.drawCircle(Offset(halfW * 0.72, -10 + cos(cycle * 2.0) * 2.0), 1.6, sparkPaint);
    }

    canvas.restore();
  }

  /// 6. Sombrerito de Honguito del bosque: cúpula coral-terracota con lunares crema y láminas suaves.
  static void _drawMushroomHat(
    Canvas canvas,
    double t,
    _StageFit fit, {
    double joy = 0.0,
    double sleep = 0.0,
    double sad = 0.0,
    double breath = 0.0,
    double jumpLagY = 0.0,
    double jumpTilt = 0.0,
  }) {
    final cycle = t * 2 * pi;
    final w = fit.capWidth * 1.48;
    final halfW = w * 0.5;
    final h = w * 0.56;
    final tilt = (fit.capTilt * 0.6) + sin(cycle) * (0.04 + joy * 0.05) + jumpTilt + sleep * 0.10 + sad * 0.12;
    final squish = 1.0 + sin(cycle) * 0.03 * (breath + joy);

    canvas.save();
    canvas.translate(fit.capPos.dx, fit.capPos.dy + 6 + jumpLagY * 0.6 + sleep * 2.0);
    canvas.rotate(tilt);
    canvas.scale(squish, 2.0 - squish);

    // Sombra de contacto cálida sobre la cabecita de Lev
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 4), width: w * 0.92, height: 14),
      Paint()
        ..color = const Color(0x2B5E2C22)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );

    // Base crema de láminas bajo el sombrerito
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 1.5), width: w * 0.94, height: h * 0.36),
      Paint()..color = const Color(0xFFFFF3DF),
    );
    // Líneas sutiles de láminas del honguito
    final gillPaint = Paint()
      ..color = const Color(0xFFE6CDB0)
      ..strokeWidth = 1.0;
    for (int i = -3; i <= 3; i++) {
      canvas.drawLine(Offset(i * (w * 0.09), 0), Offset(i * (w * 0.12), 5.5), gillPaint);
    }

    // Cúpula esponjosa del hongo en tono coral-durazno botánico
    final domePath = Path()
      ..moveTo(-halfW, 1.5)
      ..cubicTo(-halfW * 1.04, -h * 0.85, -halfW * 0.45, -h * 1.08, 0, -h * 1.05)
      ..cubicTo(halfW * 0.45, -h * 1.08, halfW * 1.04, -h * 0.85, halfW, 1.5)
      ..quadraticBezierTo(0, -5.0, -halfW, 1.5)
      ..close();

    final domePaint = Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.28, -0.45),
        radius: 1.05,
        colors: [
          Color(0xFFF69E88),
          Color(0xFFE36E5A),
          Color(0xFFC45242),
        ],
        stops: [0.0, 0.55, 1.0],
      ).createShader(Rect.fromLTWH(-halfW, -h * 1.1, w, h * 1.2));
    canvas.drawPath(domePath, domePaint);

    // Lunares crema tiernos distribuidos orgánicamente
    final spotPaint = Paint()..color = const Color(0xFFFFFBF2).withValues(alpha: 0.94);
    canvas.drawOval(Rect.fromCenter(center: Offset(-halfW * 0.46, -h * 0.42), width: w * 0.18, height: h * 0.24), spotPaint);
    canvas.drawOval(Rect.fromCenter(center: Offset(halfW * 0.04, -h * 0.68), width: w * 0.22, height: h * 0.26), spotPaint);
    canvas.drawOval(Rect.fromCenter(center: Offset(halfW * 0.50, -h * 0.36), width: w * 0.16, height: h * 0.22), spotPaint);
    canvas.drawCircle(Offset(-halfW * 0.18, -h * 0.24), w * 0.055, spotPaint);
    canvas.drawCircle(Offset(halfW * 0.26, -h * 0.22), w * 0.05, spotPaint);

    canvas.restore();
  }

  /// 7. Lentes Sabios redonditos dorados centrados exactamente sobre los ojitos de Lev.
  static void _drawCozyGlasses(
    Canvas canvas,
    double t,
    LevGrowthStage stage, {
    double joy = 0.0,
    double sleep = 0.0,
    double sad = 0.0,
    double jumpLagY = 0.0,
    double jumpTilt = 0.0,
  }) {
    final cycle = t * 2 * pi;
    final bool isSmallStage = stage == LevGrowthStage.seed || stage == LevGrowthStage.germinating;
    final double scale = stage == LevGrowthStage.seed
        ? 0.54
        : (stage == LevGrowthStage.germinating ? 0.72 : 1.0);
    final double eyeY = isSmallStage ? 2.0 : -4.0;
    const double eyeDist = 19.0;
    const double lensR = 13.5;

    canvas.save();
    canvas.translate(0, eyeY + jumpLagY * 0.25 + sad * 1.5);
    canvas.rotate(jumpTilt * 0.35);
    canvas.scale(scale, scale);

    // Sombra muy suave proyectada bajo los aros
    final shadowPaint = Paint()
      ..color = const Color(0x223E2723)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5);
    canvas.drawCircle(const Offset(-eyeDist, 2.0), lensR, shadowPaint);
    canvas.drawCircle(const Offset(eyeDist, 2.0), lensR, shadowPaint);

    // Cristales cálidos ligeramente tintados
    final glassFill = Paint()
      ..color = const Color(0xFFFFFDF7).withValues(alpha: 0.24 + joy * 0.08);
    canvas.drawCircle(const Offset(-eyeDist, 0), lensR, glassFill);
    canvas.drawCircle(const Offset(eyeDist, 0), lensR, glassFill);

    // Destellos diagonales sobre los cristales (más luminosos cuando está curioso/alegre)
    final glintAlpha = (0.45 + joy * 0.35 + sin(cycle * 2.0) * 0.12 - sleep * 0.25).clamp(0.15, 0.90);
    final glintPaint = Paint()
      ..color = Colors.white.withValues(alpha: glintAlpha)
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    for (final cx in [-eyeDist, eyeDist]) {
      canvas.drawLine(Offset(cx - 6.5, -2.5), Offset(cx - 1.5, -7.5), glintPaint);
      canvas.drawLine(Offset(cx - 3.5, 2.0), Offset(cx + 0.5, -2.0), glintPaint..strokeWidth = 1.3);
    }

    // Armazón redondo dorado cálido + puente nasal curvo
    final framePaint = Paint()
      ..color = const Color(0xFFC7903E)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(const Offset(-eyeDist, 0), lensR, framePaint);
    canvas.drawCircle(const Offset(eyeDist, 0), lensR, framePaint);

    // Puente curvo entre ambos lentes
    final bridge = Path()
      ..moveTo(-eyeDist + lensR - 0.5, -1.0)
      ..quadraticBezierTo(0, -4.5, eyeDist - lensR + 0.5, -1.0);
    canvas.drawPath(bridge, framePaint);

    // Patitas laterales abrazando suavemente las mejillas
    canvas.drawLine(
      const Offset(-eyeDist - lensR, -1.5),
      const Offset(-eyeDist - lensR - 5.5, -3.5),
      framePaint,
    );
    canvas.drawLine(
      const Offset(eyeDist + lensR, -1.5),
      const Offset(eyeDist + lensR + 5.5, -3.5),
      framePaint,
    );

    canvas.restore();
  }

  /// 8. Capita de Bosque: manto acogedor de hojita con broche de bellota dorada y vuelo secundario.
  static void _drawLeafCape(
    Canvas canvas,
    double t,
    _StageFit fit, {
    double joy = 0.0,
    double sleep = 0.0,
    double sad = 0.0,
    double breath = 0.0,
    double jumpLagY = 0.0,
    double anxiousFlutter = 0.0,
  }) {
    final cycle = t * 2 * pi;
    final halfW = fit.scarfWidth * 0.54;
    final y = fit.scarfY - 2.0 + jumpLagY * 0.35;
    final billow = sin(cycle) * (3.0 + joy * 5.0) + jumpLagY * 1.4 + anxiousFlutter * 18.0;
    final capeDrop = (fit.scarfWidth * 0.42).clamp(22.0, 38.0);

    // Sombra suave proyectada sobre Lev
    final shadowPath = Path()
      ..moveTo(-halfW, y + 4)
      ..quadraticBezierTo(0, y + 16, halfW, y + 4);
    canvas.drawPath(
      shadowPath,
      Paint()
        ..color = const Color(0x281B4332)
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.5),
    );

    // Dos faldones laterales tipo capita de hoja que abrazan los costados
    final capeGrad = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFF6B9E62), Color(0xFF437648), Color(0xFF2D5935)],
    );
    for (final side in [-1.0, 1.0]) {
      final flap = Path()
        ..moveTo(0, y + 6)
        ..quadraticBezierTo(side * halfW * 0.55, y + 4, side * halfW, y - 1)
        ..cubicTo(
          side * (halfW + 7 + billow * 0.5),
          y + capeDrop * 0.55,
          side * (halfW * 0.82 + billow * 0.35),
          y + capeDrop,
          side * (halfW * 0.24),
          y + capeDrop * 0.72,
        )
        ..quadraticBezierTo(side * (halfW * 0.14), y + 14, 0, y + 6)
        ..close();

      canvas.drawPath(
        flap,
        Paint()..shader = capeGrad.createShader(Rect.fromLTWH(-halfW - 10, y - 4, (halfW + 10) * 2, capeDrop + 12)),
      );

      // Ribete dorado crema en el borde de la capita
      canvas.drawPath(
        flap,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = const Color(0xFFE9E2C8).withValues(alpha: 0.65),
      );
    }

    // Broche central de bellota dorada
    final claspCenter = Offset(0, y + 7.5 + sin(cycle) * 0.8 * breath);
    canvas.drawCircle(claspCenter, 5.2, Paint()..color = const Color(0xFFE6B143));
    canvas.drawCircle(claspCenter + const Offset(-1.2, -1.2), 2.0, Paint()..color = const Color(0xFFFFF8DC));
    // Casquito de la bellota
    canvas.drawArc(
      Rect.fromCenter(center: claspCenter + const Offset(0, -1.2), width: 10.4, height: 8.4),
      pi,
      pi,
      true,
      Paint()..color = const Color(0xFF8D5E34),
    );
  }

  /// 9. Halo de Estrellas: anillo celestial flotante con estrellitas y lunita en órbita continua C∞.
  static void _drawStarlightHalo(
    Canvas canvas,
    double t,
    _StageFit fit, {
    double joy = 0.0,
    double sleep = 0.0,
    double sad = 0.0,
    double breath = 0.0,
    double jumpLagY = 0.0,
  }) {
    final cycle = t * 2 * pi;
    final rx = fit.crownWidth * 0.72;
    final ry = rx * 0.28;
    final floatY = sin(cycle) * (2.2 + breath * 1.8) + jumpLagY * 0.85;
    final glowBoost = (0.72 + joy * 0.28 + sleep * 0.22 - sad * 0.20).clamp(0.35, 1.0);

    canvas.save();
    canvas.translate(fit.crownPos.dx, fit.crownPos.dy - 30 + floatY);

    // Anillo áurico suave difuminado
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: rx * 2.15, height: ry * 2.15),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6.0
        ..color = const Color(0xFFFFD54F).withValues(alpha: 0.34 * glowBoost)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );

    // Aro fino dorado cálido (visible tanto en modo claro como oscuro)
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: rx * 2.10, height: ry * 2.10),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..color = const Color(0xFFE8AE3B).withValues(alpha: 0.90 * glowBoost),
    );

    // 5 estrellitas orbitando suavemente alrededor del halo (bucle C∞)
    for (int i = 0; i < 5; i++) {
      final angle = cycle + (i * 2 * pi / 5);
      final sx = cos(angle) * rx * 1.05;
      final sy = sin(angle) * ry * 1.05;
      final depthScale = 0.78 + (sin(angle) + 1.0) * 0.26;
      final twinkle = (0.72 + sin(cycle * 2.0 + i * 1.4) * 0.28) * glowBoost;

      if (i == 0) {
        // Lunita creciente dorada cálida
        canvas.save();
        canvas.translate(sx, sy);
        canvas.scale(depthScale, depthScale);
        canvas.drawCircle(Offset.zero, 5.4, Paint()..color = const Color(0xFFE5A42F).withValues(alpha: twinkle));
        canvas.drawCircle(const Offset(2.2, -1.2), 4.0, Paint()..color = const Color(0xFFFFF8E1).withValues(alpha: 0.70));
        canvas.restore();
      } else {
        // Estrellita de 4 puntas dorada brillante
        final r = (4.2 + (i % 2) * 1.4) * depthScale;
        final star = Path()
          ..moveTo(sx, sy - r)
          ..quadraticBezierTo(sx, sy, sx + r, sy)
          ..quadraticBezierTo(sx, sy, sx, sy + r)
          ..quadraticBezierTo(sx, sy, sx - r, sy)
          ..quadraticBezierTo(sx, sy, sx, sy - r)
          ..close();
        canvas.drawPath(star, Paint()..color = const Color(0xFFF0B435).withValues(alpha: twinkle));
        canvas.drawCircle(Offset(sx, sy), r * 0.25, Paint()..color = const Color(0xFFFFFDE7));
      }
    }

    canvas.restore();
  }

  /// 10. Sombrero de Paja (homenaje anime): tejido dorado cálido con cinta carmesí.
  static void _drawStrawHat(
    Canvas canvas,
    double t,
    _StageFit fit, {
    double joy = 0.0,
    double sleep = 0.0,
    double sad = 0.0,
    double breath = 0.0,
    double jumpLagY = 0.0,
    double jumpTilt = 0.0,
  }) {
    final cycle = t * 2 * pi;
    final brimW = fit.capWidth * 1.85;
    final crownW = fit.capWidth * 1.06;
    final crownH = crownW * 0.56;
    final tilt = (fit.capTilt * 0.45) + sin(cycle) * (0.03 + joy * 0.05) + jumpTilt + sleep * 0.14 + sad * 0.12;

    canvas.save();
    canvas.translate(fit.capPos.dx, fit.capPos.dy + 7 + jumpLagY * 0.7 + sleep * 2.5);
    canvas.rotate(tilt);

    // Sombra suave bajo el ala del sombrero
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 5), width: brimW * 0.90, height: 14),
      Paint()
        ..color = const Color(0x2A5D4037)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );

    // Ala ancha curva de paja dorada
    final brimRect = Rect.fromCenter(center: const Offset(0, 1.5), width: brimW, height: brimW * 0.25);
    canvas.drawOval(
      brimRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF6D97C), Color(0xFFE0B44C)],
        ).createShader(brimRect),
    );
    // Borde cosido del ala
    canvas.drawOval(
      brimRect.deflate(2.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = const Color(0xFFC49234).withValues(alpha: 0.55),
    );

    // Copa redondeada del sombrero
    final domePath = Path()
      ..moveTo(-crownW * 0.5, 0)
      ..cubicTo(-crownW * 0.52, -crownH * 1.05, crownW * 0.52, -crownH * 1.05, crownW * 0.5, 0)
      ..quadraticBezierTo(0, 4.5, -crownW * 0.5, 0)
      ..close();
    canvas.drawPath(
      domePath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFE594), Color(0xFFE9BF56), Color(0xFFCFA038)],
        ).createShader(Rect.fromLTWH(-crownW * 0.5, -crownH, crownW, crownH + 6)),
    );

    // Líneas sutiles de tejido de paja
    final weavePaint = Paint()
      ..color = const Color(0xFFB8872B).withValues(alpha: 0.32)
      ..strokeWidth = 0.9
      ..style = PaintingStyle.stroke;
    for (int i = 1; i <= 3; i++) {
      final wy = -crownH * (i * 0.23);
      final ww = crownW * (0.48 - i * 0.06);
      canvas.drawArc(
        Rect.fromCenter(center: Offset(0, wy), width: ww * 2, height: 6),
        0.1,
        pi - 0.2,
        false,
        weavePaint,
      );
    }

    // Cinta carmesí icónica alrededor de la copa
    final ribbonPath = Path()
      ..moveTo(-crownW * 0.49, -1.5)
      ..quadraticBezierTo(0, 3.8, crownW * 0.49, -1.5)
      ..lineTo(crownW * 0.47, -8.5)
      ..quadraticBezierTo(0, -3.5, -crownW * 0.47, -8.5)
      ..close();
    canvas.drawPath(
      ribbonPath,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFD64545), Color(0xFFB72B2B)],
        ).createShader(Rect.fromLTWH(-crownW * 0.5, -9, crownW, 13)),
    );

    canvas.restore();
  }

  /// 11. Gorro de Héroe (homenaje Zelda): gorro verde aventurero + hadita azul orbitando.
  static void _drawHeroTunicCap(
    Canvas canvas,
    double t,
    _StageFit fit, {
    double joy = 0.0,
    double sleep = 0.0,
    double sad = 0.0,
    double breath = 0.0,
    double jumpLagY = 0.0,
    double jumpTilt = 0.0,
  }) {
    final cycle = t * 2 * pi;
    final halfW = fit.capWidth * 0.54;
    final bob = sin(cycle) * (2.5 + joy * 3.5) + jumpLagY * 0.9;
    final tilt = fit.capTilt * 0.8 + jumpTilt + sleep * 0.08 + sad * 0.14;

    canvas.save();
    canvas.translate(fit.capPos.dx, fit.capPos.dy + 4 + jumpLagY * 0.45);
    canvas.rotate(tilt);

    // Sombra suave bajo el gorro
    canvas.drawPath(
      Path()
        ..moveTo(-halfW, 4)
        ..quadraticBezierTo(0, 9.5, halfW, 4),
      Paint()
        ..color = const Color(0x281B4332)
        ..strokeWidth = 9
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );

    // Gorro largo verde aventurero cayendo hacia un lado
    final tipX = halfW * 1.48 + bob * 0.8;
    final tipY = -halfW * 0.12 + bob * 0.5 + sad * 7.0;
    final capPath = Path()
      ..moveTo(-halfW * 0.92, 2)
      ..cubicTo(-halfW * 0.82, -halfW * 1.05, halfW * 0.35, -halfW * 1.15, tipX, tipY)
      ..cubicTo(halfW * 1.05, 1, halfW * 0.82, 2, halfW * 0.92, 2)
      ..quadraticBezierTo(0, 7.5, -halfW * 0.92, 2)
      ..close();
    canvas.drawPath(
      capPath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF56A85E), Color(0xFF347C42), Color(0xFF235B30)],
        ).createShader(Rect.fromLTWH(-halfW, -halfW * 1.2, halfW * 2.6, halfW * 1.6)),
    );

    // Doblez frontal con ribete dorado sutil
    final cuffPath = Path()
      ..moveTo(-halfW * 0.94, 2)
      ..quadraticBezierTo(0, 8.2, halfW * 0.94, 2);
    canvas.drawPath(
      cuffPath,
      Paint()
        ..color = const Color(0xFF2B6B38)
        ..strokeWidth = 6.5
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke,
    );
    canvas.drawPath(
      cuffPath,
      Paint()
        ..color = const Color(0xFFF0C95A).withValues(alpha: 0.78)
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke,
    );

    // Hadita azul luminosa orbitando suavemente cerca de la punta (bucle C∞)
    final fairyX = halfW * 1.22 + cos(cycle) * 7.0;
    final fairyY = -halfW * 0.88 + sin(cycle * 2.0) * 4.5;
    final wingFlap = sin(cycle * 8.0) * 0.35;
    final fairyAlpha = (0.78 + joy * 0.22 - sleep * 0.30).clamp(0.35, 1.0);

    canvas.save();
    canvas.translate(fairyX, fairyY);
    // Halo cyan
    canvas.drawCircle(
      Offset.zero,
      11,
      Paint()
        ..color = const Color(0xFF81D4FA).withValues(alpha: 0.42 * fairyAlpha)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    // Alitas traslúcidas
    final wingPaint = Paint()..color = Colors.white.withValues(alpha: 0.78 * fairyAlpha);
    canvas.save();
    canvas.rotate(-0.5 + wingFlap);
    canvas.drawOval(const Rect.fromLTWH(-8, -3, 8, 4.5), wingPaint);
    canvas.restore();
    canvas.save();
    canvas.rotate(0.5 - wingFlap);
    canvas.drawOval(const Rect.fromLTWH(0, -3, 8, 4.5), wingPaint);
    canvas.restore();
    // Núcleo del hada
    canvas.drawCircle(Offset.zero, 3.6, Paint()..color = const Color(0xFF4FC3F7).withValues(alpha: fairyAlpha));
    canvas.drawCircle(Offset.zero, 1.8, Paint()..color = Colors.white);
    canvas.restore();

    canvas.restore();
  }

  /// 12. Banda de la Hoja (homenaje Naruto): cinta curva con placa metálica grabada y lazos al viento.
  static void _drawNinjaHeadband(
    Canvas canvas,
    double t,
    _StageFit fit, {
    double joy = 0.0,
    double sleep = 0.0,
    double sad = 0.0,
    double jumpLagY = 0.0,
    double jumpTilt = 0.0,
  }) {
    final cycle = t * 2 * pi;
    final halfW = fit.crownWidth * 0.62;
    final y = fit.crownPos.dy + 12 + jumpLagY * 0.35;
    final wind = sin(cycle) * (4.0 + joy * 5.0);

    canvas.save();
    canvas.translate(fit.crownPos.dx * 0.5, y);
    canvas.rotate(jumpTilt * 0.45);

    // Lazos ondeando detrás del costado derecho
    final tailPaint = Paint()
      ..color = const Color(0xFF2D4356)
      ..strokeWidth = 4.6
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final tail1 = Path()
      ..moveTo(halfW * 0.90, 0)
      ..quadraticBezierTo(halfW + 10, -2 + wind * 0.4, halfW + 20, 4 + wind);
    final tail2 = Path()
      ..moveTo(halfW * 0.88, 2)
      ..quadraticBezierTo(halfW + 8, 7 + wind * 0.3, halfW + 17, 13 + wind * 0.8);
    canvas.drawPath(tail1, tailPaint);
    canvas.drawPath(tail2, tailPaint..strokeWidth = 3.8);

    // Sombra suave bajo la cinta
    canvas.drawPath(
      Path()
        ..moveTo(-halfW, 2)
        ..quadraticBezierTo(0, 7.5, halfW, 2),
      Paint()
        ..color = const Color(0x281B263B)
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.5),
    );

    // Cinta de tela azul marino botánico abrazando la frente
    canvas.drawPath(
      Path()
        ..moveTo(-halfW, 0)
        ..quadraticBezierTo(0, 5.5, halfW, 0),
      Paint()
        ..color = const Color(0xFF2D4356)
        ..strokeWidth = 9.2
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke,
    );

    // Placa metálica plateada centrada con remaches y símbolo de hoja espiral
    final plateW = (fit.crownWidth * 0.56).clamp(18.0, 28.0);
    final plateH = (plateW * 0.44).clamp(8.5, 12.5);
    final plateRect = Rect.fromCenter(center: const Offset(0, 2.5), width: plateW, height: plateH);
    canvas.drawRRect(
      RRect.fromRectAndRadius(plateRect, const Radius.circular(3.0)),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFECEFF1), Color(0xFFB0BEC5), Color(0xFFCFD8DC)],
        ).createShader(plateRect),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(plateRect, const Radius.circular(3.0)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9
        ..color = const Color(0xFF607D8B),
    );

    // Remaches laterales
    final rivetPaint = Paint()..color = const Color(0xFF546E7A);
    canvas.drawCircle(Offset(-plateW * 0.38, 2.5), 1.0, rivetPaint);
    canvas.drawCircle(Offset(plateW * 0.38, 2.5), 1.0, rivetPaint);

    // Emblema grabado de hojita espiral (Konoha × Lev)
    final emblemPath = Path()
      ..moveTo(-3.5, 4.5)
      ..quadraticBezierTo(-1.0, -0.5, 3.2, 2.0)
      ..quadraticBezierTo(1.2, 5.2, -1.8, 3.2)
      ..quadraticBezierTo(0.2, 1.8, 1.2, 2.6);
    canvas.drawPath(
      emblemPath,
      Paint()
        ..color = const Color(0xFF37474F)
        ..strokeWidth = 1.25
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke,
    );

    canvas.restore();
  }

  /// 13. Hoja de Lluvia (homenaje Studio Ghibli / Totoro): gran hoja botánica con rocío brillante.
  static void _drawForestLeafHat(
    Canvas canvas,
    double t,
    _StageFit fit, {
    double joy = 0.0,
    double sleep = 0.0,
    double sad = 0.0,
    double breath = 0.0,
    double jumpLagY = 0.0,
    double jumpTilt = 0.0,
  }) {
    final cycle = t * 2 * pi;
    final w = fit.capWidth * 1.56;
    final h = w * 0.38;
    final sway = sin(cycle) * (0.05 + joy * 0.06) + jumpTilt + sad * 0.10;

    canvas.save();
    canvas.translate(fit.capPos.dx, fit.capPos.dy + 4 + jumpLagY * 0.65 - sin(cycle) * 1.2 * breath);
    canvas.rotate(-0.08 + sway);

    // Sombra proyectada sobre la cabeza de Lev
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 5), width: w * 0.82, height: 12),
      Paint()
        ..color = const Color(0x261B4332)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.5),
    );

    // Tallito curvo arriba de la hoja
    final stem = Path()
      ..moveTo(0, -h * 0.45)
      ..quadraticBezierTo(4, -h * 1.25, 12, -h * 1.10);
    canvas.drawPath(
      stem,
      Paint()
        ..color = const Color(0xFF3E7B48)
        ..strokeWidth = 2.8
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke,
    );

    // Gran hoja curva tipo sombrilla de espíritu del bosque
    final leafPath = Path()
      ..moveTo(-w * 0.52, 2)
      ..cubicTo(-w * 0.42, -h * 1.05, w * 0.42, -h * 1.05, w * 0.52, 2)
      ..quadraticBezierTo(w * 0.20, -2, 0, 3.5)
      ..quadraticBezierTo(-w * 0.20, -2, -w * 0.52, 2)
      ..close();
    canvas.drawPath(
      leafPath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF7BC47F), Color(0xFF4A9255), Color(0xFF357341)],
        ).createShader(Rect.fromLTWH(-w * 0.55, -h, w * 1.1, h + 8)),
    );

    // Nervaduras suaves de la hoja
    final veinPaint = Paint()
      ..color = const Color(0xFFC8E6C9).withValues(alpha: 0.55)
      ..strokeWidth = 1.1
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(0, -h * 0.55), const Offset(0, 2.5), veinPaint);
    canvas.drawLine(Offset(0, -h * 0.35), Offset(-w * 0.28, -1), veinPaint);
    canvas.drawLine(Offset(0, -h * 0.35), Offset(w * 0.28, -1), veinPaint);

    // Gotita de rocío reluciente sobre la hoja
    final dewX = -w * 0.22;
    final dewY = -h * 0.34;
    canvas.drawCircle(Offset(dewX, dewY), 3.2, Paint()..color = const Color(0xFFB2EBF2).withValues(alpha: 0.88));
    canvas.drawCircle(Offset(dewX - 0.9, dewY - 0.9), 1.2, Paint()..color = Colors.white);

    canvas.restore();
  }

  /// 14. Gafas 8-Bit (homenaje videojuegos retro / cultura pop): lentes pixelados con brillo arcade.
  static void _drawPixelShades(
    Canvas canvas,
    double t,
    LevGrowthStage stage, {
    double joy = 0.0,
    double sleep = 0.0,
    double sad = 0.0,
    double jumpLagY = 0.0,
    double jumpTilt = 0.0,
  }) {
    final cycle = t * 2 * pi;
    final bool isSmallStage = stage == LevGrowthStage.seed || stage == LevGrowthStage.germinating;
    final double scale = stage == LevGrowthStage.seed
        ? 0.54
        : (stage == LevGrowthStage.germinating ? 0.72 : 1.0);
    final double eyeY = isSmallStage ? 2.0 : -4.0;
    const double px = 3.2; // Tamaño de cada pixel 8-bit

    canvas.save();
    canvas.translate(0, eyeY + jumpLagY * 0.25 + sad * 1.5);
    canvas.rotate(jumpTilt * 0.35);
    canvas.scale(scale, scale);

    final darkPaint = Paint()..color = const Color(0xFF1F2933);
    final glintAlpha = (0.65 + joy * 0.35 + sin(cycle * 2.0) * 0.20 - sleep * 0.30).clamp(0.25, 1.0);
    final glintPaint = Paint()..color = Colors.white.withValues(alpha: glintAlpha);

    // Barra superior completa de los lentes pixelados (de -11px a +11px)
    canvas.drawRect(const Rect.fromLTWH(-11 * px, -2.5 * px, 22 * px, px), darkPaint);

    // Lente izquierdo escalonado (3 niveles pixelados)
    canvas.drawRect(const Rect.fromLTWH(-10 * px, -1.5 * px, 8 * px, px), darkPaint);
    canvas.drawRect(const Rect.fromLTWH(-9 * px, -0.5 * px, 6 * px, px), darkPaint);
    canvas.drawRect(const Rect.fromLTWH(-8 * px, 0.5 * px, 4 * px, px), darkPaint);

    // Lente derecho escalonado (3 niveles pixelados)
    canvas.drawRect(const Rect.fromLTWH(2 * px, -1.5 * px, 8 * px, px), darkPaint);
    canvas.drawRect(const Rect.fromLTWH(3 * px, -0.5 * px, 6 * px, px), darkPaint);
    canvas.drawRect(const Rect.fromLTWH(4 * px, 0.5 * px, 4 * px, px), darkPaint);

    // Brillo diagonal blanco estilo "Deal With It" 8-bit
    canvas.drawRect(const Rect.fromLTWH(-8 * px, -1.5 * px, px, px), glintPaint);
    canvas.drawRect(const Rect.fromLTWH(-7 * px, -0.5 * px, px, px), glintPaint);
    canvas.drawRect(const Rect.fromLTWH(-6 * px, 0.5 * px, px, px), glintPaint);

    canvas.drawRect(const Rect.fromLTWH(4 * px, -1.5 * px, px, px), glintPaint);
    canvas.drawRect(const Rect.fromLTWH(5 * px, -0.5 * px, px, px), glintPaint);
    canvas.drawRect(const Rect.fromLTWH(6 * px, 0.5 * px, px, px), glintPaint);

    canvas.restore();
  }
}
