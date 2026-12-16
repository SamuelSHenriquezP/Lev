import 'package:flutter/material.dart';
import 'package:lev/features/profile/domain/user_profile.dart';

enum LevEmotion {
  peaceful,
  happy,
  sheltered,   // Cobijado bajo sus hojas como mantita
  curious,
  celebrating,
  breathing,   // Respiración somática guiada profunda
  sleeping,    // Siesta tranquila con burbujitas Zzz
  joyJump,     // Salto alegre y giro elástico
  sad,         // Decaído pero intentando dar ánimo
  anxious,     // Agitado, respiración acelerada
  tired,       // Cansado, ojos entrecerrados
  praying,     // Oración con ojos cerrados, hojas unidas y aura celestial de confianza
}

enum SanctuaryTimeOfDay {
  morning,
  afternoon,
  dusk,
  night,
}

/// Accesorios botánicos y de abrigo para personalizar a Lev.
enum LevAccessory {
  none(
    id: 'none',
    name: 'Natural',
    description: 'Lev en su estado botánico puro.',
    icon: Icons.eco_rounded,
    dropCost: 0,
  ),
  sakuraFlower(
    id: 'sakura_flower',
    name: 'Flor de Sakura',
    description: 'Delicada flor de cerezo rosada en la cabeza.',
    icon: Icons.local_florist_rounded,
    dropCost: 8,
  ),
  cloverSprout(
    id: 'clover_sprout',
    name: 'Trébol de Paz',
    description: 'Trébol de cuatro hojas que se mece con su respiración.',
    icon: Icons.yard_rounded,
    dropCost: 6,
  ),
  lavenderScarf(
    id: 'lavender_scarf',
    name: 'Bufanda Lavanda',
    description: 'Tejido suave de lana para días fríos o vulnerables.',
    icon: Icons.waves_rounded,
    dropCost: 12,
  ),
  nightCap(
    id: 'night_cap',
    name: 'Gorrito de Dormir',
    description: 'Gorro nocturno con borla suave para descansar.',
    icon: Icons.bedtime_rounded,
    dropCost: 10,
  ),
  goldenCrown(
    id: 'golden_crown',
    name: 'Corona Zen',
    description: 'Laurel dorado botánico para celebrar tu constancia.',
    icon: Icons.military_tech_rounded,
    dropCost: 16,
  ),
  mushroomHat(
    id: 'mushroom_hat',
    name: 'Sombrerito Hongo',
    description: 'Sombrero esponjoso de honguito del bosque con lunares crema.',
    icon: Icons.forest_rounded,
    dropCost: 14,
  ),
  cozyGlasses(
    id: 'cozy_glasses',
    name: 'Lentes Sabios',
    description: 'Lentes redonditos dorados para leer y observar con calma.',
    icon: Icons.visibility_rounded,
    dropCost: 14,
  ),
  leafCape(
    id: 'leaf_cape',
    name: 'Capita de Bosque',
    description: 'Capa cálida de hoja con broche de bellota dorada.',
    icon: Icons.shield_moon_rounded,
    dropCost: 18,
  ),
  starlightHalo(
    id: 'starlight_halo',
    name: 'Halo de Estrellas',
    description: 'Estrellitas doradas y lunita flotando en paz sobre Lev.',
    icon: Icons.auto_awesome_rounded,
    dropCost: 22,
  ),
  strawHat(
    id: 'straw_hat',
    name: 'Sombrero de Paja',
    description: 'Sombrero pirata tejido con cinta carmesí para grandes aventuras.',
    icon: Icons.sailing_rounded,
    dropCost: 18,
  ),
  heroTunicCap(
    id: 'hero_tunic_cap',
    name: 'Gorro de Héroe',
    description: 'Gorro verde aventurero acompañado de una hadita luminosa.',
    icon: Icons.explore_rounded,
    dropCost: 16,
  ),
  ninjaHeadband(
    id: 'ninja_headband',
    name: 'Banda de la Hoja',
    description: 'Cinta ninja con placa grabada de hoja y lazos al viento.',
    icon: Icons.air_rounded,
    dropCost: 16,
  ),
  forestLeafHat(
    id: 'forest_leaf_hat',
    name: 'Hoja de Lluvia',
    description: 'Gran hoja de espíritu del bosque con rocío brillante.',
    icon: Icons.umbrella_rounded,
    dropCost: 14,
  ),
  pixelShades(
    id: 'pixel_shades',
    name: 'Gafas 8-Bit',
    description: 'Lentes pixelados retro con destello arcade de confianza.',
    icon: Icons.videogame_asset_rounded,
    dropCost: 16,
  ),
  trainerCap(
    id: 'trainer_cap',
    name: 'Gorra Entrenador',
    description: 'Gorra clásica roja y blanca lista para atrapar buenos hábitos.',
    icon: Icons.catching_pokemon_rounded,
    dropCost: 16,
  ),
  wizardHat(
    id: 'wizard_hat',
    name: 'Sombrero Mágico',
    description: 'Sombrero estrellado de hechicero para momentos de calma mística.',
    icon: Icons.auto_fix_high_rounded,
    dropCost: 18,
  ),
  witchBow(
    id: 'witch_bow',
    name: 'Lazo de Brujita',
    description: 'Gran lazo carmesí inspirado en vuelos suaves sobre la ciudad.',
    icon: Icons.card_giftcard_rounded,
    dropCost: 14,
  ),
  houseScarf(
    id: 'house_scarf',
    name: 'Bufanda Mágica',
    description: 'Bufanda tejida a rayas vino y oro de escuela de magia.',
    icon: Icons.school_rounded,
    dropCost: 16,
  ),
  electricEars(
    id: 'electric_ears',
    name: 'Orejitas Rayo',
    description: 'Orejitas amarillas con puntas oscuras llenas de chispa.',
    icon: Icons.bolt_rounded,
    dropCost: 18,
  ),
  spiritMask(
    id: 'spirit_mask',
    name: 'Máscara Kitsune',
    description: 'Máscara tradicional de espíritu zorro llevada de lado.',
    icon: Icons.theater_comedy_rounded,
    dropCost: 20,
  ),
  plumberCap(
    id: 'plumber_cap',
    name: 'Gorra "L" de Lev',
    description: 'Gorra retro roja con emblema verde de Lev para saltar alto.',
    icon: Icons.sports_esports_rounded,
    dropCost: 16,
  ),
  princessCrown(
    id: 'princess_crown',
    name: 'Corona Real',
    description: 'Pequeña corona dorada con gemas rosadas y celestes.',
    icon: Icons.workspace_premium_rounded,
    dropCost: 20,
  ),
  gamerHeadset(
    id: 'gamer_headset',
    name: 'Audífonos Lo-Fi',
    description: 'Audífonos acolchados con notas musicales para concentrarse.',
    icon: Icons.headphones_rounded,
    dropCost: 18,
  ),
  explorerBeret(
    id: 'explorer_beret',
    name: 'Boina de Artista',
    description: 'Boina suave acogedora para días creativos y tranquilos.',
    icon: Icons.palette_rounded,
    dropCost: 14,
  ),
  astroHelmet(
    id: 'astro_helmet',
    name: 'Casco Espacial',
    description: 'Burbuja espacial translúcida con mini planeta orbitando.',
    icon: Icons.rocket_launch_rounded,
    dropCost: 22,
  ),
  catEars(
    id: 'cat_ears',
    name: 'Orejitas de Gato',
    description: 'Orejitas acolchadas que se mueven cuando acaricias a Lev.',
    icon: Icons.pets_rounded,
    dropCost: 14,
  ),
  frogHood(
    id: 'frog_hood',
    name: 'Gorrito de Rana',
    description: 'Gorrito verde matcha con dos ojitos de ranita curiosa.',
    icon: Icons.sentiment_very_satisfied_rounded,
    dropCost: 16,
  ),
  flowerCrown(
    id: 'flower_crown',
    name: 'Corona de Flores',
    description: 'Guirnalda tejida con margaritas, cerezos y botones de oro.',
    icon: Icons.filter_vintage_rounded,
    dropCost: 16,
  ),
  dapperBowtie(
    id: 'dapper_bowtie',
    name: 'Corbatín de Gala',
    description: 'Elegante corbatín coral con nudo dorado bajo la sonrisa.',
    icon: Icons.checkroom_rounded,
    dropCost: 12,
  );

