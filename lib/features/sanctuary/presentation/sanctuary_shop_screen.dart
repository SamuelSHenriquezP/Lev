import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lev/core/theme/lev_theme.dart';
import 'package:lev/core/utils/haptics_helper.dart';
import 'package:lev/core/widgets/lev_motion.dart';
import 'package:lev/features/sanctuary/domain/sanctuary_state.dart';
import 'package:lev/features/sanctuary/presentation/controllers/sanctuary_controller.dart';
import 'package:lev/features/sanctuary/presentation/widgets/living_seed_spirit_painter.dart';
import 'package:lev/features/sanctuary/presentation/widgets/painters/lev_accessory_painter.dart';
import 'package:lev/features/sanctuary/presentation/widgets/painters/sanctuary_decor_painter.dart';

/// Pantalla moderna de Tienda & Armario de Lev.
/// Incluye vista previa en vivo de Lev, progreso de colección, filtros organizados
/// y tarjetas botánicas contemporáneas con micro-interacciones táctiles.
class SanctuaryShopScreen extends ConsumerStatefulWidget {
  const SanctuaryShopScreen({super.key});

  @override
  ConsumerState<SanctuaryShopScreen> createState() => _SanctuaryShopScreenState();
}

enum _ShopTab {
  all('Todos', Icons.grid_view_rounded),
  wardrobe('Armario', Icons.checkroom_rounded),
  nature('Jardín', Icons.park_rounded),
  furniture('Muebles', Icons.chair_rounded),
  lighting('Luces', Icons.lightbulb_rounded),
  companions('Fauna', Icons.pets_rounded);

  final String label;
  final IconData icon;
  const _ShopTab(this.label, this.icon);
}

enum _WardrobeFilter {
  all('Ver todo'),
  botanical('Botánico & Tierno'),
  anime('Anime & Magia'),
  gaming('Gaming & Pop');

  final String label;
  const _WardrobeFilter(this.label);
}

