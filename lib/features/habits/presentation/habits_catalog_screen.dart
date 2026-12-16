import 'package:flutter/material.dart';
import 'package:lev/core/storage/local_storage_service.dart';
import 'package:lev/core/theme/lev_theme.dart';
import 'package:lev/core/utils/haptics_helper.dart';
import 'package:lev/core/widgets/lev_motion.dart';
import 'package:lev/features/habits/data/habits_database.dart';
import 'package:lev/features/habits/domain/micro_habit.dart';
import 'emotion_detail_screen.dart';
import 'habit_timer_screen.dart';
import 'widgets/somatic_focus_minigames.dart';
import 'package:lev/features/detox/presentation/phone_down_screen.dart';

/// Catálogo de Microhábitos en Cuadraditos Táctiles e Inmersivos.
/// Se reemplazaron las listas largas y la sobrecarga visual por:
/// 1. Minijuegos somáticos de concentración (Burbujas, Arena Zen, Foco EMDR).
/// 2. Mosaico de cuadraditos emocionales donde el usuario entra en su estado.
class HabitsCatalogScreen extends StatefulWidget {
  final String? initialCategoryFilter;

  const HabitsCatalogScreen({super.key, this.initialCategoryFilter});

  @override
  State<HabitsCatalogScreen> createState() => _HabitsCatalogScreenState();
}