  final String id;
  final String name;
  final String description;
  final IconData icon;
  final int dropCost;

  const LevAccessory({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.dropCost,
  });

  static LevAccessory? fromId(String id) {
    for (final a in values) {
      if (a.id == id) return a;
    }
    return null;
  }
}

/// Categorías de objetos y decoraciones para la casa de Lev.
enum DecorCategory {
  all(label: 'Todos', icon: Icons.auto_awesome_mosaic_rounded),
  furniture(label: 'Muebles', icon: Icons.chair_rounded),
  lighting(label: 'Luces', icon: Icons.lightbulb_rounded),
  companions(label: 'Compañeros', icon: Icons.pets_rounded),
  nature(label: 'Jardín', icon: Icons.park_rounded);

  final String label;
  final IconData icon;
  const DecorCategory({required this.label, required this.icon});
}

/// Elementos botánicos, muebles y fauna desbloqueables para la casa de Lev.
enum SanctuaryDecorItem {
  // --- Jardín & Naturaleza ---
  lotusPond(
    id: 'lotus_pond',
    name: 'Estanque de Loto',
    description: 'Nenúfares flotantes y ondas cristalinas de agua.',
    icon: Icons.water_rounded,
    category: DecorCategory.nature,
    dropCost: 8,
    defaultNormalizedPosition: Offset(0.50, 0.85),
  ),
  zenStones(
    id: 'zen_stones',
    name: 'Rocas de Jardín Zen',
    description: 'Piedras de río pulidas que anclan la paz.',
    icon: Icons.filter_hdr_rounded,
    category: DecorCategory.nature,
    dropCost: 12,
    defaultNormalizedPosition: Offset(0.24, 0.84),
  ),
  bioMoss(
    id: 'bio_moss',
    name: 'Musgo Bioluminiscente',
    description: 'Suaves destellos de luz esmeralda en el suelo.',
    icon: Icons.flare_rounded,
    category: DecorCategory.nature,
    dropCost: 18,
    defaultNormalizedPosition: Offset(0.50, 0.86),
  ),
  windChimes(
    id: 'wind_chimes',
    name: 'Campanillas de Bambú',
    description: 'Susurros de viento que limpian pensamientos ruidosos.',
    icon: Icons.yard_rounded,
    category: DecorCategory.nature,
    dropCost: 20,
    defaultNormalizedPosition: Offset(0.85, 0.12),
  ),
  sakuraVase(
    id: 'sakura_vase',
    name: 'Jarrón de Sakura',
    description: 'Flores de cerezo con pétalos rosados flotantes.',
    icon: Icons.local_florist_rounded,
    category: DecorCategory.nature,
    dropCost: 13,
    defaultNormalizedPosition: Offset(0.82, 0.74),
  ),
  bambooPartition(
    id: 'bamboo_partition',
    name: 'Biombo de Bambú',
    description: 'Cañas verdes esbeltas que cobijan la estancia.',
    icon: Icons.density_small_rounded,
    category: DecorCategory.nature,
    dropCost: 9,
    defaultNormalizedPosition: Offset(0.10, 0.70),
  ),
  magicMushrooms(
    id: 'magic_mushrooms',
    name: 'Hongos Bioluminiscentes',
    description: 'Sombreros brillantes turquesa con aura suave.',
    icon: Icons.bubble_chart_rounded,
    category: DecorCategory.nature,
    dropCost: 14,
    defaultNormalizedPosition: Offset(0.28, 0.88),
  ),
  waterFountain(
    id: 'water_fountain',
    name: 'Fuente Shishi-Odoshi',
    description: 'Caña oscilante de bambú con flujo de agua en calma.',
    icon: Icons.opacity_rounded,
    category: DecorCategory.nature,
    dropCost: 22,
    defaultNormalizedPosition: Offset(0.78, 0.80),
  ),

