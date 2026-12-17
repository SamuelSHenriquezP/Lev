import 'package:flutter/material.dart';
import '../../../../core/theme/lev_theme.dart';
import '../../../sanctuary/domain/sanctuary_state.dart';

class LevGrowthCard extends StatelessWidget {
  final SanctuaryState sanctuary;
  const LevGrowthCard({super.key, required this.sanctuary});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final stage = sanctuary.growthStage;
    final progress = sanctuary.growthFactor;
    final nextXp = sanctuary.xpToNextStage;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: theme.brightness == Brightness.dark
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  LevTheme.levMatchaNight.withValues(alpha: 0.15),
                  LevTheme.levDarkSurfaceVariant,
                ],
              )
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  LevTheme.levMatcha.withValues(alpha: 0.15),
                  LevTheme.levMatchaDark.withValues(alpha: 0.08),
                ],
              ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: theme.brightness == Brightness.dark
              ? LevTheme.levDarkBorder
              : LevTheme.levPaperBorder,
          width: 1.8,
        ),
        boxShadow: theme.brightness == Brightness.dark
            ? LevTheme.darkTactileShadow
            : LevTheme.tactileShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: theme.brightness == Brightness.dark
                      ? LevTheme.levDarkSurface
                      : LevTheme.levPaper,
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(
                    color: theme.brightness == Brightness.dark
                        ? LevTheme.levMatchaNight.withValues(alpha: 0.4)
                        : LevTheme.levPaperBorder,
                    width: 1.6,
                  ),
                  boxShadow: theme.brightness == Brightness.dark
                      ? LevTheme.darkTactileShadow
                      : LevTheme.tactileShadow,
                ),
                child: Icon(
                  sanctuary.stageMaterialIcon,
                  size: 24,
                  color: theme.brightness == Brightness.dark
                      ? LevTheme.levMatchaNight
                      : LevTheme.levMatchaDark,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      sanctuary.stageName == 'Lev'
                          ? 'Lev · En Plenitud'
                          : 'Lev · ${sanctuary.stageName}',
                      style: TextStyle(fontFamily: 'Quicksand', 
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    Text(
                      nextXp != null && nextXp > 0
                          ? 'Faltan $nextXp XP para la siguiente etapa'
                          : 'Ha alcanzado su forma final',
                      style: TextStyle(fontFamily: 'PlusJakartaSans', 
                        fontSize: 12.5,
                        color: theme.brightness == Brightness.dark
                            ? LevTheme.levDarkTextMuted
                            : LevTheme.levTextMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Barra de 6 segmentos de crecimiento (fiel a las 6 etapas reales de Lev)
          Row(
            children: List.generate(LevGrowthStage.values.length, (i) {
              final filled = i <= stage.index;
              final isDark = theme.brightness == Brightness.dark;
              return Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  height: 8,
                  margin: EdgeInsets.only(right: i < LevGrowthStage.values.length - 1 ? 5 : 0),
                  decoration: BoxDecoration(
                    color: filled
                        ? (isDark ? LevTheme.levMatchaNight : LevTheme.levMatcha)
                        : (isDark ? LevTheme.levDarkSurfaceVariant : LevTheme.levMatchaLight),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 8),
          // Progreso dentro de la etapa
          if (nextXp != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress.clamp(0.0, 1.0),
                minHeight: 4,
                backgroundColor: theme.brightness == Brightness.dark
                    ? LevTheme.levDarkSurfaceVariant
                    : LevTheme.levMatchaLight,
                valueColor: AlwaysStoppedAnimation<Color>(
                  theme.brightness == Brightness.dark
                      ? LevTheme.levMatchaNight
                      : LevTheme.levMatchaDark,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class StatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const StatChip({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      decoration: BoxDecoration(
        color: isDark ? LevTheme.levDarkSurface : Colors.white,
        borderRadius: LevTheme.cardRadius,
        border: Border.all(color: isDark ? LevTheme.levDarkBorder : LevTheme.levBorder),
        boxShadow: isDark ? LevTheme.darkSoftShadow : LevTheme.softShadow,
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: isDark ? 0.18 : 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(fontFamily: 'Quicksand', 
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: isDark ? LevTheme.levDarkText : LevTheme.levTextDark,
            ),
          ),
          Text(
            label,
            style: TextStyle(fontFamily: 'PlusJakartaSans', 
              fontSize: 11,
              color: isDark ? LevTheme.levDarkTextMuted : LevTheme.levTextMuted,
            ),
          ),
        ],
      ),
    );
  }
}