class _HabitsCatalogScreenState extends State<HabitsCatalogScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  Set<String> _favoriteIds = {};

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  void _loadFavorites() {
    setState(() {
      _favoriteIds = LocalStorageService.getFavoriteHabitIds();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openHabitTimer(MicroHabit habit) {
    HapticsHelper.light();
    Navigator.of(context).push(
      LevPageRoute(
        builder: (context) => HabitTimerScreen(habit: habit),
      ),
    );
  }

  void _surpriseMe() {
    HapticsHelper.medium();
    final randomHabit = HabitsDatabase.getRandomHabit();
    _openHabitTimer(randomHabit);
  }

  void _openEmotion(String category, [String emoji = '']) {
    HapticsHelper.selection();
    Navigator.of(context).push(
      LevPageRoute(
        builder: (context) => EmotionDetailScreen(
          categoryName: category,
          emoji: emoji,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final searchResults = _searchQuery.isNotEmpty
        ? HabitsDatabase.searchHabits(_searchQuery)
        : <MicroHabit>[];

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Microhábitos (60s)',
          style: TextStyle(fontFamily: 'Quicksand', 
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onSurface,
          ),
        ),
        actions: [
          // Botón "Sorpréndeme" con rebote elástico
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: LevBounceTap(
              onTap: _surpriseMe,
              enableHaptics: false,
              pressedScale: 0.92,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: isDark ? LevTheme.levMatchaNight : LevTheme.levMatcha,
                  borderRadius: LevTheme.pillRadius,
                  boxShadow: LevTheme.glowShadow,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.shuffle_rounded,
                      size: 15,
                      color: isDark ? LevTheme.levDarkBg : Colors.white,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Sorpréndeme',
                      style: TextStyle(fontFamily: 'Quicksand', 
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: isDark ? LevTheme.levDarkBg : Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- 1. BUSCADOR MINIMALISTA STORYBOOK 3D ---
              Container(
                decoration: BoxDecoration(
                  color: isDark ? LevTheme.levDarkSurface : const Color(0xFFFFFDF9),
                  borderRadius: LevTheme.pillRadius,
                  border: Border.all(
                    color: isDark ? LevTheme.levDarkBorder : const Color(0xFFC5D8BE),
                    width: 1.8,
                  ),
                  boxShadow: isDark ? LevTheme.darkTactileShadow : LevTheme.tactileShadow,
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (val) => setState(() => _searchQuery = val.trim()),
                  style: TextStyle(fontFamily: 'PlusJakartaSans', 
                    fontSize: 14,
                    color: isDark ? LevTheme.levDarkText : LevTheme.levTextDark,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Buscar por síntoma (ojos, pecho, dormir...)',
                    hintStyle: TextStyle(fontFamily: 'PlusJakartaSans', 
                      fontSize: 13.5,
                      color: isDark ? LevTheme.levDarkTextMuted : LevTheme.levTextMuted,
                    ),
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      color: isDark ? LevTheme.levMatchaNight : LevTheme.levMatchaDark,
                      size: 20,
                    ),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: isDark ? LevTheme.levDarkTextMuted : LevTheme.levTextMuted,
                            ),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    fillColor: Colors.transparent,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // --- CASO A: RESULTADOS DE BÚSQUEDA DIRECTA ---
              if (_searchQuery.isNotEmpty) ...[
                Text(
                  'Resultados (${searchResults.length})',
                  style: TextStyle(fontFamily: 'Quicksand', 
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: isDark ? LevTheme.levDarkText : LevTheme.levTextDark,
                  ),
                ),
                const SizedBox(height: 14),
                if (searchResults.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: Text(
                        'No encontramos pausas para "$_searchQuery".\nPrueba con "ansiedad", "cuello" o "soltar".',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontFamily: 'PlusJakartaSans', 
                          fontSize: 14,
                          color: isDark ? LevTheme.levDarkTextMuted : LevTheme.levTextMuted,
                          height: 1.4,
                        ),
                      ),
                    ),
                  )
                else
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: searchResults.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      childAspectRatio: 0.96,
                    ),
                    itemBuilder: (context, index) {
                      final habit = searchResults[index];
                      final bgColor = LevTheme.getEmotionBgColor(habit.category);
                      final accentColor = LevTheme.getEmotionAccentColor(habit.category);
                      return _buildSearchResultSquare(habit, bgColor, accentColor);
                    },
                  ),
              ] else ...[
                // --- CASO B: MODO EXPLORACIÓN ORDENADO Y SIN AGOBIO ---

                // 1. PRIMERO LO IMPORTANTE: ¿QUÉ ESTÁS SINTIENDO AHORA?
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '¿Qué estás sintiendo ahora?',
                      style: TextStyle(fontFamily: 'Quicksand', 
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: isDark ? LevTheme.levDarkText : LevTheme.levTextDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Elige un estado y respira 60 segundos con Lev',
                      style: TextStyle(fontFamily: 'PlusJakartaSans', 
                        fontSize: 12.5,
                        color: isDark ? LevTheme.levDarkTextMuted : LevTheme.levTextMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.16,
                  children: [
                    _buildEmotionSquare(
                      category: 'Doomscrolling / Sobrecarga Digital',
                      title: 'Sobrecarga',
                      subtitle: 'Pantallas & TikTok',
                      icon: Icons.smartphone_rounded,
                      count: HabitsDatabase.getByCategory('Doomscrolling / Sobrecarga Digital').length,
                    ),
                    _buildEmotionSquare(
                      category: 'Ansiedad / Ataque de Pánico / Agobio',
                      title: 'Ansiedad',
                      subtitle: 'Pecho apretado',
                      icon: Icons.waves_rounded,
                      count: HabitsDatabase.getByCategory('Ansiedad / Ataque de Pánico / Agobio').length,
                    ),
                    _buildEmotionSquare(
                      category: 'Tristeza / Soledad / Desgano',
                      title: 'Tristeza',
                      subtitle: 'Soledad y desgano',
                      icon: Icons.spa_rounded,
                      count: HabitsDatabase.getByCategory('Tristeza / Soledad / Desgano').length,
                    ),
                    _buildEmotionSquare(
                      category: 'Frustración / Enojo / Irritabilidad',
                      title: 'Frustración',
                      subtitle: 'Rabia y tensión',
                      icon: Icons.bolt_rounded,
                      count: HabitsDatabase.getByCategory('Frustración / Enojo / Irritabilidad').length,
                    ),
                    _buildEmotionSquare(
                      category: 'Insomnio / Rumiación Nocturna',
                      title: 'Insomnio',
                      subtitle: 'Mente no para',
                      icon: Icons.bedtime_rounded,
                      count: HabitsDatabase.getByCategory('Insomnio / Rumiación Nocturna').length,
                    ),
                    _buildEmotionSquare(
                      category: 'Culpa / Autocrítica / Impostor',
                      title: 'Culpa',
                      subtitle: 'Autocrítica dura',
                      icon: Icons.favorite_border_rounded,
                      count: HabitsDatabase.getByCategory('Culpa / Autocrítica / Impostor').length,
                    ),
                    _buildEmotionSquare(
                      category: 'Bloqueo / Procrastinación / Parálisis TDAH',
                      title: 'Bloqueo',
                      subtitle: 'Parálisis al iniciar',
                      icon: Icons.lock_open_rounded,
                      count: HabitsDatabase.getByCategory('Bloqueo / Procrastinación / Parálisis TDAH').length,
                    ),
                    _buildEmotionSquare(
                      category: 'Oración / Meditación Bíblica / Fe',
                      title: 'Oración & Fe',
                      subtitle: 'Paz y descanso',
                      icon: Icons.auto_awesome_rounded,
                      count: HabitsDatabase.getByCategory('Oración / Meditación Bíblica / Fe').length,
                    ),
                    _buildFavoritesSquare(),
                  ],
                ),
                const SizedBox(height: 24),

                // 2. DESCONEXIÓN COMPACTA: SOLTAR EL TELÉFONO (sin muro de texto)
                LevBounceTap(
                  useSelectionHaptic: true,
                  pressedScale: 0.97,
                  onTap: () {
                    Navigator.of(context).push(
                      LevPageRoute(
                        builder: (_) => const PhoneDownScreen(),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFF233B32),
                          Color(0xFF172922),
                        ],
                      ),
                      borderRadius: LevTheme.cardRadius,
                      border: Border.all(
                        color: const Color(0xFF3A5C4E),
                        width: 1.8,
                      ),
                      boxShadow: LevTheme.tactileColorShadow(const Color(0xFF0E1D17)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: LevTheme.levMatcha.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.bedtime_rounded,
                              color: LevTheme.levMatchaLight,
                              size: 22,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Soltar el Teléfono',
                                style: TextStyle(fontFamily: 'Quicksand', 
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Desconexión consciente · 5 a 60 min',
                                style: TextStyle(fontFamily: 'PlusJakartaSans', 
                                  fontSize: 12,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 34,
                          height: 34,
                          decoration: const BoxDecoration(
                            color: LevTheme.levMatcha,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.arrow_forward_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 26),

                // 3. HERRAMIENTAS SOMÁTICAS DE CALMA (título completo sin recortar)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Herramientas Somáticas de Calma',
                      style: TextStyle(fontFamily: 'Quicksand', 
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: isDark ? LevTheme.levDarkText : LevTheme.levTextDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '4 espacios táctiles para bajar revoluciones sin pensar',
                      style: TextStyle(fontFamily: 'PlusJakartaSans', 
                        fontSize: 12.5,
                        color: isDark ? LevTheme.levDarkTextMuted : LevTheme.levTextMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 130,
                  child: ShaderMask(
                    shaderCallback: (bounds) => const LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [Colors.white, Colors.white, Colors.transparent],
                      stops: [0.0, 0.92, 1.0],
                    ).createShader(bounds),
                    blendMode: BlendMode.dstIn,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      clipBehavior: Clip.none,
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(0, 2, 16, 10),
                      children: [
                        _buildMinigameQuickCard(
                          icon: Icons.bubble_chart_rounded,
                          title: 'Burbujas Pop',
                          subtitle: 'Descarga de tensión',
                          color: const Color(0xFFD0E8F2),
                          accent: const Color(0xFF2C6D91),
                          onTap: () => SomaticMinigameModal.open(context, initialGameIndex: 0),
                        ),
                        const SizedBox(width: 12),
                        _buildMinigameQuickCard(
                          icon: Icons.landscape_rounded,
                          title: 'Arena Zen',
                          subtitle: 'Rastreo y grounding',
                          color: const Color(0xFFF2ECE1),
                          accent: const Color(0xFF6B5841),
                          onTap: () => SomaticMinigameModal.open(context, initialGameIndex: 1),
                        ),
                        const SizedBox(width: 12),
                        _buildMinigameQuickCard(
                          icon: Icons.auto_awesome_rounded,
                          title: 'Foco de Luz',
                          subtitle: 'Calma visual EMDR',
                          color: const Color(0xFF243B33),
                          accent: const Color(0xFFFFD166),
                          isDark: true,
                          onTap: () => SomaticMinigameModal.open(context, initialGameIndex: 2),
                        ),
                        const SizedBox(width: 12),
                        _buildMinigameQuickCard(
                          icon: Icons.water_drop_rounded,
                          title: 'Gotas de Agua',
                          subtitle: 'Hidroterapia y ondas',
                          color: const Color(0xFFE0F2F1),
                          accent: const Color(0xFF00796B),
                          onTap: () => SomaticMinigameModal.open(context, initialGameIndex: 3),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 60),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMinigameQuickCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required Color accent,
    required VoidCallback onTap,
    bool isDark = false,
  }) {
    return LevBounceTap(
      onTap: onTap,
      pressedScale: 0.94,
      child: Container(
        width: 148,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: color,
          borderRadius: LevTheme.cardRadius,
          border: Border.all(color: accent.withValues(alpha: 0.34), width: 1.8),
          boxShadow: LevTheme.tactileColorShadow(
            isDark ? const Color(0xFF0E1B16) : accent.withValues(alpha: 0.24),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isDark ? Colors.white12 : accent.withValues(alpha: 0.12),
                  ),
                  child: Icon(icon, size: 18, color: accent),
                ),
                const Spacer(),
                Icon(Icons.play_circle_fill_rounded, size: 18, color: accent),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontFamily: 'Quicksand', 
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.white : LevTheme.levTextDark,
              ),
            ),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontFamily: 'PlusJakartaSans', 
                fontSize: 11,
                color: isDark ? Colors.white.withValues(alpha: 0.75) : LevTheme.levTextMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmotionSquare({
    required String category,
    required String title,
    required String subtitle,
    required IconData icon,
    required int count,
  }) {
    final bgColor = LevTheme.getEmotionBgColor(category);
    final accentColor = LevTheme.getEmotionAccentColor(category);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return LevBounceTap(
      onTap: () => _openEmotion(category),
      enableHaptics: false,
      pressedScale: 0.95,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? LevTheme.levDarkSurface : const Color(0xFFFFFDF9),
          borderRadius: LevTheme.squareRadius,
          border: Border.all(
            color: isDark
                ? accentColor.withValues(alpha: 0.36)
                : accentColor.withValues(alpha: 0.34),
            width: 1.8,
          ),
          boxShadow: isDark
              ? LevTheme.darkTactileShadow
              : LevTheme.tactileColorShadow(accentColor.withValues(alpha: 0.24)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Icono en cápsula suave con color temático
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: isDark ? accentColor.withValues(alpha: 0.22) : bgColor,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: Icon(
                      icon,
                      size: 22,
                      color: isDark ? Color.lerp(accentColor, Colors.white, 0.45) : accentColor,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isDark ? LevTheme.levDarkSurfaceVariant : LevTheme.levCream,
                    borderRadius: LevTheme.pillRadius,
                  ),
                  child: Text(
                    '$count',
                    style: TextStyle(fontFamily: 'Quicksand', 
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Color.lerp(accentColor, Colors.white, 0.45) : accentColor,
                    ),
                  ),
                ),
              ],
            ),

            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontFamily: 'Quicksand', 
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: isDark ? LevTheme.levDarkText : LevTheme.levTextDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontFamily: 'PlusJakartaSans', 
                    fontSize: 11.5,
                    color: isDark ? LevTheme.levDarkTextMuted : LevTheme.levTextMuted,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFavoritesSquare() {
    final favCount = _favoriteIds.length;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return LevBounceTap(
      useSelectionHaptic: true,
      pressedScale: 0.95,
      onTap: () {
        // Abre favoritos
        final favHabits = HabitsDatabase.allHabits.where((h) => _favoriteIds.contains(h.id)).toList();
        if (favHabits.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Aún no tienes favoritos marcados con estrella ⭐'),
              duration: Duration(seconds: 2),
            ),
          );
        } else {
          _openHabitTimer(favHabits.first);
        }
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF282214) : const Color(0xFFFFFBEA),
          borderRadius: LevTheme.squareRadius,
          border: Border.all(
            color: isDark ? const Color(0xFF5D4A1F) : const Color(0xFFFFE082),
          ),
          boxShadow: isDark ? LevTheme.darkSoftShadow : LevTheme.softShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF3E3219) : const Color(0xFFFFECB3),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Center(
                    child: Icon(Icons.star_rounded, size: 24, color: Color(0xFFE0A83B)),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isDark ? LevTheme.levDarkSurfaceVariant : Colors.white,
                    borderRadius: LevTheme.pillRadius,
                  ),
                  child: Text(
                    '$favCount',
                    style: TextStyle(fontFamily: 'Quicksand', 
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isDark ? const Color(0xFFFFD54F) : const Color(0xFFB88235),
                    ),
                  ),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Favoritos',
                  style: TextStyle(fontFamily: 'Quicksand', 
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: isDark ? LevTheme.levDarkText : LevTheme.levTextDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Tus pausas clave',
                  style: TextStyle(fontFamily: 'PlusJakartaSans', 
                    fontSize: 11.5,
                    color: isDark ? LevTheme.levDarkTextMuted : LevTheme.levTextMuted,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchResultSquare(MicroHabit habit, Color bgColor, Color accentColor) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final effectiveAccent = isDark ? Color.lerp(accentColor, Colors.white, 0.45)! : accentColor;

    return LevBounceTap(
      onTap: () => _openHabitTimer(habit),
      enableHaptics: false,
      pressedScale: 0.95,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? LevTheme.levDarkSurface : const Color(0xFFFFFDF9),
          borderRadius: LevTheme.squareRadius,
          border: Border.all(
            color: isDark
                ? accentColor.withValues(alpha: 0.36)
                : accentColor.withValues(alpha: 0.34),
            width: 1.8,
          ),
          boxShadow: isDark
              ? LevTheme.darkTactileShadow
              : LevTheme.tactileColorShadow(accentColor.withValues(alpha: 0.24)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: isDark ? accentColor.withValues(alpha: 0.22) : bgColor,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Center(
                    child: Icon(
                      habit.icon,
                      size: 20,
                      color: isDark ? LevTheme.levMatchaNight : LevTheme.levMatchaDark,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isDark ? LevTheme.levDarkSurfaceVariant : LevTheme.levCream,
                    borderRadius: LevTheme.pillRadius,
                  ),
                  child: Text(
                    '60s',
                    style: TextStyle(fontFamily: 'Quicksand', 
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: effectiveAccent,
                    ),
                  ),
                ),
              ],
            ),
            Text(
              habit.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontFamily: 'Quicksand', 
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: isDark ? LevTheme.levDarkText : LevTheme.levTextDark,
              ),
            ),
            Row(
              children: [
                Text(
                  'Iniciar',
                  style: TextStyle(fontFamily: 'PlusJakartaSans', 
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: effectiveAccent,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(Icons.arrow_forward_rounded, size: 13, color: effectiveAccent),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