  // --- Mobiliario & Confort Zen ---
  meditationCushion(
    id: 'meditation_cushion',
    name: 'Cojín Zafu',
    description: 'Cojín redondo acolchado de lino matcha.',
    icon: Icons.circle_outlined,
    category: DecorCategory.furniture,
    dropCost: 6,
    defaultNormalizedPosition: Offset(0.33, 0.86),
  ),
  matchaTable(
    id: 'matcha_table',
    name: 'Mesa de Té Matcha',
    description: 'Mesita baja con cuenco y vapor animado ondeante.',
    icon: Icons.coffee_rounded,
    category: DecorCategory.furniture,
    dropCost: 10,
    defaultNormalizedPosition: Offset(0.67, 0.86),
  ),
  bonsaiTree(
    id: 'bonsai_tree',
    name: 'Bonsái Ancestral',
    description: 'Árbol miniatura en maceta de barro cocido.',
    icon: Icons.nature_rounded,
    category: DecorCategory.furniture,
    dropCost: 14,
    defaultNormalizedPosition: Offset(0.18, 0.75),
  ),
  readingBooks(
    id: 'reading_books',
    name: 'Rincón de Libros',
    description: 'Pila de lecturas botánicas con marcapáginas.',
    icon: Icons.menu_book_rounded,
    category: DecorCategory.furniture,
    dropCost: 8,
    defaultNormalizedPosition: Offset(0.22, 0.84),
  ),