class _SanctuaryShopScreenState extends ConsumerState<SanctuaryShopScreen>
    with SingleTickerProviderStateMixin {
  _ShopTab _selectedTab = _ShopTab.all;
  _WardrobeFilter _wardrobeFilter = _WardrobeFilter.all;
  late final AnimationController _previewController;

  @override
  void initState() {
    super.initState();
    _previewController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
  }

  @override
  void dispose() {
    _previewController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sanctuary = ref.watch(sanctuaryProvider);
    final controller = ref.read(sanctuaryProvider.notifier);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final accessories = LevAccessory.values.where((a) => a != LevAccessory.none).toList();
    final filteredAccessories = _filterAccessories(accessories, _wardrobeFilter);
    final decorItems = SanctuaryDecorItem.values;
    final filteredDecor = _filterDecorItems(decorItems, _selectedTab);

    final totalCollectibles = accessories.length + decorItems.length;
    final unlockedCount =
        sanctuary.unlockedAccessories.where((a) => a != LevAccessory.none).length +
            sanctuary.unlockedDecors.length;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // --- 1. CABECERA LIMPIA + BALANCE DE GOTAS ---
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Tienda & Armario',
                            style: TextStyle(fontFamily: 'Quicksand', 
                              fontSize: 26,
                              fontWeight: FontWeight.w700,
                              color: theme.colorScheme.onSurface,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Viste a Lev y personaliza tu santuario',
                            style: TextStyle(fontFamily: 'PlusJakartaSans', 
                              fontSize: 13,
                              color: isDark ? LevTheme.levDarkTextMuted : LevTheme.levTextMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    _buildDropsBadge(sanctuary.careDrops, isDark),
                  ],
                ),
              ),
            ),

            // --- 2. TARJETA HERO: VISTA PREVIA EN VIVO DE LEV + COLECCIÓN ---
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
                child: LevStaggeredEntrance(
                  index: 0,
                  child: _buildLivePreviewHero(
                    sanctuary: sanctuary,
                    controller: controller,
                    unlockedCount: unlockedCount,
                    totalCollectibles: totalCollectibles,
                    isDark: isDark,
                    theme: theme,
                  ),
                ),
              ),
            ),

            // --- 3. BARRA DE FILTROS CON FADE LATERAL ---
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 18),
                child: ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      Colors.transparent,
                      Colors.white,
                      Colors.white,
                      Colors.transparent,
                    ],
                    stops: [0.0, 0.03, 0.96, 1.0],
                  ).createShader(bounds),
                  blendMode: BlendMode.dstIn,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    clipBehavior: Clip.none,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 2, 20, 10),
                    child: Row(
                      children: _ShopTab.values.map((tab) {
                        final isSelected = _selectedTab == tab;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: LevBounceTap(
                            useSelectionHaptic: true,
                            pressedScale: 0.93,
                            onTap: () => setState(() => _selectedTab = tab),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 240),
                              curve: Curves.easeOutCubic,
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? (isDark ? LevTheme.levMatchaNight : LevTheme.levMatchaDark)
                                    : (isDark ? LevTheme.levDarkSurface : const Color(0xFFFFFDF9)),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: isSelected
                                      ? (isDark ? LevTheme.levMatchaNight : const Color(0xFF3E5B35))
                                      : (isDark ? LevTheme.levDarkBorder : const Color(0xFFC5D8BE)),
                                  width: 1.8,
                                ),
                                boxShadow: isSelected
                                    ? LevTheme.tactileColorShadow(
                                        isDark ? const Color(0xFF285E4B) : const Color(0xFF3D5A34),
                                      )
                                    : (isDark ? LevTheme.darkTactileShadow : LevTheme.tactileShadow),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    tab.icon,
                                    size: 15,
                                    color: isSelected
                                        ? (isDark ? LevTheme.levDarkBg : Colors.white)
                                        : (isDark ? LevTheme.levDarkTextMuted : LevTheme.levMatchaDark),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    tab.label,
                                    style: TextStyle(
                                      fontFamily: 'Quicksand',
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: isSelected
                                          ? (isDark ? LevTheme.levDarkBg : Colors.white)
                                          : (isDark ? LevTheme.levDarkText : LevTheme.levTextDark),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ),
            ),

            // --- 4. SECCIÓN: ARMARIO DE LEV (ACCESORIOS) ---
            if (_selectedTab == _ShopTab.wardrobe || _selectedTab == _ShopTab.all) ...[
              SliverToBoxAdapter(
                child: _buildSectionHeader(
                  icon: Icons.checkroom_rounded,
                  iconBg: isDark
                      ? LevTheme.levPeachNight.withValues(alpha: 0.18)
                      : LevTheme.levPeach.withValues(alpha: 0.22),
                  iconColor: isDark ? LevTheme.levPeachNight : LevTheme.levPeachDark,
                  title: 'Armario de Lev (Accesorios)',
                  countLabel: '${filteredAccessories.length} estilos',
                  isDark: isDark,
                  theme: theme,
                ),
              ),
              // Sub-filtros por colección para ordenar los 29 accesorios sin agobio
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    clipBehavior: Clip.none,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 2, 20, 8),
                    child: Row(
                      children: _WardrobeFilter.values.map((wf) {
                        final selected = _wardrobeFilter == wf;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: LevBounceTap(
                            useSelectionHaptic: true,
                            pressedScale: 0.94,
                            onTap: () => setState(() => _wardrobeFilter = wf),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              curve: Curves.easeOutCubic,
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: selected
                                    ? (isDark ? LevTheme.levPeachNight : LevTheme.levPeach)
                                    : (isDark ? LevTheme.levDarkSurfaceVariant : const Color(0xFFFFF8F2)),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: selected
                                      ? (isDark ? LevTheme.levPeachNight : LevTheme.levPeachDark)
                                      : (isDark ? LevTheme.levDarkBorder : const Color(0xFFEAD4C8)),
                                  width: 1.5,
                                ),
                              ),
                              child: Text(
                                wf.label,
                                style: TextStyle(
                                  fontFamily: 'Quicksand',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: selected
                                      ? (isDark ? LevTheme.levDarkBg : Colors.white)
                                      : (isDark ? LevTheme.levDarkText : LevTheme.levTextDark),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 0.78,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final item = filteredAccessories[index];
                      final isUnlocked = sanctuary.unlockedAccessories.contains(item);
                      final isEquipped = sanctuary.activeAccessory == item;
                      final canAfford = sanctuary.careDrops >= item.dropCost;

                      return LevStaggeredEntrance(
                        index: index,
                        baseDelay: const Duration(milliseconds: 35),
                        child: _buildModernShopCard(
                          icon: item.icon,
                          previewWidget: CustomPaint(
                            size: const Size(84, 72),
                            painter: _AccessoryThumbnailPainter(item),
                          ),
                          name: item.name,
                          description: item.description,
                          dropCost: item.dropCost,
                          isUnlocked: isUnlocked,
                          isActive: isEquipped,
                          canAfford: canAfford,
                          activeBadgeText: 'Puesto',
                          activeButtonText: 'Quitar',
                          unlockedButtonText: 'Poner',
                          stageTint: isDark
                              ? LevTheme.levPeachNight.withValues(alpha: 0.14)
                              : const Color(0xFFFDF3EE),
                          accentColor: isDark ? LevTheme.levPeachNight : LevTheme.levPeachDark,
                          isDark: isDark,
                          theme: theme,
                          onAction: () async {
                            if (isUnlocked) {
                              await controller.equipAccessory(item);
                              if (mounted) _previewController.forward(from: 0.0);
                            } else {
                              if (!canAfford) {
                                _showInsufficientDrops(context, item.dropCost - sanctuary.careDrops);
                                return;
                              }
                              final ok = await controller.unlockAccessory(item);
                              if (ok && mounted) _previewController.forward(from: 0.0);
                              if (ok && context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                    content: Text('¡Equipaste "${item.name}" en Lev! 🌿'),
                                    backgroundColor: LevTheme.levMatchaDark,
                                    duration: const Duration(seconds: 2),
                                  ),
                                );
                              }
                            }
                          },
                        ),
                      );
                    },
                    childCount: filteredAccessories.length,
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],

            // --- 5. SECCIÓN: ELEMENTOS DEL SANTUARIO ---
            if (_selectedTab != _ShopTab.wardrobe) ...[
              SliverToBoxAdapter(
                child: _buildSectionHeader(
                  icon: Icons.yard_rounded,
                  iconBg: isDark
                      ? LevTheme.levMatchaNight.withValues(alpha: 0.18)
                      : LevTheme.levMatchaLight,
                  iconColor: isDark ? LevTheme.levMatchaNight : LevTheme.levMatchaDark,
                  title: _selectedTab == _ShopTab.all
                      ? 'Elementos del Santuario'
                      : 'Santuario · ${_selectedTab.label}',
                  countLabel: '${filteredDecor.length} objetos',
                  isDark: isDark,
                  theme: theme,
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 0.78,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final item = filteredDecor[index];
                      final isUnlocked = sanctuary.unlockedDecors.contains(item);
                      final isActive = sanctuary.activeDecors.contains(item);
                      final canAfford = sanctuary.careDrops >= item.dropCost;

                      return _buildModernShopCard(
                        icon: item.icon,
                        previewWidget: CustomPaint(
                          size: const Size(96, 76),
                          painter: _DecorThumbnailPainter(item),
                        ),
                        name: item.name,
                        description: item.description,
                        dropCost: item.dropCost,
                        isUnlocked: isUnlocked,
                        isActive: isActive,
                        canAfford: canAfford,
                        activeBadgeText: 'Activo',
                        activeButtonText: 'Guardar',
                        unlockedButtonText: 'Colocar',
                        stageTint: isDark
                            ? LevTheme.levMatchaNight.withValues(alpha: 0.12)
                            : const Color(0xFFF1F7F1),
                        accentColor: isDark ? LevTheme.levMatchaNight : LevTheme.levMatchaDark,
                        isDark: isDark,
                        theme: theme,
                        onAction: () async {
                          if (isUnlocked) {
                            await controller.toggleDecor(item);
                          } else {
                            if (!canAfford) {
                              _showInsufficientDrops(context, item.dropCost - sanctuary.careDrops);
                              return;
                            }
                            final ok = await controller.unlockDecor(item);
                            if (ok && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                  content: Text('¡Desbloqueaste "${item.name}" para tu santuario! ✨'),
                                  backgroundColor: LevTheme.levMatchaDark,
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            }
                          }
                        },
                      );
                    },
                    childCount: filteredDecor.length,
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 110)),
            ] else
              const SliverToBoxAdapter(child: SizedBox(height: 110)),
          ],
        ),
      ),
    );
  }

  Widget _buildDropsBadge(int careDrops, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? const [Color(0xFF132C3D), Color(0xFF18384D)]
              : const [Color(0xFFE3F4FE), Color(0xFFD0ECFC)],
        ),
        borderRadius: LevTheme.pillRadius,
        border: Border.all(
          color: isDark
              ? const Color(0xFF3898EC).withValues(alpha: 0.45)
              : const Color(0xFF81D4FA),
          width: 1.8,
        ),
        boxShadow: isDark
            ? LevTheme.darkTactileShadow
            : LevTheme.tactileColorShadow(const Color(0xFFABD9EE)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.water_drop_rounded,
            size: 17,
            color: Color(0xFF0288D1),
          ),
          const SizedBox(width: 5),
          LevAnimatedNumber(
            value: careDrops,
            style: TextStyle(fontFamily: 'PlusJakartaSans', 
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: isDark ? const Color(0xFF64B5F6) : const Color(0xFF0277BD),
            ),
          ),
          const SizedBox(width: 4),
          Text(
            'Gotas',
            style: TextStyle(fontFamily: 'PlusJakartaSans', 
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isDark ? const Color(0xFF90CAF9) : const Color(0xFF0288D1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLivePreviewHero({
    required SanctuaryState sanctuary,
    required SanctuaryController controller,
    required int unlockedCount,
    required int totalCollectibles,
    required bool isDark,
    required ThemeData theme,
  }) {
    final collectionProgress =
        totalCollectibles > 0 ? (unlockedCount / totalCollectibles).clamp(0.0, 1.0) : 0.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [const Color(0xFF1A2E28), const Color(0xFF13221D)]
              : [const Color(0xFFF3F8F1), const Color(0xFFFFFDF8)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark
              ? LevTheme.levMatchaNight.withValues(alpha: 0.28)
              : LevTheme.levPaperBorder,
          width: 1.8,
        ),
        boxShadow: isDark ? LevTheme.darkTactileShadow : LevTheme.tactileShadow,
      ),
      child: Row(
        children: [
          // Retrato en vivo de Lev con escala real (sizeScale: 1.0) para lucir su accesorio
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0, -0.15),
                radius: 0.95,
                colors: isDark
                    ? [const Color(0xFF233D34), const Color(0xFF14241E)]
                    : [const Color(0xFFFFFCEB), const Color(0xFFEAF3E6)],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark
                    ? LevTheme.levMatchaNight.withValues(alpha: 0.28)
                    : const Color(0xFFCDE0C6),
                width: 1.6,
              ),
            ),
            child: AnimatedBuilder(
              animation: _previewController,
              builder: (context, _) => CustomPaint(
                painter: LivingSeedSpiritPainter(
                  animationValue: _previewController.value,
                  emotion: LevEmotion.happy,
                  isPetting: false,
                  growthStage: sanctuary.growthStage,
                  activeAccessory: sanctuary.activeAccessory,
                  sizeScale: 1.05,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                      decoration: BoxDecoration(
                        color: isDark
                            ? LevTheme.levMatchaNight.withValues(alpha: 0.16)
                            : LevTheme.levMatchaLight,
                        borderRadius: LevTheme.pillRadius,
                      ),
                      child: Text(
                        sanctuary.stageName,
                        style: TextStyle(fontFamily: 'Quicksand', 
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: isDark ? LevTheme.levMatchaNight : LevTheme.levMatchaDark,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    if (sanctuary.activeAccessory != LevAccessory.none)
                      Flexible(
                        child: GestureDetector(
                          onTap: () {
                            HapticsHelper.selection();
                            controller.equipAccessory(LevAccessory.none);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? LevTheme.levPeachNight.withValues(alpha: 0.18)
                                  : const Color(0xFFFDF0E9),
                              borderRadius: LevTheme.pillRadius,
                              border: Border.all(
                                color: (isDark ? LevTheme.levPeachNight : LevTheme.levPeach)
                                    .withValues(alpha: 0.45),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(
                                    sanctuary.activeAccessory.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontFamily: 'Quicksand',
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: isDark ? LevTheme.levPeachNight : LevTheme.levPeachDark,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 3),
                                Icon(
                                  Icons.close_rounded,
                                  size: 12,
                                  color: isDark ? LevTheme.levPeachNight : LevTheme.levPeachDark,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Tu Colección Botánica',
                  style: TextStyle(fontFamily: 'Quicksand', 
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: collectionProgress,
                    minHeight: 6,
                    backgroundColor: isDark
                        ? LevTheme.levDarkSurfaceVariant
                        : LevTheme.levMatchaLight,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      isDark ? LevTheme.levMatchaNight : LevTheme.levMatcha,
                    ),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '$unlockedCount de $totalCollectibles desbloqueados · ${sanctuary.activeDecors.length} en el santuario',
                  style: TextStyle(fontFamily: 'PlusJakartaSans', 
                    fontSize: 11,
                    color: isDark ? LevTheme.levDarkTextMuted : LevTheme.levTextMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String countLabel,
    required bool isDark,
    required ThemeData theme,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 16, color: iconColor),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: TextStyle(fontFamily: 'Quicksand', 
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: isDark ? LevTheme.levDarkSurfaceVariant : const Color(0xFFF2EFEA),
              borderRadius: LevTheme.pillRadius,
            ),
            child: Text(
              countLabel,
              style: TextStyle(fontFamily: 'PlusJakartaSans', 
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: isDark ? LevTheme.levDarkTextMuted : LevTheme.levTextMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModernShopCard({
    required IconData icon,
    Widget? previewWidget,
    required String name,
    required String description,
    required int dropCost,
    required bool isUnlocked,
    required bool isActive,
    required bool canAfford,
    required String activeBadgeText,
    required String activeButtonText,
    required String unlockedButtonText,
    required Color stageTint,
    required Color accentColor,
    required bool isDark,
    required ThemeData theme,
    required VoidCallback onAction,
  }) {
    final activeBorderColor = isDark ? LevTheme.levMatchaNight : LevTheme.levMatcha;

    return LevBounceTap(
      onTap: onAction,
      pressedScale: 0.96,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isDark ? LevTheme.levDarkSurface : const Color(0xFFFFFDF9),
          borderRadius: LevTheme.cardRadius,
          border: Border.all(
            color: isActive
                ? activeBorderColor
                : (isDark ? LevTheme.levDarkBorder : const Color(0xFFCDE0C6)),
            width: isActive ? 2.2 : 1.8,
          ),
          boxShadow: isActive
              ? LevTheme.tactileColorShadow(Color.lerp(activeBorderColor, Colors.black, 0.20)!)
              : (isDark ? LevTheme.darkTactileShadow : LevTheme.tactileShadow),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Escenario visual superior de la tarjeta con miniatura ilustrada real
            Container(
              height: 82,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 0.95,
                  colors: isActive
                      ? [
                          isDark
                              ? LevTheme.levMatchaNight.withValues(alpha: 0.24)
                              : const Color(0xFFE7F3E5),
                          isDark
                              ? LevTheme.levMatchaNight.withValues(alpha: 0.10)
                              : LevTheme.levMatchaLight,
                        ]
                      : [
                          isDark ? LevTheme.levDarkSurfaceVariant : Colors.white.withValues(alpha: 0.85),
                          stageTint,
                        ],
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Stack(
                children: [
                  Center(
                    child: previewWidget ??
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: isDark
                                ? LevTheme.levDarkSurface.withValues(alpha: 0.75)
                                : Colors.white.withValues(alpha: 0.88),
                            shape: BoxShape.circle,
                            boxShadow: LevTheme.softShadow,
                          ),
                          child: Icon(
                            icon,
                            size: 22,
                            color: isActive ? activeBorderColor : accentColor,
                          ),
                        ),
                  ),
                  // Badge superior derecho (Estado o Precio)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: isActive
                        ? Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: activeBorderColor,
                              borderRadius: LevTheme.pillRadius,
                            ),
                            child: Text(
                              activeBadgeText,
                              style: TextStyle(fontFamily: 'PlusJakartaSans', 
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: isDark ? LevTheme.levDarkBg : Colors.white,
                              ),
                            ),
                          )
                        : !isUnlocked
                            ? Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? LevTheme.levDarkSurface.withValues(alpha: 0.90)
                                      : Colors.white.withValues(alpha: 0.92),
                                  borderRadius: LevTheme.pillRadius,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.water_drop_rounded,
                                      size: 11,
                                      color: Color(0xFF0288D1),
                                    ),
                                    const SizedBox(width: 2),
                                    Text(
                                      '$dropCost',
                                      style: TextStyle(fontFamily: 'PlusJakartaSans', 
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: isDark
                                            ? const Color(0xFF64B5F6)
                                            : const Color(0xFF0277BD),
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? LevTheme.levDarkSurface.withValues(alpha: 0.85)
                                      : Colors.white.withValues(alpha: 0.90),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.check_rounded,
                                  size: 12,
                                  color: activeBorderColor,
                                ),
                              ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              name,
              style: TextStyle(fontFamily: 'Quicksand', 
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurface,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 3),
            Text(
              description,
              style: TextStyle(fontFamily: 'PlusJakartaSans', 
                fontSize: 11,
                color: isDark ? LevTheme.levDarkTextMuted : LevTheme.levTextMuted,
                height: 1.3,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const Spacer(),
            // Botón de acción Storybook 3D armonizado con la paleta botánica
            Container(
              width: double.infinity,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isActive
                    ? (isDark ? LevTheme.levDarkSurfaceVariant : const Color(0xFFF1ECE4))
                    : isUnlocked
                        ? (isDark ? LevTheme.levMatchaNight : LevTheme.levMatcha)
                        : canAfford
                            ? (isDark ? LevTheme.levPeachNight : LevTheme.levPeachDark)
                            : (isDark ? Colors.white10 : const Color(0xFFEDEAE4)),
                borderRadius: BorderRadius.circular(16),
                boxShadow: isActive || !canAfford && !isUnlocked
                    ? null
                    : [
                        BoxShadow(
                          color: isUnlocked
                              ? (isDark ? const Color(0xFF285E4B) : const Color(0xFF537043))
                              : (isDark ? const Color(0xFF8C4936) : const Color(0xFFB54D34)),
                          blurRadius: 0,
                          offset: const Offset(0, 3),
                        ),
                      ],
              ),
              child: Text(
                isActive
                    ? activeButtonText
                    : isUnlocked
                        ? unlockedButtonText
                        : canAfford
                            ? 'Desbloquear'
                            : 'Faltan Gotas',
                style: TextStyle(
                  fontFamily: 'Quicksand',
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: isActive
                      ? (isDark ? LevTheme.levDarkText : LevTheme.levTextDark)
                      : isUnlocked
                          ? (isDark ? LevTheme.levDarkBg : Colors.white)
                          : canAfford
                              ? (isDark ? LevTheme.levDarkBg : Colors.white)
                              : (isDark ? Colors.white38 : LevTheme.levTextMuted),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<LevAccessory> _filterAccessories(List<LevAccessory> items, _WardrobeFilter filter) {
    switch (filter) {
      case _WardrobeFilter.all:
        return items;
      case _WardrobeFilter.botanical:
        return items.where((a) => const {
              LevAccessory.sakuraFlower,
              LevAccessory.cloverSprout,
              LevAccessory.lavenderScarf,
              LevAccessory.nightCap,
              LevAccessory.goldenCrown,
              LevAccessory.mushroomHat,
              LevAccessory.cozyGlasses,
              LevAccessory.leafCape,
              LevAccessory.starlightHalo,
              LevAccessory.flowerCrown,
              LevAccessory.catEars,
              LevAccessory.frogHood,
            }.contains(a)).toList();
      case _WardrobeFilter.anime:
        return items.where((a) => const {
              LevAccessory.strawHat,
              LevAccessory.ninjaHeadband,
              LevAccessory.forestLeafHat,
              LevAccessory.trainerCap,
              LevAccessory.wizardHat,
              LevAccessory.witchBow,
              LevAccessory.houseScarf,
              LevAccessory.electricEars,
              LevAccessory.spiritMask,
            }.contains(a)).toList();
      case _WardrobeFilter.gaming:
        return items.where((a) => const {
              LevAccessory.heroTunicCap,
              LevAccessory.pixelShades,
              LevAccessory.plumberCap,
              LevAccessory.princessCrown,
              LevAccessory.gamerHeadset,
              LevAccessory.explorerBeret,
              LevAccessory.astroHelmet,
              LevAccessory.dapperBowtie,
            }.contains(a)).toList();
    }
  }

  List<SanctuaryDecorItem> _filterDecorItems(List<SanctuaryDecorItem> items, _ShopTab tab) {
    switch (tab) {
      case _ShopTab.all:
        return items;
      case _ShopTab.nature:
        return items.where((i) => i.category == DecorCategory.nature).toList();
      case _ShopTab.furniture:
        return items.where((i) => i.category == DecorCategory.furniture).toList();
      case _ShopTab.lighting:
        return items.where((i) => i.category == DecorCategory.lighting).toList();
      case _ShopTab.companions:
        return items.where((i) => i.category == DecorCategory.companions).toList();
      case _ShopTab.wardrobe:
        return [];
    }
  }

  void _showInsufficientDrops(BuildContext context, int missing) {
    HapticsHelper.light();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Text('Te faltan $missing gotas. ¡Completa un microhábito para obtenerlas! 💧'),
        backgroundColor: const Color(0xFF0288D1),
        duration: const Duration(seconds: 3),
      ),
    );
  }
}

class _AccessoryThumbnailPainter extends CustomPainter {
  final LevAccessory accessory;

  const _AccessoryThumbnailPainter(this.accessory);

  @override
  void paint(Canvas canvas, Size size) {
    LevAccessoryPainter.drawPreview(canvas, size, accessory);
  }

  @override
  bool shouldRepaint(covariant _AccessoryThumbnailPainter oldDelegate) =>
      oldDelegate.accessory != accessory;
}

class _DecorThumbnailPainter extends CustomPainter {
  final SanctuaryDecorItem item;

  const _DecorThumbnailPainter(this.item);

  @override
  void paint(Canvas canvas, Size size) {
    SanctuaryDecorPainter.drawPreview(canvas, size, item);
  }

  @override
  bool shouldRepaint(covariant _DecorThumbnailPainter oldDelegate) =>
      oldDelegate.item != item;
}
