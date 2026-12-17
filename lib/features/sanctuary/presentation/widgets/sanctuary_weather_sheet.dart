import 'package:flutter/material.dart';
import 'package:lev/core/theme/lev_theme.dart';
import 'package:lev/core/utils/haptics_helper.dart';
import 'package:lev/features/sanctuary/domain/sanctuary_state.dart';
import 'package:lev/features/sanctuary/presentation/controllers/sanctuary_controller.dart';

/// Modal para seleccionar la atmósfera meteorológica del Santuario
void showSanctuaryWeatherSheet(
  BuildContext context,
  SanctuaryController controller,
  SanctuaryWeather currentWeather,
) {
  HapticsHelper.selection();
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (context) {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      return Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        decoration: BoxDecoration(
          color: isDark ? LevTheme.levDarkSurface : LevTheme.levPaper,
          borderRadius: BorderRadius.vertical(top: LevTheme.sheetRadius.topLeft),
          border: Border(
            top: BorderSide(
              color: isDark ? LevTheme.levDarkBorder : LevTheme.levPaperBorder,
              width: 2.0,
            ),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4.5,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: isDark ? Colors.white24 : LevTheme.levPaperBorder,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            Text(
              'Atmósfera del Santuario',
              style: TextStyle(fontFamily: 'Quicksand', 
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: isDark ? LevTheme.levDarkText : LevTheme.levTextDark,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Elige el clima que acompañe tu momento presente',
              style: TextStyle(fontFamily: 'PlusJakartaSans', 
                fontSize: 12.5,
                color: isDark ? LevTheme.levDarkTextMuted : LevTheme.levTextMuted,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: SanctuaryWeather.values.map((w) {
                final isSelected = w == currentWeather;
                return InkWell(
                  onTap: () {
                    controller.setWeather(w);
                    Navigator.pop(context);
                  },
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: LevTheme.storybookPill(
                      isDark,
                      color: isSelected
                          ? (isDark ? LevTheme.levMatchaNight : LevTheme.levMatchaDark)
                          : (isDark ? LevTheme.levDarkSurfaceVariant : LevTheme.levPaper),
                      borderColor: isSelected
                          ? (isDark ? LevTheme.levMatchaNight : const Color(0xFF42613A))
                          : null,
                      ledgeColor: isSelected
                          ? (isDark ? const Color(0xFF0A120F) : const Color(0xFF3E5B37))
                          : null,
                      radius: 14,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          w.icon,
                          size: 24,
                          color: isSelected
                              ? (isDark ? LevTheme.levDarkBg : Colors.white)
                              : (isDark ? LevTheme.levMatchaNight : LevTheme.levMatchaDark),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          w.label,
                          style: TextStyle(fontFamily: 'Quicksand', 
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: isSelected
                                ? (isDark ? LevTheme.levDarkBg : Colors.white)
                                : (isDark ? LevTheme.levDarkText : LevTheme.levMatchaDark),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      );
    },
  );
}