  // --- Iluminación & Fuego Vivo ---
  paperLantern(
    id: 'paper_lantern',
    name: 'Farolillo de Papel',
    description: 'Farol colgante que oscila con luz dorada suave.',
    icon: Icons.light_mode_rounded,
    category: DecorCategory.lighting,
    dropCost: 12,
    defaultNormalizedPosition: Offset(0.15, 0.12),
  ),
  aromaCandle(
    id: 'aroma_candle',
    name: 'Vela Aromática',
    description: 'Llama viva parpadeante de lavanda y cera pura.',
    icon: Icons.wb_incandescent_rounded,
    category: DecorCategory.lighting,
    dropCost: 7,
    defaultNormalizedPosition: Offset(0.38, 0.90),
  ),
  saltLamp(
    id: 'salt_lamp',
    name: 'Lámpara de Sal',
    description: 'Cristal ámbar del Himalaya con resplandor cálido.',
    icon: Icons.wb_twilight_rounded,
    category: DecorCategory.lighting,
    dropCost: 15,
    defaultNormalizedPosition: Offset(0.62, 0.90),
  ),

  // --- Compañeros & Fauna ---
  fireflies(
    id: 'fireflies',
    name: 'Enjambre de Luciérnagas',
    description: 'Destellos de luz que revolotean por la casa.',
    icon: Icons.auto_awesome_rounded,
    category: DecorCategory.companions,
    dropCost: 16,
    defaultNormalizedPosition: Offset(0.50, 0.48),
  ),
  spiritButterfly(
    id: 'spirit_butterfly',
    name: 'Mariposa de Cristal',
    description: 'Alas translúcidas que aletean con gentileza.',
    icon: Icons.flutter_dash_rounded,
    category: DecorCategory.companions,
    dropCost: 11,
    defaultNormalizedPosition: Offset(0.76, 0.65),
  ),
  zenBird(
    id: 'zen_bird',
    name: 'Pajarito Cantor',
    description: 'Pajarito azul en rama que acompaña tus pausas.',
    icon: Icons.cruelty_free_rounded,
    category: DecorCategory.companions,
    dropCost: 15,
    defaultNormalizedPosition: Offset(0.86, 0.18),
  ),
  cozyCat(
    id: 'cozy_cat',
    name: 'Gatito en Siesta',
    description: 'Bolita de pelo dormida que respira acompasada.',
    icon: Icons.pets_rounded,
    category: DecorCategory.companions,
    dropCost: 20,
    defaultNormalizedPosition: Offset(0.74, 0.88),
  );

