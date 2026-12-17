import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import '../../domain/sanctuary_state.dart';
import '../../../habits/domain/micro_habit.dart';
import 'painters/lev_accessory_painter.dart';
import 'painters/lev_stage_ornaments_painter.dart';

import 'painters/lev_task_effects_painter.dart';
/// Pintor vectorial de alta precisión para "Lev: La Planta de Luz".
/// Reproducción botánica 1:1 con soporte integral para las 6 etapas reales:
/// 1. Semilla, 2. Germinando, 3. Brote, 4. Capullo, 5. Lev, 6. Espíritu del Bosque.
/// Cada etapa cuenta con silueta fiel y cinemática/animaciones independientes a 60 FPS.
class LivingSeedSpiritPainter extends CustomPainter {
  final double animationValue; // 0.0 a 1.0 (tiempo armónico continuo a 60 FPS)
  final LevEmotion emotion;
  final bool isPetting;
  final double sizeScale;
  final LevTaskAction? taskAction;
  final LevGrowthStage growthStage;
  final double growthFactor; // 0.0 a 1.0 dentro de la etapa actual

  // Factores de transición suave (0.0 a 1.0 interpolados dinámicamente)
  final double? leafWrapProgress;   // Abrazo protector envuelto
  final double? sleepProgress;      // Siesta plácida con Zzz
  final double? happyProgress;      // Cosquillas / alegría
  final double? breathingProgress;  // Respiración somática guiada profunda
  final double jumpProgress;        // Salto elástico con anticipación, ápice y aterrizaje amortiguado
  final double? curiousProgress;    // Curiosidad: inclinación lúdica y oreja alzada
  final double? sadProgress;        // Tristeza somática: alas caídas y lágrima de rocío
  final double? anxiousProgress;    // Ansiedad somática: microtemblor y respiración superficial
  final double? tiredProgress;      // Cansancio: parpadeo pesado y cabeceo
  final double? celebrateProgress;  // Celebración: giro festivo y lluvia botánica
  final double? prayProgress;       // Oración y fe: hojas en plegaria, ojos serenos y resplandor celestial
  final double evolutionProgress;   // 0.0 a 1.0: coreografía cinemática de metamorfosis al crecer de etapa
  final LevAccessory activeAccessory; // Accesorio botánico equipado
  final Offset? touchNormalizedOffset; // (-1.0 a 1.0 relativo al centro de Lev)
  final bool isFingerActive;
  final double touchDistance;

