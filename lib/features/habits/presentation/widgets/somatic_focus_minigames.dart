import 'package:flutter/material.dart';
import 'package:lev/core/theme/lev_theme.dart';
import 'package:lev/core/utils/haptics_helper.dart';
import 'package:lev/core/widgets/lev_motion.dart';

export 'minigames/bubble_pop_minigame.dart';
export 'minigames/zen_sand_minigame.dart';
export 'minigames/light_tracker_minigame.dart';
export 'minigames/water_ripple_minigame.dart';

import 'minigames/bubble_pop_minigame.dart';
import 'minigames/zen_sand_minigame.dart';
import 'minigames/light_tracker_minigame.dart';
import 'minigames/water_ripple_minigame.dart';

/// Modal o pantalla para abrir cualquiera de los minijuegos somáticos de concentración.
class SomaticMinigameModal {
  static void open(BuildContext context, {required int initialGameIndex}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => SomaticMinigamesContainer(initialIndex: initialGameIndex),
    );
  }
}

class SomaticMinigamesContainer extends StatefulWidget {
  final int initialIndex;

  const SomaticMinigamesContainer({super.key, required this.initialIndex});

  @override
  State<SomaticMinigamesContainer> createState() => _SomaticMinigamesContainerState();
}

class _SomaticMinigamesContainerState extends State<SomaticMinigamesContainer> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, 3);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: MediaQuery.of(context).size.height * 0.84,
      decoration: BoxDecoration(
        color: isDark ? LevTheme.levDarkBg : LevTheme.levCream,
        borderRadius: BorderRadius.vertical(top: LevTheme.sheetRadius.topLeft),
        border: Border(
          top: BorderSide(
            color: isDark ? LevTheme.levDarkBorder : LevTheme.levBorder.withValues(alpha: 0.7),
          ),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x26000000),
            blurRadius: 32,
            offset: Offset(0, -6),
          ),
        ],
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          // Indicador de arrastre
          Container(
            width: 44,
            height: 5,
            decoration: BoxDecoration(
              color: isDark ? Colors.white24 : LevTheme.levBorder,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(height: 14),

          // Pestañas de las 4 herramientas somáticas esenciales (sin recorte de sombra 3D)
          SizedBox(
            height: 50,
            child: ListView(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
              children: [
                _buildGameTab(0, 'Burbujas', Icons.bubble_chart_rounded),
                const SizedBox(width: 8),
                _buildGameTab(1, 'Arena Zen', Icons.landscape_rounded),
                const SizedBox(width: 8),
                _buildGameTab(2, 'Foco de Luz', Icons.auto_awesome_rounded),
                const SizedBox(width: 8),
                _buildGameTab(3, 'Estanque', Icons.water_drop_rounded),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Área interactiva del anclaje activo
          Expanded(
            child: IndexedStack(
              index: _currentIndex,
              children: const [
                BubblePopMinigame(),
                ZenSandMinigame(),
                LightTrackerMinigame(),
                WaterRippleMinigame(),
              ],
            ),
          ),

          // Invitación activa a soltar la pantalla y volver a la vida real (botón 3D táctil)
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
            child: LevBounceTap(
              useSelectionHaptic: true,
              onTap: () {
                HapticsHelper.medium();
                Navigator.of(context).pop();
              },
              child: Container(
                width: double.infinity,
                height: 50,
                decoration: LevTheme.storybookPill(
                  isDark,
                  color: isDark ? LevTheme.levMatchaNight : LevTheme.levMatchaDark,
                  borderColor: isDark ? LevTheme.levMatchaNight : const Color(0xFF42613A),
                  ledgeColor: isDark ? const Color(0xFF0A120F) : const Color(0xFF3E5B37),
                  radius: 15,
                ),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.check_circle_outline_rounded,
                      size: 18,
                      color: isDark ? LevTheme.levDarkBg : Colors.white,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'Ya me siento en calma, soltar teléfono 🌿',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Quicksand',
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: isDark ? LevTheme.levDarkBg : Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameTab(int index, String label, IconData icon) {
    final isSelected = _currentIndex == index;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return LevBounceTap(
      onTap: () {
        HapticsHelper.selection();
        setState(() {
          _currentIndex = index;
        });
      },
      pressedScale: 0.94,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        alignment: Alignment.center,
        decoration: LevTheme.storybookPill(
          isDark,
          color: isSelected
              ? (isDark ? LevTheme.levMatchaNight : LevTheme.levMatchaDark)
              : null,
          borderColor: isSelected
              ? (isDark ? LevTheme.levMatchaNight : const Color(0xFF42613A))
              : null,
          ledgeColor: isSelected
              ? (isDark ? const Color(0xFF0A120F) : const Color(0xFF3E5B37))
              : null,
          radius: 13,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 15,
              color: isSelected
                  ? Colors.white
                  : (isDark ? const Color(0xFFB5DFB8) : LevTheme.levMatchaDark),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(fontFamily: 'Quicksand', 
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: isSelected
                    ? Colors.white
                    : (isDark ? LevTheme.levDarkText : LevTheme.levTextDark),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