  final String id;
  final String name;
  final String description;
  final IconData icon;
  final DecorCategory category;
  final int dropCost;
  final Offset defaultNormalizedPosition;

  const SanctuaryDecorItem({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.category,
    required this.dropCost,
    required this.defaultNormalizedPosition,
  });

  static SanctuaryDecorItem? fromId(String id) {
    for (final item in values) {
      if (item.id == id) return item;
    }
    return null;
  }
}

/// Climas y atmósferas vivas para el Santuario de Lev.
enum SanctuaryWeather {
  calm(id: 'calm', label: 'Sereno', emoji: '🌿', icon: Icons.wb_sunny_outlined),
  rain(id: 'rain', label: 'Lluvia Zen', emoji: '🌧️', icon: Icons.water_drop_outlined),
  breeze(id: 'breeze', label: 'Brisa de Pétalos', emoji: '🍃', icon: Icons.air_rounded),
  starry(id: 'starry', label: 'Noche Estrellada', emoji: '✨', icon: Icons.auto_awesome_rounded);

  const SanctuaryWeather({
    required this.id,
    required this.label,
    required this.emoji,
    required this.icon,
  });

  final String id;
  final String label;
  final String emoji;
  final IconData icon;

  static SanctuaryWeather fromId(String id) {
    return SanctuaryWeather.values.firstWhere(
      (w) => w.id == id,
      orElse: () => SanctuaryWeather.calm,
    );
  }
}

/// Las 6 etapas reales de crecimiento de Lev basadas en la experiencia botánica acumulada (XP).
/// Semilla → Germinando → Brote → Capullo → Lev → Espíritu del Bosque.
enum LevGrowthStage {
  seed,        // 0: Semilla (0-49 XP) — pequeña semilla gota luminosa en reposo
  germinating, // 1: Germinando (50-119 XP) — fisura dorada y tallito curvo con 2 hojitas
  sprout,      // 2: Brote (120-249 XP) — despierta su rostro, brote simétrico arriba y 2 hojas en base
  bud,         // 3: Capullo (250-449 XP) — antena curva con orbe dorado y 4 hojas de loto en la base
  lev,         // 4: Lev (450-799 XP) — forma icónica completa con alas amplias y antena dorada
  forestSpirit,// 5: Espíritu del Bosque (800+ XP) — forma más madura celestial con corona y alas triples
}

class SanctuaryState {
  final int careDrops;
  final int experiencePoints;
  final int bloomingFlowers;
  final LevEmotion emotion;
  final String dialogue;
  final SanctuaryTimeOfDay timeOfDay;
  final int tapCount;
  final bool isPetting;
  final bool justLeveledUp; // true por un ciclo cuando sube de etapa
  final Set<SanctuaryDecorItem> unlockedDecors;
  final Set<SanctuaryDecorItem> activeDecors;
  final Map<SanctuaryDecorItem, Offset> customDecorPositions;
  final LevAccessory activeAccessory;
  final Set<LevAccessory> unlockedAccessories;
  final SanctuaryTimeOfDay? circadianOverride;
  final SanctuaryWeather weather;
  final bool isWatering;
  final LevGrowthStage? pendingEvolutionStage;
  final UserProfile userProfile;

