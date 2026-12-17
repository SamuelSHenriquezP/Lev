import 'package:flutter/material.dart';
import 'package:lev/core/theme/lev_theme.dart';
import 'package:lev/core/utils/haptics_helper.dart';
import 'package:lev/features/sanctuary/domain/sanctuary_state.dart';
import 'package:lev/features/sanctuary/presentation/controllers/sanctuary_controller.dart';

class EvolutionStagesTab extends StatelessWidget {
  final SanctuaryState currentSanctuary;
  final SanctuaryController controller;
  final VoidCallback onStateChanged;

  static const List<Map<String, dynamic>> stagesInfo = [
    {'stage': LevGrowthStage.seed, 'name': 'Semilla', 'xp': 0, 'desc': 'Semilla luminosa en reposo.'},
    {'stage': LevGrowthStage.germinating, 'name': 'Germinando', 'xp': 50, 'desc': 'Fisura de luz y primer brote.'},
    {'stage': LevGrowthStage.sprout, 'name': 'Brote', 'xp': 120, 'desc': 'Despierta su rostro sereno.'},
    {'stage': LevGrowthStage.bud, 'name': 'Capullo', 'xp': 250, 'desc': 'Antena dorada y cáliz suave.'},
    {'stage': LevGrowthStage.lev, 'name': 'Lev', 'xp': 450, 'desc': 'Forma icónica en plenitud.'},
    {'stage': LevGrowthStage.forestSpirit, 'name': 'Espíritu', 'xp': 800, 'desc': 'Flor botánica en plenitud.'},
  ];

  const EvolutionStagesTab({
    super.key,
    required this.currentSanctuary,
    required this.controller,
    required this.onStateChanged,
  });

  @override
  Widget build(BuildContext context) {
    final nextXp = currentSanctuary.xpToNextStage;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Lev evoluciona de forma natural cuando completas pausas conscientes (+25 XP) y sesiones de Soltar el Teléfono.',
          style: TextStyle(fontFamily: 'PlusJakartaSans', 
            fontSize: 12.5,
            color: isDark ? LevTheme.levDarkTextMuted : LevTheme.levTextMuted,
            height: 1.35,
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 132,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            padding: const EdgeInsets.only(bottom: 6),
            physics: const BouncingScrollPhysics(),
            itemCount: stagesInfo.length,
            separatorBuilder: (context, index) => const SizedBox(width: 10),
            itemBuilder: (context, i) {
              final item = stagesInfo[i];
              final stage = item['stage'] as LevGrowthStage;
              final minXp = item['xp'] as int;
              final isCurrent = currentSanctuary.growthStage == stage;
              final isUnlocked = currentSanctuary.experiencePoints >= minXp;
              final missingXp = (minXp - currentSanctuary.experiencePoints).clamp(0, 9999);

              return InkWell(
                onTap: () {
                  HapticsHelper.selection();
                  if (!isUnlocked) {
                    ScaffoldMessenger.of(context).hideCurrentSnackBar();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Faltan $missingXp XP para despertar a "${item['name']}". Completa pausas para crecer juntos.',
                          style: const TextStyle(fontFamily: 'PlusJakartaSans', fontWeight: FontWeight.w600),
                        ),
                        backgroundColor: LevTheme.levMatchaDark,
                        behavior: SnackBarBehavior.floating,
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  }
                },
                borderRadius: BorderRadius.circular(16),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: 112,
                  padding: const EdgeInsets.all(10),
                  decoration: LevTheme.storybookCard(
                    isDark,
                    color: isCurrent
                        ? (isDark ? LevTheme.levDarkSurfaceVariant : LevTheme.levMatchaLight)
                        : (isUnlocked
                            ? (isDark ? LevTheme.levDarkSurface : LevTheme.levPaper)
                            : (isDark ? const Color(0xFF131D1A) : const Color(0xFFF3F1EA))),
                    borderColor: isCurrent
                        ? (isDark ? LevTheme.levMatchaNight : LevTheme.levMatchaDark)
                        : null,
                    ledgeColor: isCurrent
                        ? (isDark ? const Color(0xFF0A120F) : const Color(0xFF4F7245))
                        : null,
                    radius: 16,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        isCurrent
                            ? Icons.check_circle_rounded
                            : (isUnlocked ? Icons.eco_rounded : Icons.lock_outline_rounded),
                        size: 20,
                        color: isCurrent
                            ? (isDark ? LevTheme.levMatchaNight : LevTheme.levMatchaDark)
                            : (isUnlocked
                                ? LevTheme.levMatcha
                                : (isDark ? LevTheme.levDarkTextMuted : LevTheme.levTextMuted)),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        item['name'] as String,
                        style: TextStyle(fontFamily: 'Quicksand', 
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: isUnlocked
                              ? (isDark ? LevTheme.levDarkText : LevTheme.levTextDark)
                              : (isDark ? LevTheme.levDarkTextMuted : LevTheme.levTextMuted),
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        isCurrent
                            ? 'Actual'
                            : (isUnlocked ? '${item['xp']}+ XP' : 'Faltan $missingXp XP'),
                        style: TextStyle(fontFamily: 'PlusJakartaSans', 
                          fontSize: 10.2,
                          fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
                          color: isCurrent
                              ? (isDark ? LevTheme.levMatchaNight : LevTheme.levMatchaDark)
                              : (isDark ? LevTheme.levDarkTextMuted : LevTheme.levTextMuted),
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        if (nextXp != null)
          Text(
            'Faltan $nextXp XP para la siguiente evolución botánica.',
            style: TextStyle(fontFamily: 'PlusJakartaSans', 
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: LevTheme.levMatchaDark,
            ),
          )
        else
          Text(
            'Lev ha alcanzado su forma final suprema. Sigue nutriendo tu bienestar.',
            style: TextStyle(fontFamily: 'PlusJakartaSans', 
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: LevTheme.levMatchaDark,
            ),
          ),
        const SizedBox(height: 10),
        Center(
          child: TextButton.icon(
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  shape: RoundedRectangleBorder(borderRadius: LevTheme.cardRadius),
                  title: Text('¿Comenzar de cero?', style: TextStyle(fontFamily: 'Quicksand', fontWeight: FontWeight.w700)),
                  content: Text(
                    'Lev volverá a ser una pequeña semilla (0 Gotas, 0 XP) para iniciar tu camino desde cero.',
                    style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 13.5),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('Cancelar'),
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE57373)),
                      child: const Text('Sí, reiniciar', style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              );
              if (confirm == true) {
                await controller.resetAllToZero();
                onStateChanged();
              }
            },
            icon: const Icon(Icons.restart_alt_rounded, size: 16, color: LevTheme.levTextMuted),
            label: Text(
              'Comenzar desde cero (Semilla, 0 Gotas)',
              style: TextStyle(fontFamily: 'PlusJakartaSans', 
                fontSize: 11.5,
                color: LevTheme.levTextMuted,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