  LivingSeedSpiritPainter({
    required this.animationValue,
    required this.emotion,
    required this.isPetting,
    this.sizeScale = 1.0,
    this.taskAction,
    this.growthStage = LevGrowthStage.lev,
    this.growthFactor = 0.0,
    this.activeAccessory = LevAccessory.none,
    this.touchNormalizedOffset,
    this.isFingerActive = false,
    this.touchDistance = 999.0,
    this.leafWrapProgress,
    this.sleepProgress,
    this.happyProgress,
    this.breathingProgress,
    this.jumpProgress = 0.0,
    this.curiousProgress,
    this.sadProgress,
    this.anxiousProgress,
    this.tiredProgress,
    this.celebrateProgress,
    this.prayProgress,
    this.evolutionProgress = 0.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width * 0.5;
    final centerY = size.height * 0.48;

    final t = animationValue;
    final cycle = t * 2 * pi;

    // --- EFECTIVIDAD DE EMOCIONES (Interpolación suave 0.0 -> 1.0 sin saltos bruscos) ---
    final isJoyJumping = (emotion == LevEmotion.joyJump) || (jumpProgress > 0.0);
    final isTouchingLev = isFingerActive && touchDistance < 85.0;
    final effectiveIsPetting = isPetting || isTouchingLev;

    final effWrap = leafWrapProgress ?? (emotion == LevEmotion.sheltered ? 1.0 : 0.0);
    final effSleep = sleepProgress ?? (emotion == LevEmotion.sleeping ? 1.0 : 0.0);
    final effHappy = happyProgress ?? max(effectiveIsPetting ? 1.0 : 0.0, ((emotion == LevEmotion.happy || isJoyJumping) ? 1.0 : 0.0));
    final effBreath = breathingProgress ?? (emotion == LevEmotion.breathing ? 1.0 : 0.0);
    final effCurious = curiousProgress ?? (emotion == LevEmotion.curious ? 1.0 : 0.0);
    final effSad = sadProgress ?? (emotion == LevEmotion.sad ? 1.0 : 0.0);
    final effAnxious = anxiousProgress ?? (emotion == LevEmotion.anxious ? 1.0 : 0.0);
    final effTired = tiredProgress ?? (emotion == LevEmotion.tired ? 1.0 : 0.0);
    final effCelebrate = celebrateProgress ?? ((emotion == LevEmotion.celebrating || isJoyJumping) ? 1.0 : 0.0);
    final effPray = prayProgress ?? (emotion == LevEmotion.praying ? 1.0 : 0.0);

    // --- 1. CINEMÁTICA Y BIOMECÁNICA INDEPENDIENTE POR ETAPA (BUCLES 100% CONTINUOS C∞) ---
    // Todas las frecuencias son múltiplos enteros de cycle (2π) con armónicos secundarios
    // y desfases para lograr movimiento orgánico (Slow-In/Slow-Out + Squash & Stretch)
    // sin NINGÚN corte al reiniciar el ciclo 1.0 → 0.0.
    final double stageBaseFloatY;
    final double stageBaseSway;
    final double stageBreatheFrequency;
    final double stageBreatheAmplitude;
    final double stageJumpHeight;
    final double stageJumpSquash;
    final double stageTouchSwayMultiplier;
    final double stageTouchStretchMultiplier;
    final double stagePetSquashMultiplier;

    switch (growthStage) {
      case LevGrowthStage.seed:
        // 1. Semilla: Reposa quieta y cálida en el suelo, balanceo lento tipo tentetieso (roly-poly).
        stageBaseFloatY = 26.0 + sin(cycle) * 1.5;
        stageBaseSway = 0.07 + sin(cycle) * 0.038 + sin(cycle * 2.0 + 0.5) * 0.008;
        stageBreatheFrequency = 1.0;
        stageBreatheAmplitude = 0.022;
        stageJumpHeight = 20.0; // Saltito tierno tipo "pop" de semilla
        stageJumpSquash = 0.22;
        stageTouchSwayMultiplier = 0.40 * (1.0 + sin(cycle * 4.0) * 0.28);
        stageTouchStretchMultiplier = 0.05;
        stagePetSquashMultiplier = 0.085;
        break;

      case LevGrowthStage.germinating:
        // 2. Germinando: Despertando en la tierra, la fisura respira y el brote se estira buscando luz.
        stageBaseFloatY = 16.0 + sin(cycle) * 2.8 + cos(cycle * 2.0) * 0.5;
        stageBaseSway = sin(cycle + 0.4) * 0.034;
        stageBreatheFrequency = 1.0;
        stageBreatheAmplitude = 0.028;
        stageJumpHeight = 32.0; // Salto entusiasta al abrirse la semilla
        stageJumpSquash = 0.20;
        stageTouchSwayMultiplier = 0.30;
        stageTouchStretchMultiplier = 0.14; // Se estira mucho hacia la luz/dedo
        stagePetSquashMultiplier = 0.075;
        break;

      case LevGrowthStage.sprout:
        // 3. Brote: Ligero, curioso y juguetón; flotación vivaz con doble armónico elástico.
        stageBaseFloatY = 4.0 + sin(cycle * 2.0) * 4.2 + sin(cycle) * 2.0;
        stageBaseSway = sin(cycle * 2.0 + 0.3) * 0.036;
        stageBreatheFrequency = 2.0;
        stageBreatheAmplitude = 0.026;
        stageJumpHeight = 48.0; // Salto juguetón y alto
        stageJumpSquash = 0.20;
        stageTouchSwayMultiplier = 0.26;
        stageTouchStretchMultiplier = 0.12;
        stagePetSquashMultiplier = 0.06;
        break;

      case LevGrowthStage.bud:
        // 4. Capullo: Floreciendo con ritmo pausado; sus 4 pétalos se abren y cierran al respirar.
        stageBaseFloatY = sin(cycle) * 6.5 + sin(cycle * 2.0 + 0.8) * 1.0;
        stageBaseSway = sin(cycle + 0.6) * 0.026;
        stageBreatheFrequency = 1.0;
        stageBreatheAmplitude = 0.028;
        stageJumpHeight = 46.0;
        stageJumpSquash = 0.16;
        stageTouchSwayMultiplier = 0.20;
        stageTouchStretchMultiplier = 0.10;
        stagePetSquashMultiplier = 0.05;
        break;

      case LevGrowthStage.lev:
        // 5. Lev: Forma icónica balanceada; levitación armónica y planeo sereno de alas.
        stageBaseFloatY = sin(cycle) * 7.2 + cos(cycle * 2.0) * 0.9;
        stageBaseSway = sin(cycle + 0.3) * 0.022;
        stageBreatheFrequency = 1.0;
        stageBreatheAmplitude = 0.026;
        stageJumpHeight = 50.0;
        stageJumpSquash = 0.15;
        stageTouchSwayMultiplier = 0.18;
        stageTouchStretchMultiplier = 0.09;
        stagePetSquashMultiplier = 0.045;
        break;

      case LevGrowthStage.forestSpirit:
        // 6. Espíritu del Bosque: Forma más madura celestial; levitación cósmica multicapa C∞.
        stageBaseFloatY = sin(cycle) * 8.5 + cos(cycle * 2.0 + 0.5) * 2.2;
        stageBaseSway = sin(cycle + 0.8) * 0.024;
        stageBreatheFrequency = 1.0;
        stageBreatheAmplitude = 0.032;
        stageJumpHeight = 58.0; // Ascenso celestial divino
        stageJumpSquash = 0.12;
        stageTouchSwayMultiplier = 0.22;
        stageTouchStretchMultiplier = 0.12;
        stagePetSquashMultiplier = 0.045;
        break;
    }

    // --- 2. RESPIRACIÓN Y OSCILACIÓN BASE MODULADA (MÚLTIPLOS ENTEROS SIN COSTURA) ---
    final breatheSpeedMultiplier = (effSleep > 0.5) ? 1.0 : (effAnxious > 0.5 ? 2.0 : 1.0);
    final breathCycle = t * 2 * pi * breatheSpeedMultiplier * stageBreatheFrequency;

    final baseFloatY = stageBaseFloatY;
    final baseBreatheY = sin(breathCycle) * stageBreatheAmplitude * (effSleep > 0.5 ? 0.65 : 1.0);
    final baseBreatheX = -baseBreatheY * 0.55;
    final baseSway = stageBaseSway;

    // --- 3. CAPAS DE INTERACCIÓN SOMÁTICA (100% PERIÓDICAS EN 0..1) ---
    final deepBreatheY = sin(breathCycle) * 0.12 * effBreath;
    final deepBreatheX = -deepBreatheY * 0.55;

    final sleepSway = 0.055 * effSleep;
    final sleepFloat = (growthStage == LevGrowthStage.seed ? 2.0 : 6.0) * effSleep;

    final happySway = sin(cycle * 3.0) * 0.075 * effHappy;
    final happyFloat = sin(cycle * 2.0) * 4.0 * effHappy;

    final curiousSway = (0.12 + sin(cycle * 2.0) * 0.035) * effCurious;
    final curiousFloat = -3.0 * effCurious;

    final sadFloat = (growthStage == LevGrowthStage.seed ? 3.0 : 8.0) * effSad;
    final sadSway = -0.04 * effSad;

    final anxiousShakeX = sin(cycle * 24.0) * 1.6 * effAnxious;
    final anxiousShakeY = cos(cycle * 28.0) * 1.2 * effAnxious;

    final tiredFloat = (4.0 + sin(cycle) * 3.0) * effTired;

    // Celebración: curvatura armónica suave C∞ sin cortes
    final celebrateSway = sin(cycle * 2.0) * 0.075 * effCelebrate;
    final celebrateCycle = sin(cycle * 3.0);
    final celebrateFloat = -(celebrateCycle * celebrateCycle) * 14.0 * effCelebrate;
    final celebrateScaleY = (celebrateCycle * celebrateCycle) * 0.07 * effCelebrate;
    final celebrateScaleX = -(celebrateScaleY * 0.45);

    // --- 4. CAPA DE SALTO ELÁSTICO DE ALEGRÍA (C² CONTINUO SIN TELETRANSPORTE) ---
    double jumpFloatY = 0.0;
    double jumpScaleY = 0.0;
    double jumpScaleX = 0.0;
    double jumpSway = 0.0;

    if (jumpProgress > 0.0 && jumpProgress < 1.0) {
      final p = jumpProgress.clamp(0.0, 1.0);
      final phi = p * 2 * pi;
      final smoothEnvelope = (1.0 - cos(phi)) * 0.5;

      if (p < 0.55) {
        // Fase de impulso y vuelo ágil
        final flightPhase = (p / 0.55) * pi;
        final s = sin(flightPhase);
        jumpFloatY = -stageJumpHeight * s;
        jumpScaleY = stageJumpSquash * (s * 0.85);
        jumpScaleX = -(stageJumpSquash * 0.45) * s;
      } else {
        // Fase de aterrizaje suave y retorno continuo a cero
        final landPhase = ((p - 0.55) / 0.45) * pi;
        final s = sin(landPhase);
        jumpFloatY = (stageJumpHeight * 0.10) * s;
        jumpScaleY = -(stageJumpSquash * 0.35) * s;
        jumpScaleX = (stageJumpSquash * 0.25) * s;
      }
      jumpSway = sin(phi * 2.0) * 0.04 * smoothEnvelope;
    }

    // --- 5. REACTIVIDAD TÁCTIL Y CARICIAS ADAPTADAS A CADA ETAPA ---
    final touchX = touchNormalizedOffset?.dx.clamp(-1.0, 1.0) ?? 0.0;
    final touchY = touchNormalizedOffset?.dy.clamp(-1.0, 1.0) ?? 0.0;

    // Desplazamiento orgánico suave del cuerpo de Lev acompañando la caricia sin brusquedad
    final touchTranslateX = (touchX * 16.0);

    // Inclinación corporal elástica y tierna orientada al dedo
    final touchSway = (touchX * 0.22 * stageTouchSwayMultiplier);

    // Deformación somática sutil al acariciar
    final touchStretchY = touchY < 0
        ? -touchY * stageTouchStretchMultiplier * 0.85
        : -touchY * stageTouchStretchMultiplier * 0.45;
    final touchStretchX = -touchStretchY * 0.45;
    final touchFloatY = touchY * (stageBaseFloatY.abs() > 10 ? 4.0 : 6.0);
    final directTouchSquash = isTouchingLev ? 0.045 : 0.0;
    final pettingSquash = effectiveIsPetting ? (sin(cycle * 4.0) * stagePetSquashMultiplier * 0.65) : directTouchSquash;

    // --- 4. ACCIONES SOMÁTICAS DE TAREAS ESPECÍFICAS ---
    double taskFloatY = 0.0;
    double taskSway = 0.0;
    double taskScaleX = 0.0;
    double taskScaleY = 0.0;
    double taskShakeX = 0.0;
    double taskShakeY = 0.0;

    if (taskAction != null) {
      switch (taskAction!) {
        case LevTaskAction.breathing:
          final bCycle = sin(cycle);
          taskScaleY = bCycle * 0.14;
          taskScaleX = -bCycle * 0.06;
          break;
        case LevTaskAction.eyeRest:
          taskFloatY = sin(cycle * 0.8) * 3.0;
          break;
        case LevTaskAction.chestStretch:
          taskSway = sin(cycle) * 0.12;
          taskScaleY = sin(cycle) * 0.08;
          break;
        case LevTaskAction.soothingTouch:
          final heartPulse = sin(cycle * 2.0);
          taskScaleY = heartPulse * 0.04;
          break;
        case LevTaskAction.coldSplash:
          taskShakeX = sin(cycle * 8.0) * 1.5;
          break;
        case LevTaskAction.tensionShake:
          taskShakeX = sin(cycle * 15.0) * 3.2;
          taskShakeY = cos(cycle * 18.0) * 1.8;
          break;
        case LevTaskAction.sleepDrift:
          taskFloatY = 5.0;
          taskSway = 0.05;
          break;
        case LevTaskAction.grounding:
          taskFloatY = -baseFloatY * 0.65;
          break;
        case LevTaskAction.warmTeaHold:
          taskFloatY = sin(cycle) * 4.0;
          break;
        case LevTaskAction.prayer:
          taskFloatY = sin(cycle * 2.0) * 2.5;
          taskSway = sin(cycle * 2.0) * 0.015;
          break;
      }
    }

    final intraStageGrowth = 1.0 + (growthFactor.clamp(0.0, 1.0) * 0.055);
    final stageScaleMultiplier = _getStageScaleMultiplier(growthStage) * intraStageGrowth;

    // --- COREOGRAFÍA DE METAMORFOSIS DE CRECIMIENTO (3 ACTOS: ANTICIPACIÓN → DESTELLO → DESPLIEGUE ELÁSTICO) ---
    // Combina escala uniforme (pop-in orgánico) con squash & stretch sutil (≤9%) que preserva
    // la silueta redondeada y tierna de Lev sin estirarlo verticalmente.
    double evoScaleX = 1.0;
    double evoScaleY = 1.0;
    double evoOffsetY = 0.0;
    double evoSway = 0.0;
    final bool isEvolving = evolutionProgress > 0.0 && evolutionProgress < 1.0;
    if (isEvolving) {
      if (evolutionProgress < 0.35) {
        // Acto 1: Anticipación — compresión suave reuniendo luz interior
        final p1 = Curves.easeInOutCubic.transform((evolutionProgress / 0.35).clamp(0.0, 1.0));
        final uniformShrink = 1.0 - 0.06 * p1;
        evoScaleX = uniformShrink * (1.0 + 0.08 * p1);
        evoScaleY = uniformShrink * (1.0 - 0.09 * p1);
        evoOffsetY = 7.0 * p1;
        evoSway = sin(p1 * 6.0 * pi) * 0.026 * p1;
      } else {
        // Acto 2 y 3: Floración uniforme + rebote elástico suave tras el cambio de etapa en 0.35
        final p2 = ((evolutionProgress - 0.35) / 0.65).clamp(0.0, 1.0);
        final popUniform = 1.0 + 0.09 * sin(p2 * pi) * exp(-2.4 * p2);
        final springEnvelope = exp(-5.2 * p2) * (1.0 - p2);
        final wave = cos(p2 * 3.0 * pi);
        evoScaleX = popUniform * (1.0 - 0.07 * springEnvelope * wave);
        evoScaleY = popUniform * (1.0 + 0.08 * springEnvelope * wave);
        evoOffsetY = -12.0 * sin(p2 * pi) * exp(-2.2 * p2);
        evoSway = sin(p2 * 2.0 * pi) * 0.03 * springEnvelope;
      }
    }

    // Desacoplamiento armónico de animación: si está saltando o evolucionando, ese canal domina
    // sobre la celebración y la respiración base para evitar deformaciones acumuladas
    final evoDamp = isEvolving ? 0.25 : 1.0;
    final effectiveCelebrateFloat = (isJoyJumping ? (celebrateFloat * 0.25) : celebrateFloat) * evoDamp;
    final effectiveBaseFloat = isJoyJumping ? (baseFloatY * 0.2) : baseFloatY;

    final prayFloatY = sin(cycle) * 2.5 * effPray;
    final prayBow = sin(cycle) * 0.015 * effPray;

    final finalFloatY = effectiveBaseFloat + sleepFloat + happyFloat + curiousFloat +
        sadFloat + tiredFloat + effectiveCelebrateFloat + jumpFloatY + taskFloatY + taskShakeY + touchFloatY + prayFloatY + evoOffsetY;
    final finalSway = baseSway + sleepSway + happySway + curiousSway + sadSway +
        (celebrateSway * evoDamp) + jumpSway + taskSway + touchSway + prayBow + evoSway;
    final finalScaleY = (1.0 + baseBreatheY + deepBreatheY + jumpScaleY + taskScaleY + touchStretchY - pettingSquash + (celebrateScaleY * evoDamp)) * evoScaleY;
    final finalScaleX = (1.0 + baseBreatheX + deepBreatheX + jumpScaleX + taskScaleX + touchStretchX + pettingSquash + (celebrateScaleX * evoDamp)) * evoScaleX;

    // Auto-ajuste de escala inteligente: garantiza que Lev nunca desborde recuadros ni tarjetas pequeñas
    // En un lienzo grande (270px+) mantiene su tamaño completo (1.0). En cuadros de 120-190px se auto-escala con holgura visual.
    final minDim = min(size.width, size.height);
    final autoFitScale = (minDim / 270.0).clamp(0.20, 1.0);
    final totalScale = sizeScale * stageScaleMultiplier * autoFitScale;

    // Factor de paralaje 2.5D suave al acariciar o seguir el dedo (-0.75 a +0.75)
    final double yaw = (touchX * 0.65).clamp(-0.75, 0.75);

    // Sombra de contacto en el suelo (independiente del salto para dar peso y flotación 3D real)
    _drawGroundContactShadow(
      canvas,
      centerX: centerX + anxiousShakeX + taskShakeX + touchTranslateX,
      centerY: centerY,
      totalScale: totalScale,
      floatOffsetY: finalFloatY - stageBaseFloatY,
      yaw: yaw,
    );

    canvas.save();
    canvas.translate(centerX + anxiousShakeX + taskShakeX + touchTranslateX, centerY + finalFloatY + anxiousShakeY);
    canvas.rotate(finalSway);
    canvas.scale(totalScale * finalScaleX, totalScale * finalScaleY);

    // 0. Elementos traseros de etapa suprema (Orbes orbitales que pasan por detrás)
    if (growthStage == LevGrowthStage.forestSpirit) {
      LevStageOrnamentsPainter.drawForestSpiritOrbs(canvas, t, inFront: false);
    }

    // 1. Resplandor áurico ambiental adaptativo
    _drawAmbientAura(canvas, t, effSleep, effBreath, effAnxious, effCelebrate, effPray: effPray);

    // 2. Alas suculentas / Follaje según la etapa de crecimiento reactivo
    _drawGrowthFoliage(
      canvas,
      t,
      effWrap,
      effSleep,
      effHappy,
      effSad,
      effCurious,
      effPray: effPray,
      effectiveIsPetting: effectiveIsPetting,
      touchX: touchX,
      touchY: touchY,
      isFingerActive: isFingerActive,
    );

    // 3. Tallo / Base Inferior con sombreado cilíndrico 3D
    _drawStemBase(canvas, yaw: yaw);

    // 4. Bulbo de Semilla / Cuerpo de Llama con volumen Clay 3D mate (sombras profundas + brillos suaves)
    _drawFlameBulb(canvas, t, effBreath, effAnxious, yaw: yaw);

    // 5. Cáliz Frontal / Sépalos de protección con profundidad 3D
    _drawFrontCalyx(canvas, t, yaw: yaw);

    // 6. Rostro de Lev con transición fluida entre expresiones y seguimiento de dedo
    _drawZenFace(
      canvas,
      t,
      effSleep,
      effHappy,
      effSad,
      effCurious,
      effTired,
      effAnxious,
      effPray: effPray,
      touchGazeOffset: Offset(touchX * 9.5, touchY * 7.0),
      isTouchingLev: isTouchingLev,
      isFingerActive: isFingerActive,
      effectiveIsPetting: effectiveIsPetting,
    );

    // 7. Detalles botánicos ornamentales según etapa reactiva al dedo y caricias
    _drawStageOrnaments(
      canvas,
      t,
      effCelebrate,
      effectiveIsPetting: effectiveIsPetting,
      touchX: touchX,
      touchY: touchY,
      isFingerActive: isFingerActive,
    );

    // 8. Efectos y partículas emocionales
    if (effSleep > 0.05) {
      _drawSleepingZzz(canvas, t, effSleep);
    }
    if (effPray > 0.05) {
      _drawPrayerGraceParticles(canvas, t, effPray);
    }
    if (effHappy > 0.05 || isPetting) {
      _drawMagicSpores(canvas, t, max(effHappy, isPetting ? 1.0 : 0.0));
    }
    if (effSad > 0.05) {
      _drawDewdropTear(canvas, t, effSad);
    }
    if (effCelebrate > 0.05) {
      _drawCelebrationConfetti(canvas, t, effCelebrate);
    }
    if (jumpProgress > 0.20 && jumpProgress < 0.85) {
      _drawJoySparks(canvas, jumpProgress);
    }

    // 9. Elementos frontales de etapa suprema (Orbes que pasan por delante)
    if (growthStage == LevGrowthStage.forestSpirit) {
      LevStageOrnamentsPainter.drawForestSpiritOrbs(canvas, t, inFront: true);
    }

    // 10. Efectos somáticos específicos de tarea
    if (taskAction != null) {
      _drawTaskEffects(canvas, t);
    }

    // 11. Accesorio botánico equipado (adaptado a la etapa, emociones y física de salto)
    if (activeAccessory != LevAccessory.none) {
      _drawAccessory(
        canvas,
        t,
        activeAccessory,
        effHappy: effHappy,
        effSleep: effSleep,
        effSad: effSad,
        effAnxious: effAnxious,
        effCelebrate: effCelebrate,
        effBreath: effBreath,
        effectiveIsPetting: effectiveIsPetting,
      );
    }

    canvas.restore();

    // 12. Efectos atmosféricos de metamorfosis (en espacio de lienzo sin distorsionar por squash/stretch)
    if (evolutionProgress > 0.0 && evolutionProgress < 1.0) {
      canvas.save();
      canvas.translate(centerX, centerY + finalFloatY);
      canvas.scale(autoFitScale, autoFitScale);
      _drawEvolutionMetamorphosisFx(canvas, evolutionProgress);
      canvas.restore();
    }
  }

  double _getStageScaleMultiplier(LevGrowthStage stage) {
    switch (stage) {
      case LevGrowthStage.seed:
        return 0.76;
      case LevGrowthStage.germinating:
        return 0.86;
      case LevGrowthStage.sprout:
        return 0.94;
      case LevGrowthStage.bud:
        return 1.04;
      case LevGrowthStage.lev:
        return 1.16;
      case LevGrowthStage.forestSpirit:
        return 1.24;
    }
  }

  void _drawAmbientAura(
    Canvas canvas,
    double t,
    double effSleep,
    double effBreath,
    double effAnxious,
    double effCelebrate, {
    double effPray = 0.0,
  }) {
    var baseAlpha = 0.32;
    var baseRadius = 170.0;
    Color auraColor = const Color(0xFFFFE899);

    switch (growthStage) {
      case LevGrowthStage.seed:
        baseRadius = 128.0;
        baseAlpha = 0.34;
        auraColor = const Color(0xFFFFE28A);
        break;
      case LevGrowthStage.germinating:
        baseRadius = 152.0;
        baseAlpha = 0.36;
        auraColor = const Color(0xFFFFE594);
        break;
      case LevGrowthStage.sprout:
        baseRadius = 168.0;
        baseAlpha = 0.36;
        auraColor = const Color(0xFFFFE899);
        break;
      case LevGrowthStage.bud:
        baseRadius = 192.0;
        baseAlpha = 0.38;
        auraColor = const Color(0xFFFFECB3);
        break;
      case LevGrowthStage.lev:
        baseRadius = 212.0;
        baseAlpha = 0.42;
        auraColor = const Color(0xFFFFE899);
        break;
      case LevGrowthStage.forestSpirit:
        baseRadius = 232.0;
        baseAlpha = 0.46;
        auraColor = const Color(0xFFE8F5E9);
        break;
    }

    if (effPray > 0.05) {
      auraColor = const Color(0xFFFFD54F);
      baseAlpha = (baseAlpha + 0.24 * effPray).clamp(0.20, 0.75);
      baseRadius += 35.0 * effPray;
    }

    final sleepAlphaMod = lerpDouble(0.0, -0.16, effSleep)!;
    final breathingPulse = (sin(t * 2 * pi) + 1.0) * 0.5 * 0.28 * effBreath;
    final celebratePulse = (sin(t * 4 * pi) + 1.0) * 0.5 * 0.15 * effCelebrate;
    final finalAlpha = (baseAlpha + sleepAlphaMod + breathingPulse + celebratePulse).clamp(0.10, 0.70);

    final breathingRadiusMod = (sin(t * 2 * pi) + 1.0) * 0.5 * 45.0 * effBreath;
    final sleepRadiusMod = lerpDouble(0.0, -35.0, effSleep)!;
    final finalRadius = baseRadius + breathingRadiusMod + sleepRadiusMod;

    final auraPaint = Paint()
      ..color = auraColor.withValues(alpha: finalAlpha)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 38);

    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, -20), width: finalRadius, height: finalRadius * 1.25),
      auraPaint,
    );

    if (growthStage == LevGrowthStage.forestSpirit) {
      final divineGlow = Paint()
        ..color = const Color(0xFFFFD54F).withValues(alpha: 0.18 + sin(t * 2 * pi) * 0.08)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 65);
      canvas.drawCircle(const Offset(0, -26), finalRadius * 0.75, divineGlow);
    }

    if (effPray > 0.05) {
      final prayerGlow = Paint()
        ..color = const Color(0xFFFFE082).withValues(alpha: (0.26 + sin(t * 2 * pi) * 0.12) * effPray)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 55);
      canvas.drawCircle(const Offset(0, -20), finalRadius * 0.85, prayerGlow);
    }
  }

  void _drawGrowthFoliage(
    Canvas canvas,
    double t,
    double effWrap,
    double effSleep,
    double effHappy,
    double effSad,
    double effCurious, {
    double effPray = 0.0,
    required bool effectiveIsPetting,
    required double touchX,
    required double touchY,
    required bool isFingerActive,
  }) {
    final cycle = t * 2 * pi;
    final baseFlutter = sin(cycle + 0.5) * 0.022;
    final happyFlutter = sin(cycle * 3.0) * 0.08 * effHappy;

    var leftAngle = -0.36 + baseFlutter + happyFlutter;
    var rightAngle = 0.36 - baseFlutter - happyFlutter;

    leftAngle += -0.14 * effCurious;
    rightAngle += 0.28 * effCurious;

    leftAngle = lerpDouble(leftAngle, -0.18, effSad)!;
    rightAngle = lerpDouble(rightAngle, 0.18, effSad)!;

    leftAngle = lerpDouble(leftAngle, -0.82, effWrap)!;
    rightAngle = lerpDouble(rightAngle, 0.82, effWrap)!;

    if (effWrap < 0.5) {
      leftAngle = lerpDouble(leftAngle, -0.22, effSleep)!;
      rightAngle = lerpDouble(rightAngle, 0.22, effSleep)!;
    }

    if (effPray > 0.05) {
      // Manos/hojas unidas en reverente oración hacia el corazón
      leftAngle = lerpDouble(leftAngle, -0.74, effPray)!;
      rightAngle = lerpDouble(rightAngle, 0.74, effPray)!;
    }

    if (taskAction != null) {
      switch (taskAction!) {
        case LevTaskAction.chestStretch:
          leftAngle = -0.62 + sin(cycle) * 0.08;
          rightAngle = 0.62 - sin(cycle) * 0.08;
          break;
        case LevTaskAction.soothingTouch:
          leftAngle = -0.84 + sin(cycle * 2.0) * 0.03;
          rightAngle = 0.84 - sin(cycle * 2.0) * 0.03;
          break;
        case LevTaskAction.eyeRest:
          leftAngle = -0.76;
          rightAngle = 0.76;
          break;
        case LevTaskAction.warmTeaHold:
          leftAngle = -0.58;
          rightAngle = 0.58;
          break;
        case LevTaskAction.prayer:
          leftAngle = -0.74 + sin(cycle) * 0.03;
          rightAngle = 0.74 - sin(cycle) * 0.03;
          break;
        default:
          break;
      }
    }

    switch (growthStage) {
      case LevGrowthStage.seed:
        // 1. Semilla: sin hojas externas, solo esporas doradas sutiles al acariciar
        if (effectiveIsPetting) {
          _drawSeedWarmSpores(canvas, t, touchX: touchX);
        }
        break;

      case LevGrowthStage.germinating:
        // 2. Germinando: sin hojas inferiores aún (su brote crece arriba en StageOrnaments)
        if (effectiveIsPetting) {
          _drawSeedWarmSpores(canvas, t, touchX: touchX);
        }
        break;

      case LevGrowthStage.sprout:
        // 3. Brote: dos hojitas acunadas abrazando la base inferior (100% sin costura)
        final cupBreath = sin(cycle * 2.0) * 0.035;
        final petFlutter = effectiveIsPetting ? sin(cycle * 10.0) * 0.14 : 0.0;
        final sproutLeft = 0.38 + cupBreath + (touchX * 0.08) + petFlutter + (effWrap * -0.45);
        final sproutRight = -0.38 - cupBreath + (touchX * 0.08) - petFlutter + (effWrap * 0.45);
        _drawCuppedBaseLeaves(canvas, sproutLeft, sproutRight, const Size(52, 24), yOffset: 44.0);
        break;

      case LevGrowthStage.bud:
        // 4. Capullo: 2 hojas externas abiertas en forma de loto (las 2 internas van en _drawFrontCalyx)
        final bloomBreath = sin(cycle) * 0.055;
        final petOpen = effectiveIsPetting ? -0.10 + sin(cycle * 8.0) * 0.08 : 0.0;
        final budLeft = 0.32 + bloomBreath + petOpen + (touchX * 0.08) + (effWrap * -0.50);
        final budRight = -0.32 - bloomBreath - petOpen + (touchX * 0.08) + (effWrap * 0.50);
        _drawCuppedBaseLeaves(canvas, budLeft, budRight, const Size(78, 34), yOffset: 50.0);
        break;

      case LevGrowthStage.lev:
        // 5. Lev icónico: dos alas-hojas amplias desplegadas horizontalmente con elegancia
        final levLeft = leftAngle + (touchX * 0.08) + (effectiveIsPetting ? sin(cycle * 6.0) * 0.10 : 0.0);
        final levRight = rightAngle + (touchX * 0.08) - (effectiveIsPetting ? sin(cycle * 6.0) * 0.10 : 0.0);
        _drawSucculentPair(canvas, levLeft, levRight, const Size(98, 42), 2.0);
        break;

      case LevGrowthStage.forestSpirit:
        // 6. Espíritu del Bosque: mismo par elegante de hojas principales (sin hojas sobrantes), más plenas y suaves
        final spiritFlutter = effectiveIsPetting ? sin(cycle * 6.0) * 0.11 : sin(cycle * 2.0) * 0.045;
        final spiritLeft = leftAngle + (touchX * 0.08) + spiritFlutter;
        final spiritRight = rightAngle + (touchX * 0.08) - spiritFlutter;
        _drawSucculentPair(canvas, spiritLeft, spiritRight, const Size(106, 45), 2.0);
        break;
    }
  }

  void _drawSeedWarmSpores(Canvas canvas, double t, {required double touchX}) {
    for (int i = 0; i < 8; i++) {
      final phase = (t + i / 8.0) % 1.0;
      final sx = sin(phase * 2 * pi + i * 1.3) * 44.0 + touchX * 14.0;
      final sy = 20.0 - phase * 75.0;
      final sporeAlpha = sin(phase * pi) * 0.85;
      final sporePaint = Paint()
        ..color = const Color(0xFFFFE082).withValues(alpha: sporeAlpha)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
      canvas.drawCircle(Offset(sx, sy), 2.8, sporePaint);
    }
  }

  /// Hojas acunadas en la base para las etapas Brote y Capullo (fiel a la referencia).
  void _drawCuppedBaseLeaves(
    Canvas canvas,
    double leftAngle,
    double rightAngle,
    Size leafSize, {
    required double yOffset,
  }) {
    canvas.save();
    canvas.translate(-4, yOffset);
    canvas.rotate(leftAngle);
    _drawSingleSucculentLeaf(
      canvas,
      leafSize,
      const Color(0xFF1F6A52),
      const Color(0xFF4BB596),
      isLeft: true,
    );
    canvas.restore();

    canvas.save();
    canvas.translate(4, yOffset);
    canvas.rotate(rightAngle);
    _drawSingleSucculentLeaf(
      canvas,
      leafSize,
      const Color(0xFF1F6A52),
      const Color(0xFF4BB596),
      isLeft: false,
    );
    canvas.restore();
  }

  void _drawSucculentPair(
    Canvas canvas,
    double leftAngle,
    double rightAngle,
    Size leafSize,
    double yOffset, {
    bool hasVeins = false,
    bool celestialGlow = false,
  }) {
    canvas.save();
    canvas.translate(-8, 54 + yOffset);
    canvas.rotate(leftAngle);
    _drawSingleSucculentLeaf(
      canvas,
      leafSize,
      const Color(0xFF287A60),
      const Color(0xFF45A586),
      isLeft: true,
      hasVeins: hasVeins,
      celestialGlow: celestialGlow,
    );
    canvas.restore();

    canvas.save();
    canvas.translate(8, 54 + yOffset);
    canvas.rotate(rightAngle);
    _drawSingleSucculentLeaf(
      canvas,
      leafSize,
      const Color(0xFF287A60),
      const Color(0xFF45A586),
      isLeft: false,
      hasVeins: hasVeins,
      celestialGlow: celestialGlow,
    );
    canvas.restore();
  }

  void _drawSingleSucculentLeaf(
    Canvas canvas,
    Size size,
    Color baseColor,
    Color tipColor, {
    required bool isLeft,
    bool hasVeins = false,
    bool celestialGlow = false,
  }) {
    final path = Path();
    final sign = isLeft ? -1.0 : 1.0;
    final w = size.width * sign;
    final h = size.height;

    path.moveTo(0, 0);
    path.cubicTo(
      w * 0.30, -h * 0.60,
      w * 0.85, -h * 0.35,
      w, 0,
    );
    path.cubicTo(
      w * 0.85, h * 0.45,
      w * 0.30, h * 0.30,
      0, 0,
    );
    path.close();

    final leafRect = Rect.fromCenter(
      center: Offset(w * 0.5, 0),
      width: size.width,
      height: size.height,
    );

    // Sombra proyectada firme detrás de cada hoja para dar profundidad 3D marcada
    canvas.save();
    canvas.translate(0, 4.2);
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFF103B2E).withValues(alpha: 0.24)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.5),
    );
    canvas.restore();

    canvas.save();
    canvas.clipPath(path);

    // Degradado base orgánico con contraste vertical 3D fuerte (lomo iluminado → vientre sombreado)
    final deepShade = Color.lerp(baseColor, const Color(0xFF0A2E23), 0.56)!;
    final leafPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [tipColor, baseColor, deepShade],
        stops: const [0.0, 0.50, 1.0],
      ).createShader(leafRect);
    canvas.drawPath(path, leafPaint);

    // Faceta superior mate (cresta botánica 3D sin brillo plástico)
    final upperFacet = Path()
      ..moveTo(0, 0)
      ..cubicTo(w * 0.30, -h * 0.60, w * 0.85, -h * 0.35, w, 0)
      ..quadraticBezierTo(w * 0.48, -h * 0.06, 0, 0)
      ..close();
    canvas.drawPath(
      upperFacet,
      Paint()
        ..color = const Color(0xFFA2EBD2).withValues(alpha: 0.20)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5),
    );

    // Oclusión ambiental profunda donde la hoja nace del cuerpo de Lev
    canvas.drawCircle(
      Offset.zero,
      h * 0.50,
      Paint()
        ..color = const Color(0xFF0B3025).withValues(alpha: 0.48)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6.5),
    );

    canvas.restore();

    if (celestialGlow) {
      final glowPaint = Paint()
        ..color = const Color(0xFF80E2BF).withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
      canvas.drawPath(path, glowPaint);
    }

    final highlightPaint = Paint()
      ..color = const Color(0xFF74CEB2).withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawPath(path, highlightPaint);

    if (hasVeins) {
      final veinPaint = Paint()
        ..color = const Color(0xFFD4F7DC).withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 1.4;

      final veinPath = Path();
      veinPath.moveTo(0, 0);
      veinPath.quadraticBezierTo(w * 0.45, -h * 0.15, w * 0.88, -h * 0.05);

      veinPath.moveTo(w * 0.35, -h * 0.12);
      veinPath.quadraticBezierTo(w * 0.50, -h * 0.35, w * 0.65, -h * 0.30);

      veinPath.moveTo(w * 0.55, -h * 0.10);
      veinPath.quadraticBezierTo(w * 0.70, h * 0.15, w * 0.80, h * 0.18);

      canvas.drawPath(veinPath, veinPaint);
    }
  }

  void _drawGroundContactShadow(
    Canvas canvas, {
    required double centerX,
    required double centerY,
    required double totalScale,
    required double floatOffsetY,
    required double yaw,
  }) {
    final double baseY;
    final double baseWidth;
    switch (growthStage) {
      case LevGrowthStage.seed:
        baseY = 66.0;
        baseWidth = 60.0;
        break;
      case LevGrowthStage.germinating:
        baseY = 74.0;
        baseWidth = 74.0;
        break;
      case LevGrowthStage.sprout:
        baseY = 74.0;
        baseWidth = 86.0;
        break;
      case LevGrowthStage.bud:
        baseY = 82.0;
        baseWidth = 98.0;
        break;
      case LevGrowthStage.lev:
        baseY = 108.0;
        baseWidth = 110.0;
        break;
      case LevGrowthStage.forestSpirit:
        baseY = 114.0;
        baseWidth = 122.0;
        break;
    }

    // Al saltar hacia arriba (floatOffsetY negativo), la sombra se achica y aclara sutilmente
    final liftFactor = (-floatOffsetY / 45.0).clamp(-0.15, 0.65);
    final shadowScale = (1.0 - liftFactor * 0.28).clamp(0.65, 1.08);
    final alphaFactor = (1.0 - liftFactor * 0.35).clamp(0.45, 1.0);

    canvas.save();
    canvas.translate(centerX - yaw * 4.5 * totalScale, centerY + baseY * totalScale);
    canvas.scale(totalScale * shadowScale, totalScale * shadowScale);

    // Halo exterior difuso
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: baseWidth * 1.26, height: 21),
      Paint()
        ..color = const Color(0xFF3E6C57).withValues(alpha: 0.13 * alphaFactor)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 11),
    );
    // Núcleo firme de oclusión de contacto
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: baseWidth * 0.72, height: 10.5),
      Paint()
        ..color = const Color(0xFF1F493A).withValues(alpha: 0.22 * alphaFactor)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    canvas.restore();
  }

  /// Aplica sombreado volumétrico "Matte Clay 3D" (sombras profundas + brillos suaves mate)
  /// recortado con precisión dentro de la silueta de cada etapa.
  void _applyClay3DVolumeOverlay(
    Canvas canvas,
    Path bulbPath, {
    required double yaw,
    bool hasFrontCalyxOcclusion = false,
  }) {
    final bounds = bulbPath.getBounds();

    canvas.save();
    canvas.clipPath(bulbPath);

    // 1. Sombra de volumen esférico FUERTE (envuelve la curvatura derecha e inferior para un 3D rotundo)
    final lightAlignX = -0.48 + yaw * 0.28;
    const lightAlignY = -0.46;
    canvas.drawRect(
      bounds.inflate(4),
      Paint()
        ..shader = RadialGradient(
          center: Alignment(lightAlignX, lightAlignY),
          radius: 1.04,
          stops: const [0.0, 0.44, 0.72, 1.0],
          colors: [
            Colors.transparent,
            Colors.transparent,
            const Color(0xFF175542).withValues(alpha: 0.28),
            const Color(0xFF0D382B).withValues(alpha: 0.56),
          ],
        ).createShader(bounds),
    );

    // 1b. Calidez interior sutil en el hemisferio iluminado (sin lavar la sombra)
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(bounds.center.dx - bounds.width * 0.12, bounds.center.dy - bounds.height * 0.14),
        width: bounds.width * 0.56,
        height: bounds.height * 0.44,
      ),
      Paint()
        ..color = const Color(0xFFFFF9D6).withValues(alpha: 0.20)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16),
    );

    // 2. Luz de rebote suave desde la pradera (mantiene la sombra profunda viva y escultórica)
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(bounds.center.dx + bounds.width * 0.22, bounds.bottom - 5),
        width: bounds.width * 0.72,
        height: 24,
      ),
      Paint()
        ..color = const Color(0xFFB5F0D6).withValues(alpha: 0.30)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );

    // 3. Luz especular MATE muy suave (sin reflejo plástico)
    final specX = bounds.center.dx - bounds.width * (0.20 - yaw * 0.12);
    final specY = bounds.center.dy - bounds.height * 0.18;
    canvas.save();
    canvas.translate(specX, specY);
    canvas.rotate(-0.40 + yaw * 0.18);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: bounds.width * 0.24, height: bounds.height * 0.13),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.22)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 11),
    );
    canvas.restore();

    // 4. Contorno luminoso interior sutil (fresnel suave)
    canvas.drawPath(
      bulbPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..color = const Color(0xFFFFFBE6).withValues(alpha: 0.22)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.0),
    );

    // 5. Oclusión ambiental profunda donde se une el cáliz frontal
    if (hasFrontCalyxOcclusion) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(yaw * 6.0, bounds.bottom - 10),
          width: bounds.width * 0.56,
          height: 28,
        ),
        Paint()
          ..color = const Color(0xFF0E3B2D).withValues(alpha: 0.36)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7.5),
      );
    }

    canvas.restore();
  }

  void _drawStemBase(Canvas canvas, {double yaw = 0.0}) {
    // Solo Lev y Espíritu del Bosque tienen la hoja-raíz central inferior apuntando hacia abajo
    if (growthStage != LevGrowthStage.lev && growthStage != LevGrowthStage.forestSpirit) {
      return;
    }

    canvas.save();
    canvas.translate(yaw * 3.0, 0);

    final path = Path();
    path.moveTo(-10, 52);
    path.cubicTo(-14, 75, -6, 92, 0, 98);
    path.cubicTo(6, 92, 14, 75, 10, 52);
    path.close();

    final stemPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [Color(0xFF399476), Color(0xFF216C54), Color(0xFF103C2E)],
      ).createShader(const Rect.fromLTWH(-15, 50, 30, 50));

    canvas.drawPath(path, stemPaint);

    // Sombra de contacto proyectada por el cuerpo sobre el nacimiento del tallo
    canvas.save();
    canvas.clipPath(path);
    canvas.drawOval(
      const Rect.fromLTWH(-14, 46, 28, 18),
      Paint()
        ..color = const Color(0xFF0C3025).withValues(alpha: 0.45)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    canvas.restore();

    canvas.restore();
  }

  void _drawFlameBulb(Canvas canvas, double t, double effBreath, double effAnxious, {double yaw = 0.0}) {
    final bulbPath = Path();

    if (growthStage == LevGrowthStage.seed) {
      // 1. Semilla: gota-semilla pequeñita, cálida y ligeramente inclinada a la derecha (sin rostro)
      final apex = Offset(10.0 + yaw * 5.0, -44.0);
      bulbPath.moveTo(apex.dx, apex.dy);
      bulbPath.cubicTo(18.0, -24.0, 34.0, -4.0, 30.0, 14.0);
      bulbPath.cubicTo(26.0, 30.0, 12.0, 36.0, -2.0, 36.0);
      bulbPath.cubicTo(-18.0, 36.0, -30.0, 24.0, -28.0, 8.0);
      bulbPath.cubicTo(-26.0, -10.0, -8.0, -28.0, apex.dx, apex.dy);
      bulbPath.close();

      final rect = const Rect.fromLTWH(-32, -46, 68, 86);
      final seedShader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: [0.0, 0.44, 0.76, 1.0],
        colors: [
          Color(0xFFFFD85A),
          Color(0xFFFFF1A8),
          Color(0xFF83D5B9),
          Color(0xFF3E9A7D),
        ],
      ).createShader(rect);

      canvas.drawPath(bulbPath, Paint()..shader = seedShader);
      _applyClay3DVolumeOverlay(canvas, bulbPath, yaw: yaw);

      // Latido embrionario cálido en el núcleo de la semilla
      final heartbeat = (sin(t * 4 * pi) + 1.0) * 0.5;
      final heartGlow = Paint()
        ..color = const Color(0xFFFFF5C0).withValues(alpha: 0.28 + heartbeat * 0.24)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
      canvas.drawCircle(const Offset(2, 0), 13 + heartbeat * 4, heartGlow);
      return;
    }

    if (growthStage == LevGrowthStage.germinating) {
      // 2. Germinando: gota-semilla un poco más llena con fisura curva luminosa (sin rostro todavía)
      final apex = Offset(4.0 + yaw * 5.0, -58.0);
      bulbPath.moveTo(apex.dx, apex.dy);
      bulbPath.cubicTo(16.0, -34.0, 44.0, -8.0, 42.0, 16.0);
      bulbPath.cubicTo(40.0, 36.0, 20.0, 46.0, 0.0, 48.0);
      bulbPath.cubicTo(-22.0, 46.0, -42.0, 34.0, -42.0, 14.0);
      bulbPath.cubicTo(-42.0, -12.0, -14.0, -36.0, apex.dx, apex.dy);
      bulbPath.close();

      final rect = const Rect.fromLTWH(-46, -60, 92, 112);
      final germShader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: [0.0, 0.42, 0.72, 1.0],
        colors: [
          Color(0xFFFFD54F),
          Color(0xFFFFF0A8),
          Color(0xFF7FD3B6),
          Color(0xFF2E856A),
        ],
      ).createShader(rect);

      canvas.drawPath(bulbPath, Paint()..shader = germShader);
      _applyClay3DVolumeOverlay(canvas, bulbPath, yaw: yaw);

      // Fisura luminosa curva de germinación descendiendo por el frente (2 ciclos exactos)
      final pulse = (sin(t * 4 * pi) + 1.0) * 0.5;
      final fissurePath = Path()
        ..moveTo(4.0 + yaw * 5.0, -54.0)
        ..cubicTo(-8.0 + yaw * 4.0, -28.0, -4.0 + yaw * 4.0, -2.0, 12.0 + yaw * 4.0, 22.0)
        ..quadraticBezierTo(18.0 + yaw * 4.0, 32.0, 14.0 + yaw * 4.0, 42.0);

      final fissureGlow = Paint()
        ..color = const Color(0xFFFFFBE6).withValues(alpha: 0.42 + pulse * 0.30)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6.5
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
      canvas.drawPath(fissurePath, fissureGlow);

      final fissureCore = Paint()
        ..color = const Color(0xFF56B898).withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round;
      canvas.drawPath(fissurePath, fissureCore);
      return;
    }

    // 3. Brote, 4. Capullo, 5. Lev, 6. Espíritu del Bosque — silueta gota de luz con proporciones por etapa
    final bool isSprout = growthStage == LevGrowthStage.sprout;
    final bool isBud = growthStage == LevGrowthStage.bud;
    final double apexY = isSprout ? -74.0 : (isBud ? -86.0 : -96.0);
    final double apexX = (isSprout ? 0.0 : (isBud ? 2.0 : 6.0)) + yaw * 5.5;
    final double sideW = isSprout ? 48.0 : (isBud ? 53.0 : 56.0);
    final double baseY = isSprout ? 54.0 : (isBud ? 60.0 : 64.0);

    bulbPath.moveTo(apexX, apexY);
    bulbPath.cubicTo(apexX + 12.0, apexY + 24.0, sideW, -22.0, sideW, 14.0);
    bulbPath.cubicTo(sideW, baseY - 20.0, sideW * 0.50, baseY - 6.0, 0.0, baseY);
    bulbPath.cubicTo(-sideW * 0.50, baseY - 6.0, -sideW, baseY - 20.0, -sideW, 14.0);
    bulbPath.cubicTo(-sideW, -22.0, apexX - 18.0, apexY + 24.0, apexX, apexY);
    bulbPath.close();

    final bulbRect = Rect.fromLTWH(-60, apexY - 4, 120, baseY - apexY + 10);

    List<Color> bulbColors = [
      const Color(0xFFFFCF43),
      const Color(0xFFFFEEA8),
      const Color(0xFF76CBAE),
      const Color(0xFF287B61),
    ];

    if (growthStage == LevGrowthStage.forestSpirit) {
      bulbColors = [
        const Color(0xFFFFF9C4),
        const Color(0xFFFFE082),
        const Color(0xFF80E2BF),
        const Color(0xFF1B5E49),
      ];
    }

    final bulbShader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      stops: const [0.0, 0.42, 0.68, 1.0],
      colors: bulbColors,
    ).createShader(bulbRect);

    canvas.drawPath(bulbPath, Paint()..shader = bulbShader);
    _applyClay3DVolumeOverlay(
      canvas,
      bulbPath,
      yaw: yaw,
      hasFrontCalyxOcclusion: !isSprout,
    );

    // Resplandor sutil solo al respirar profundo (sin lavar el volumen 3D en reposo)
    if (effBreath > 0.05) {
      final breathingGlow = (sin(t * 2 * pi) + 1.0) * 0.5 * 0.26 * effBreath;
      final faceGlowPaint = Paint()
        ..color = const Color(0xFFFFFBE8).withValues(alpha: breathingGlow.clamp(0.0, 0.35))
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);
      canvas.drawCircle(Offset(yaw * 8.0, -6), 30, faceGlowPaint);
    }
  }

  void _drawFrontCalyx(Canvas canvas, double t, {double yaw = 0.0}) {
    // Semilla, Germinando y Brote no llevan sépalos frontales de cáliz; Capullo, Lev y Espíritu sí
    if (growthStage == LevGrowthStage.seed ||
        growthStage == LevGrowthStage.germinating ||
        growthStage == LevGrowthStage.sprout) {
      return;
    }

    canvas.save();
    canvas.translate(yaw * 8.0, 0);

    final isBud = growthStage == LevGrowthStage.bud;
    final breathOpen = isBud ? sin(t * 2 * pi) * 2.5 : 0.0;
    final sepalColor = const Color(0xFF7FD5B9);
    final sepalMid = const Color(0xFF338E72);
    final sepalDeep = const Color(0xFF174F3E);

    final leftSepal = Path();
    leftSepal.moveTo(0, isBud ? 62 : 68);
    leftSepal.cubicTo(-12 - breathOpen, isBud ? 54 : 62, -26 - breathOpen, isBud ? 36 : 48, -22 - breathOpen, isBud ? 20 : 32);
    leftSepal.cubicTo(-14, isBud ? 34 : 40, -6, isBud ? 50 : 55, 0, isBud ? 62 : 68);
    leftSepal.close();

    final rightSepal = Path();
    rightSepal.moveTo(0, isBud ? 62 : 68);
    rightSepal.cubicTo(12 + breathOpen, isBud ? 54 : 62, 26 + breathOpen, isBud ? 36 : 48, 22 + breathOpen, isBud ? 20 : 32);
    rightSepal.cubicTo(14, isBud ? 34 : 40, 6, isBud ? 50 : 55, 0, isBud ? 62 : 68);
    rightSepal.close();

    // Sombra suave detrás de los sépalos para separarlos en 3D del abdomen
    final sepalShadow = Paint()
      ..color = const Color(0xFF114032).withValues(alpha: 0.24)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0);
    canvas.drawPath(leftSepal.shift(const Offset(-1, 2)), sepalShadow);
    canvas.drawPath(rightSepal.shift(const Offset(1, 2)), sepalShadow);

    final leftPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        stops: const [0.0, 0.50, 1.0],
        colors: [sepalDeep, sepalMid, sepalColor],
      ).createShader(const Rect.fromLTWH(-30, 18, 30, 50));
    canvas.drawPath(leftSepal, leftPaint);

    final rightPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        stops: const [0.0, 0.50, 1.0],
        colors: [sepalDeep, sepalMid, sepalColor],
      ).createShader(const Rect.fromLTWH(0, 18, 30, 50));
    canvas.drawPath(rightSepal, rightPaint);

    // Borde sutil mate en los sépalos
    final edgePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = const Color(0xFFBDF3E0).withValues(alpha: 0.24);
    canvas.drawPath(leftSepal, edgePaint);
    canvas.drawPath(rightSepal, edgePaint);

    if (growthStage == LevGrowthStage.forestSpirit) {
      final centerSepal = Path();
      centerSepal.moveTo(0, 72);
      centerSepal.cubicTo(-8, 56, 0, 42, 0, 38);
      centerSepal.cubicTo(0, 42, 8, 56, 0, 72);
      centerSepal.close();

      final centerPaint = Paint()
        ..shader = const LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [Color(0xFF1B5B47), Color(0xFF70C5A9)],
        ).createShader(const Rect.fromLTWH(-10, 36, 20, 38));
      canvas.drawPath(centerSepal, centerPaint);
    }

    canvas.restore();
  }

  void _drawZenFace(
    Canvas canvas,
    double t,
    double effSleep,
    double effHappy,
    double effSad,
    double effCurious,
    double effTired,
    double effAnxious, {
    double effPray = 0.0,
    Offset touchGazeOffset = Offset.zero,
    bool isTouchingLev = false,
    bool isFingerActive = false,
    bool effectiveIsPetting = false,
  }) {
    // En Semilla y Germinando todavía no aparece el rostro (fiel a la hoja de referencia)
    if (growthStage == LevGrowthStage.seed || growthStage == LevGrowthStage.germinating) {
      return;
    }

    final eyeY = -4.0 + touchGazeOffset.dy;
    final eyeDist = 19.0;
    final leftCenter = Offset(-eyeDist + touchGazeOffset.dx, eyeY);
    final rightCenter = Offset(eyeDist + touchGazeOffset.dx, eyeY);

    final blinkT = t % 1.0;
    final isBlinking = (effSleep < 0.3 && blinkT > 0.50 && blinkT < 0.54) || (effTired > 0.5 && blinkT > 0.46 && blinkT < 0.58);

    final featurePaint = Paint()
      ..color = const Color(0xFF0E382B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.4
      ..strokeCap = StrokeCap.round;

    if (isBlinking) {
      canvas.drawLine(Offset(leftCenter.dx - 5, eyeY), Offset(leftCenter.dx + 5, eyeY), featurePaint);
      canvas.drawLine(Offset(rightCenter.dx - 5, eyeY), Offset(rightCenter.dx + 5, eyeY), featurePaint);
    } else if (isFingerActive && !effectiveIsPetting && effSleep < 0.3 && effPray < 0.3) {
      // Dedo activo sobre la pantalla: Lev abre sus ojos curiosos siguiendo la mirada
      _drawCuriousEye(canvas, leftCenter, 13.0, featurePaint);
      _drawCuriousEye(canvas, rightCenter, 13.0, featurePaint);
    } else {
      // Dedo libre, reposo zen u oración: Lev cierra los ojos serenamente
      _drawDynamicEye(canvas, leftCenter, 14.0, featurePaint, effHappy, effSleep, effSad, effTired, effectiveIsPetting);
      _drawDynamicEye(canvas, rightCenter, 14.0, featurePaint, effHappy, effSleep, effSad, effTired, effectiveIsPetting);
    }

    final mouthY = 13.0 + touchGazeOffset.dy * 0.4;
    var mouthDepth = lerpDouble(7.0, 3.5, effSleep)!;
    var mouthWidth = lerpDouble(7.5, 5.5, effSleep)!;

    if (effSad > 0.3) {
      mouthDepth = -3.5 * effSad;
    } else if (effHappy > 0.3 || isTouchingLev) {
      mouthDepth = isTouchingLev ? 11.5 : 9.5;
      mouthWidth = isTouchingLev ? 9.5 : 9.0;
    }

    final mouthPaint = Paint()
      ..color = const Color(0xFF0E382B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.2
      ..strokeCap = StrokeCap.round;

    final mouthPath = Path();
    mouthPath.moveTo(-mouthWidth + touchGazeOffset.dx * 0.3, mouthY);
    mouthPath.quadraticBezierTo(touchGazeOffset.dx * 0.3, mouthY + mouthDepth, mouthWidth + touchGazeOffset.dx * 0.3, mouthY);
    canvas.drawPath(mouthPath, mouthPaint);

    final cheekAlpha = isTouchingLev
        ? 0.60
        : lerpDouble(0.14, 0.34, max(effHappy, effectiveIsPetting ? 1.0 : 0.0))!;
    final cheekPaint = Paint()
      ..color = const Color(0xFFFFAE52).withValues(alpha: cheekAlpha)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    canvas.drawOval(Rect.fromCenter(center: Offset(-28 + touchGazeOffset.dx * 0.3, 6 + touchGazeOffset.dy * 0.3), width: 16, height: 10), cheekPaint);
    canvas.drawOval(Rect.fromCenter(center: Offset(28 + touchGazeOffset.dx * 0.3, 6 + touchGazeOffset.dy * 0.3), width: 16, height: 10), cheekPaint);
  }

  void _drawDynamicEye(
    Canvas canvas,
    Offset center,
    double width,
    Paint paint,
    double effHappy,
    double effSleep,
    double effSad,
    double effTired,
    bool effectiveIsPetting,
  ) {
    final happyWeight = max(effHappy, effectiveIsPetting ? 1.0 : 0.0);
    // Párpados relajados cerrados en calma zen (+4.2) o arqueados hacia arriba con felicidad (^ ^ -6.5)
    var curve = lerpDouble(4.2, -6.5, happyWeight)!;
    curve = lerpDouble(curve, 3.8, effSleep)!;
    curve = lerpDouble(curve, 2.5, effSad)!;
    curve = lerpDouble(curve, 3.0, effTired)!;

    final path = Path();
    path.moveTo(center.dx - width * 0.5, center.dy);
    path.quadraticBezierTo(center.dx, center.dy + curve, center.dx + width * 0.5, center.dy);
    canvas.drawPath(path, paint);
  }

  void _drawCuriousEye(Canvas canvas, Offset center, double radius, Paint borderPaint) {
    final pupilPaint = Paint()..color = const Color(0xFF0E382B);
    final highlightPaint = Paint()..color = Colors.white;

    canvas.drawCircle(center, 5.0, pupilPaint);
    canvas.drawCircle(Offset(center.dx - 1.8, center.dy - 1.8), 1.8, highlightPaint);
  }

  void _drawStageOrnaments(
    Canvas canvas,
    double t,
    double effCelebrate, {
    required bool effectiveIsPetting,
    required double touchX,
    required double touchY,
    required bool isFingerActive,
  }) {
    LevStageOrnamentsPainter.draw(
      canvas,
      t,
      effCelebrate,
      growthStage: growthStage,
      effectiveIsPetting: effectiveIsPetting,
      touchX: touchX,
      touchY: touchY,
      isFingerActive: isFingerActive,
    );
  }

  void _drawDewdropTear(Canvas canvas, double t, double effSad) {
    final tearProgress = (t * 1.6) % 1.0;
    final tearY = -2.0 + (tearProgress * 22.0);
    final tearAlpha = sin(tearProgress * pi) * 0.85 * effSad;

    final tearPaint = Paint()
      ..color = const Color(0xFF80DEEA).withValues(alpha: tearAlpha)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5);

    canvas.drawOval(
      Rect.fromCenter(center: Offset(-19, tearY), width: 4.5, height: 6.5),
      tearPaint,
    );
  }

  void _drawCelebrationConfetti(Canvas canvas, double t, double effCelebrate) {
    final confettiColors = [
      const Color(0xFFFFD54F),
      const Color(0xFF80E2BF),
      const Color(0xFFFF8A80),
      const Color(0xFFB39DDB),
    ];

    for (int i = 0; i < 10; i++) {
      final phase = (t + (i * 0.10)) % 1.0;
      final px = sin(phase * 2 * pi + i * 2) * 80.0;
      final py = -110.0 + (phase * 190.0);
      final alpha = sin(phase * pi) * 0.9 * effCelebrate;

      final cPaint = Paint()
        ..color = confettiColors[i % confettiColors.length].withValues(alpha: alpha);

      canvas.save();
      canvas.translate(px, py);
      canvas.rotate(phase * 4 * pi);
      canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-3, -2, 6, 4), const Radius.circular(2)), cPaint);
      canvas.restore();
    }
  }

  void _drawSleepingZzz(Canvas canvas, double t, double opacity) {
    const letters = ['z', 'Z', 'z'];
    for (int i = 0; i < 3; i++) {
      final phase = (t + (i * 0.33)) % 1.0;
      final x = 30.0 + (i * 14.0) + (sin(phase * pi) * 12.0);
      final y = -35.0 - (phase * 80.0);
      final alpha = (sin(phase * pi) * 0.75 * opacity).clamp(0.0, 1.0);

      final textSpan = TextSpan(
        text: letters[i],
        style: TextStyle(
          color: const Color(0xFF4A7D6B).withValues(alpha: alpha),
          fontSize: 14.0 + (i * 4.0),
          fontWeight: FontWeight.bold,
          fontFamily: 'Quicksand',
        ),
      );

      final textPainter = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
      )..layout();

      textPainter.paint(canvas, Offset(x, y));
    }
  }

  void _drawMagicSpores(Canvas canvas, double t, double opacity) {
    for (int i = 0; i < 6; i++) {
      final phase = (t + (i * 0.16)) % 1.0;
      final x = sin(phase * 2 * pi + i * 1.5) * 52.0;
      final y = -45.0 - (phase * 85.0);
      final alpha = ((1.0 - phase) * 0.85 * opacity).clamp(0.0, 1.0);

      final sporePaint = Paint()
        ..color = const Color(0xFFFFD166).withValues(alpha: alpha)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);

      canvas.drawCircle(Offset(x, y), 3.5 + (1.0 - phase) * 2.5, sporePaint);
    }
  }

  void _drawJoySparks(Canvas canvas, double p) {
    for (int i = 0; i < 7; i++) {
      final angle = (i * (2 * pi / 7)) + (p * pi);
      final dist = 40.0 + (sin(p * pi) * 42.0);
      final x = cos(angle) * dist;
      final y = sin(angle) * dist - 24;

      final sparkPaint = Paint()
        ..color = const Color(0xFFFFCF43).withValues(alpha: sin(p * pi) * 0.85)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);

      canvas.drawCircle(Offset(x, y), 3.4, sparkPaint);
    }
  }

  void _drawPrayerGraceParticles(Canvas canvas, double t, double effPray) {
    if (effPray <= 0.05) return;

    // 1. Rayos celestiales de luz cálida que emanan con reverencia
    final rayPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    const rayCount = 8;
    for (int i = 0; i < rayCount; i++) {
      final angle = (i * 2 * pi / rayCount) + sin(t * 2 * pi) * 0.08;
      final rayLength = 35.0 + sin(t * 4 * pi + i) * 8.0;
      final rayAlpha = (0.28 + 0.18 * sin(t * 2 * pi + i)).clamp(0.0, 1.0) * effPray;
      rayPaint
        ..strokeWidth = 2.0
        ..color = const Color(0xFFFFE082).withValues(alpha: rayAlpha)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
      final start = Offset(cos(angle) * 30, -10 + sin(angle) * 30);
      final end = Offset(cos(angle) * (30 + rayLength), -10 + sin(angle) * (30 + rayLength));
      canvas.drawLine(start, end, rayPaint);
    }

    // 2. Partículas doradas de oración que ascienden serenamente
    final particlePaint = Paint()
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5);
    for (int p = 0; p < 7; p++) {
      final phase = (t * 0.8 + p * 0.14) % 1.0;
      final px = sin(phase * 2 * pi + p * 2.0) * (26.0 + p * 4.0);
      final py = 20.0 - phase * 90.0;
      final pAlpha = sin(phase * pi) * 0.75 * effPray;
      particlePaint.color = const Color(0xFFFFF9C4).withValues(alpha: pAlpha);
      canvas.drawCircle(Offset(px, py), 2.2 + sin(phase * pi) * 1.5, particlePaint);
    }

    // 3. Destello de paz en el centro del pecho
    final crossGlow = Paint()
      ..color = const Color(0xFFFFD54F).withValues(alpha: (0.50 + sin(t * 4 * pi) * 0.20) * effPray)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    canvas.drawCircle(const Offset(0, 18), 12, crossGlow);
    final coreGlint = Paint()
      ..color = Colors.white.withValues(alpha: 0.85 * effPray);
    canvas.drawCircle(const Offset(0, 18), 2.4, coreGlint);
  }

  void _drawTaskEffects(Canvas canvas, double t) {
    LevTaskEffectsPainter.draw(
      canvas,
      t,
      taskAction!,
      onDrawSleepingZzz: (c, time, op) => _drawSleepingZzz(c, time, op),
    );
  }
  // --- DIBUJADO DE ACCESORIOS BOTÁNICOS Y DE ABRIGO ---
  void _drawAccessory(
    Canvas canvas,
    double t,
    LevAccessory accessory, {
    required double effHappy,
    required double effSleep,
    required double effSad,
    required double effAnxious,
    required double effCelebrate,
    required double effBreath,
    required bool effectiveIsPetting,
  }) {
    LevAccessoryPainter.draw(
      canvas,
      t,
      accessory,
      growthStage: growthStage,
      effHappy: effHappy,
      effSleep: effSleep,
      effSad: effSad,
      effAnxious: effAnxious,
      effCelebrate: effCelebrate,
      effBreath: effBreath,
      jumpProgress: jumpProgress,
      isPetting: effectiveIsPetting,
    );
  }

  // --- EFECTOS CINEMÁTICOS DE METAMORFOSIS AL CRECER DE ETAPA ---
  void _drawEvolutionMetamorphosisFx(Canvas canvas, double progress) {
    // 1. Acto 1 (0.00 -> 0.36): Esporas luminosas convergiendo hacia el núcleo de Lev
    if (progress < 0.38) {
      final p1 = (progress / 0.36).clamp(0.0, 1.0);
      final easeP1 = Curves.easeInCubic.transform(p1);
      final motePaint = Paint()..style = PaintingStyle.fill;

      for (int i = 0; i < 12; i++) {
        final baseAngle = (i * 2.0 * pi / 12.0) + p1 * 1.4;
        final radius = (112.0 - easeP1 * 88.0) * (0.85 + (i % 3) * 0.12);
        final mx = cos(baseAngle) * radius;
        final my = sin(baseAngle) * radius * 0.88 - 8.0;
        final alpha = (sin(p1 * pi) * 0.85).clamp(0.0, 1.0);
        motePaint.color = (i.isEven ? const Color(0xFFFFE57F) : const Color(0xFF9AE6C2))
            .withValues(alpha: alpha);
        canvas.drawCircle(Offset(mx, my), 2.5 + (1.0 - p1) * 2.5, motePaint);
      }

      // Núcleo dorado creciente antes del cambio de forma
      final coreAlpha = (easeP1 * 0.55).clamp(0.0, 1.0);
      final coreGlow = Paint()
        ..color = const Color(0xFFFFF3B0).withValues(alpha: coreAlpha)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 26);
      canvas.drawCircle(const Offset(0, -6), 28.0 + easeP1 * 48.0, coreGlow);
    }

    // 2. Acto 2 (0.28 -> 0.68): Destello botánico cálido en el instante del cambio (0.35)
    if (progress > 0.28 && progress < 0.68) {
      final double flashIntensity;
      if (progress < 0.36) {
        flashIntensity = Curves.easeInQuad.transform(((progress - 0.28) / 0.08).clamp(0.0, 1.0));
      } else {
        flashIntensity = 1.0 - Curves.easeOutCubic.transform(((progress - 0.36) / 0.32).clamp(0.0, 1.0));
      }
      final flashRadius = 62.0 + (1.0 - flashIntensity) * 58.0;
      final flashPaint = Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFFDE7).withValues(alpha: (0.88 * flashIntensity).clamp(0.0, 1.0)),
            const Color(0xFFFFE082).withValues(alpha: (0.48 * flashIntensity).clamp(0.0, 1.0)),
            const Color(0xFF80E2BF).withValues(alpha: 0.0),
          ],
          stops: const [0.0, 0.45, 1.0],
        ).createShader(Rect.fromCircle(center: const Offset(0, -8), radius: flashRadius));
      canvas.drawCircle(const Offset(0, -8), flashRadius, flashPaint);
    }

    // 3. Acto 2 y 3 (0.35 -> 1.00): Doble onda expansiva concéntrica y pétalos flotantes
    if (progress >= 0.35) {
      final p2 = ((progress - 0.35) / 0.65).clamp(0.0, 1.0);
      final easeOut = Curves.easeOutCubic.transform(p2);

      // Anillo primario dorado-matcha
      final ring1Alpha = ((1.0 - easeOut) * 0.72).clamp(0.0, 1.0);
      final ring1Paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = (4.5 * (1.0 - easeOut)).clamp(0.5, 4.5)
        ..color = const Color(0xFFFFDF73).withValues(alpha: ring1Alpha);
      canvas.drawCircle(const Offset(0, -6), 24.0 + easeOut * 128.0, ring1Paint);

      // Anillo secundario suave desfasado
      if (p2 > 0.08) {
        final p2b = ((p2 - 0.08) / 0.92).clamp(0.0, 1.0);
        final easeOutB = Curves.easeOutCubic.transform(p2b);
        final ring2Alpha = ((1.0 - easeOutB) * 0.52).clamp(0.0, 1.0);
        final ring2Paint = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = (2.8 * (1.0 - easeOutB)).clamp(0.4, 2.8)
          ..color = const Color(0xFF81C784).withValues(alpha: ring2Alpha);
        canvas.drawCircle(const Offset(0, -6), 18.0 + easeOutB * 104.0, ring2Paint);
      }

      // 14 pétalos y esporas botánicas que florecen en espiral
      const petalColors = [
        Color(0xFFFFE082),
        Color(0xFF80E2BF),
        Color(0xFFF4A28C),
        Color(0xFFA7D7A9),
      ];
      final petalPaint = Paint()..style = PaintingStyle.fill;
      for (int i = 0; i < 14; i++) {
        final angle = (i * 2.0 * pi / 14.0) + (i.isEven ? 0.18 : -0.14) * easeOut;
        final speed = 0.75 + (i % 4) * 0.18;
        final dist = 22.0 + easeOut * 116.0 * speed;
        final gravityDrift = p2 * p2 * 24.0;
        final px = cos(angle) * dist;
        final py = sin(angle) * dist * 0.86 - 10.0 + gravityDrift;
        final fade = (1.0 - Curves.easeInQuad.transform(p2)).clamp(0.0, 1.0);

        petalPaint.color = petalColors[i % petalColors.length].withValues(alpha: fade * 0.92);
        canvas.save();
        canvas.translate(px, py);
        canvas.rotate(angle + p2 * (i.isEven ? 2.4 : -2.1));
        final petalW = (5.5 + (i % 3) * 1.6) * (0.65 + 0.35 * fade);
        final petalH = petalW * 0.55;
        canvas.drawOval(
          Rect.fromCenter(center: Offset.zero, width: petalW, height: petalH),
          petalPaint,
        );
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(covariant LivingSeedSpiritPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue ||
        oldDelegate.emotion != emotion ||
        oldDelegate.isPetting != isPetting ||
        oldDelegate.sizeScale != sizeScale ||
        oldDelegate.growthStage != growthStage ||
        oldDelegate.growthFactor != growthFactor ||
        oldDelegate.activeAccessory != activeAccessory ||
        oldDelegate.taskAction != taskAction ||
        oldDelegate.leafWrapProgress != leafWrapProgress ||
        oldDelegate.sleepProgress != sleepProgress ||
        oldDelegate.happyProgress != happyProgress ||
        oldDelegate.breathingProgress != breathingProgress ||
        oldDelegate.jumpProgress != jumpProgress ||
        oldDelegate.curiousProgress != curiousProgress ||
        oldDelegate.sadProgress != sadProgress ||
        oldDelegate.anxiousProgress != anxiousProgress ||
        oldDelegate.tiredProgress != tiredProgress ||
        oldDelegate.celebrateProgress != celebrateProgress ||
        oldDelegate.prayProgress != prayProgress ||
        oldDelegate.evolutionProgress != evolutionProgress ||
        oldDelegate.touchNormalizedOffset != touchNormalizedOffset ||
        oldDelegate.isFingerActive != isFingerActive ||
        oldDelegate.touchDistance != touchDistance;
  }
}