  SanctuaryState({
    required this.careDrops,
    this.experiencePoints = 0,
    this.bloomingFlowers = 3,
    this.emotion = LevEmotion.peaceful,
    this.dialogue = 'Respira hondo...',
    this.timeOfDay = SanctuaryTimeOfDay.morning,
    this.tapCount = 0,
    this.isPetting = false,
    this.justLeveledUp = false,
    Set<SanctuaryDecorItem>? unlockedDecors,
    Set<SanctuaryDecorItem>? activeDecors,
    Map<SanctuaryDecorItem, Offset>? customDecorPositions,
    this.activeAccessory = LevAccessory.none,
    Set<LevAccessory>? unlockedAccessories,
    this.circadianOverride,
    this.weather = SanctuaryWeather.calm,
    this.isWatering = false,
    this.pendingEvolutionStage,
    UserProfile? userProfile,
  })  : unlockedDecors = unlockedDecors ?? const {},
        activeDecors = activeDecors ?? const {},
        customDecorPositions = customDecorPositions ?? const {},
        unlockedAccessories = unlockedAccessories ?? const {LevAccessory.none},
        userProfile = userProfile ?? UserProfile.defaultProfile();

  /// Obtiene la posición normalizada (0.0-1.0) de un objeto decorativo (personalizada o por defecto).
  Offset getDecorPosition(SanctuaryDecorItem item) {
    return customDecorPositions[item] ?? item.defaultNormalizedPosition;
  }

  /// Momento del día efectivo (con soporte para anulación/previsualización manual).
  SanctuaryTimeOfDay get effectiveTimeOfDay => circadianOverride ?? timeOfDay;

  /// Calcula la etapa de crecimiento según los puntos de experiencia acumulados.
  LevGrowthStage get growthStage {
    if (experiencePoints < 50) return LevGrowthStage.seed;
    if (experiencePoints < 120) return LevGrowthStage.germinating;
    if (experiencePoints < 250) return LevGrowthStage.sprout;
    if (experiencePoints < 450) return LevGrowthStage.bud;
    if (experiencePoints < 800) return LevGrowthStage.lev;
    return LevGrowthStage.forestSpirit;
  }

  /// Factor de crecimiento 0.0-1.0 para interpolar visualmente dentro de la etapa actual.
  double get growthFactor {
    switch (growthStage) {
      case LevGrowthStage.seed:
        return (experiencePoints / 49.0).clamp(0.0, 1.0);
      case LevGrowthStage.germinating:
        return ((experiencePoints - 50) / 69.0).clamp(0.0, 1.0);
      case LevGrowthStage.sprout:
        return ((experiencePoints - 120) / 129.0).clamp(0.0, 1.0);
      case LevGrowthStage.bud:
        return ((experiencePoints - 250) / 199.0).clamp(0.0, 1.0);
      case LevGrowthStage.lev:
        return ((experiencePoints - 450) / 349.0).clamp(0.0, 1.0);
      case LevGrowthStage.forestSpirit:
        return 1.0;
    }
  }

  int get currentStageMinXp {
    switch (growthStage) {
      case LevGrowthStage.seed: return 0;
      case LevGrowthStage.germinating: return 50;
      case LevGrowthStage.sprout: return 120;
      case LevGrowthStage.bud: return 250;
      case LevGrowthStage.lev: return 450;
      case LevGrowthStage.forestSpirit: return 800;
    }
  }

  int? get nextStageMinXp {
    switch (growthStage) {
      case LevGrowthStage.seed: return 50;
      case LevGrowthStage.germinating: return 120;
      case LevGrowthStage.sprout: return 250;
      case LevGrowthStage.bud: return 450;
      case LevGrowthStage.lev: return 800;
      case LevGrowthStage.forestSpirit: return null;
    }
  }

  /// Puntos de experiencia que faltan para la siguiente etapa.
  int? get xpToNextStage {
    final nextMin = nextStageMinXp;
    if (nextMin == null) return null;
    return (nextMin - experiencePoints).clamp(0, 9999);
  }

  /// Gotas necesarias estimadas (compatibilidad legado).
  int? get dropsToNextStage {
    final xp = xpToNextStage;
    if (xp == null) return null;
    return (xp / 10).ceil();
  }

  String get stageName {
    switch (growthStage) {
      case LevGrowthStage.seed: return 'Semilla';
      case LevGrowthStage.germinating: return 'Germinando';
      case LevGrowthStage.sprout: return 'Brote';
      case LevGrowthStage.bud: return 'Capullo';
      case LevGrowthStage.lev: return 'Lev';
      case LevGrowthStage.forestSpirit: return 'Espíritu del Bosque';
    }
  }

  String get growthStageName => stageName;

  String get stageIcon {
    switch (growthStage) {
      case LevGrowthStage.seed: return '🌰';
      case LevGrowthStage.germinating: return '🌱';
      case LevGrowthStage.sprout: return '🌿';
      case LevGrowthStage.bud: return '🪷';
      case LevGrowthStage.lev: return '🍃';
      case LevGrowthStage.forestSpirit: return '✨';
    }
  }

  IconData get stageMaterialIcon {
    switch (growthStage) {
      case LevGrowthStage.seed: return Icons.radio_button_unchecked_rounded;
      case LevGrowthStage.germinating: return Icons.grass_rounded;
      case LevGrowthStage.sprout: return Icons.spa_rounded;
      case LevGrowthStage.bud: return Icons.local_florist_rounded;
      case LevGrowthStage.lev: return Icons.eco_rounded;
      case LevGrowthStage.forestSpirit: return Icons.auto_awesome_rounded;
    }
  }

  // Compatibilidad con código legado
  String get sanctuaryLevelName => stageName;
  String get sanctuaryLevelEmoji => stageIcon;

  SanctuaryState copyWith({
    int? careDrops,
    int? experiencePoints,
    int? bloomingFlowers,
    LevEmotion? emotion,
    String? dialogue,
    SanctuaryTimeOfDay? timeOfDay,
    int? tapCount,
    bool? isPetting,
    bool? justLeveledUp,
    Set<SanctuaryDecorItem>? unlockedDecors,
    Set<SanctuaryDecorItem>? activeDecors,
    Map<SanctuaryDecorItem, Offset>? customDecorPositions,
    LevAccessory? activeAccessory,
    Set<LevAccessory>? unlockedAccessories,
    SanctuaryTimeOfDay? circadianOverride,
    bool clearCircadianOverride = false,
    SanctuaryWeather? weather,
    bool? isWatering,
    LevGrowthStage? pendingEvolutionStage,
    bool clearPendingEvolution = false,
    UserProfile? userProfile,
  }) {
    return SanctuaryState(
      careDrops: careDrops ?? this.careDrops,
      experiencePoints: experiencePoints ?? this.experiencePoints,
      bloomingFlowers: bloomingFlowers ?? this.bloomingFlowers,
      emotion: emotion ?? this.emotion,
      dialogue: dialogue ?? this.dialogue,
      timeOfDay: timeOfDay ?? this.timeOfDay,
      tapCount: tapCount ?? this.tapCount,
      isPetting: isPetting ?? this.isPetting,
      justLeveledUp: justLeveledUp ?? false,
      unlockedDecors: unlockedDecors ?? this.unlockedDecors,
      activeDecors: activeDecors ?? this.activeDecors,
      customDecorPositions: customDecorPositions ?? this.customDecorPositions,
      activeAccessory: activeAccessory ?? this.activeAccessory,
      unlockedAccessories: unlockedAccessories ?? this.unlockedAccessories,
      circadianOverride: clearCircadianOverride ? null : (circadianOverride ?? this.circadianOverride),
      weather: weather ?? this.weather,
      isWatering: isWatering ?? this.isWatering,
      pendingEvolutionStage: clearPendingEvolution ? null : (pendingEvolutionStage ?? this.pendingEvolutionStage),
      userProfile: userProfile ?? this.userProfile,
    );
  }
}
