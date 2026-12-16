import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/lev_theme.dart';
import '../../../../core/utils/haptics_helper.dart';
import '../../../../core/widgets/lev_motion.dart';
import '../../domain/mood_entry.dart';
import '../controllers/journal_controller.dart';

class QuickMoodCheckInSection extends ConsumerStatefulWidget {
  const QuickMoodCheckInSection({super.key});

  @override
  ConsumerState<QuickMoodCheckInSection> createState() =>
      _QuickMoodCheckInSectionState();
}

class _QuickMoodCheckInSectionState
    extends ConsumerState<QuickMoodCheckInSection> {
  MoodLevel? _lastSelected;
  bool _showSavedToast = false;
  Timer? _toastTimer;

  @override
  void dispose() {
    _toastTimer?.cancel();
    super.dispose();
  }

  void _onSelectMood(MoodLevel mood) {
    HapticsHelper.selection();
    _toastTimer?.cancel();
    setState(() {
      _lastSelected = mood;
      _showSavedToast = true;
    });

    ref.read(journalProvider.notifier).addMoodEntry(
      mood: mood,
      tags: ['Check-in'],
      note: '',
    );

    _toastTimer = Timer(const Duration(milliseconds: 2500), () {
      if (mounted) {
        setState(() {
          _showSavedToast = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeAccent = isDark ? LevTheme.levMatchaNight : LevTheme.levMatchaDark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Check-in emocional',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontFamily: 'Quicksand', 
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: isDark ? LevTheme.levDarkText : LevTheme.levTextDark,
                ),
              ),
            ),
            const SizedBox(width: 8),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              child: _showSavedToast
                  ? Container(
                      key: const ValueKey('saved_toast'),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: isDark
                            ? LevTheme.levMatchaNight.withValues(alpha: 0.16)
                            : LevTheme.levMatchaLight,
                        borderRadius: LevTheme.pillRadius,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.check_circle_rounded, size: 13, color: activeAccent),
                          const SizedBox(width: 4),
                          Text(
                            'Registrado',
                            style: TextStyle(fontFamily: 'PlusJakartaSans', 
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: activeAccent,
                            ),
                          ),
                        ],
                      ),
                    )
                  : const SizedBox.shrink(key: ValueKey('no_toast')),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          '¿Cómo te encuentras en este momento?',
          style: TextStyle(fontFamily: 'PlusJakartaSans', 
            fontSize: 13,
            color: isDark ? LevTheme.levDarkTextMuted : LevTheme.levTextMuted,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          decoration: BoxDecoration(
            color: isDark ? LevTheme.levDarkSurface : Colors.white,
            borderRadius: LevTheme.cardRadius,
            border: Border.all(color: isDark ? LevTheme.levDarkBorder : LevTheme.levBorder),
            boxShadow: isDark ? LevTheme.darkSoftShadow : LevTheme.softShadow,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: MoodLevel.values.map((level) {
              final isSelected = _lastSelected == level;
              return Expanded(
                child: LevBounceTap(
                  onTap: () => _onSelectMood(level),
                  enableHaptics: false,
                  pressedScale: 0.90,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeOutCubic,
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? level.color.withValues(alpha: isDark ? 0.32 : 0.35)
                                : level.color.withValues(alpha: isDark ? 0.14 : 0.15),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected ? activeAccent : Colors.transparent,
                              width: 2.0,
                            ),
                            boxShadow: isSelected ? LevTheme.glowShadow : const [],
                          ),
                          child: Icon(
                            level.icon,
                            size: 20,
                            color: isSelected
                                ? activeAccent
                                : (isDark ? LevTheme.levDarkText : LevTheme.levTextDark),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          level.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: TextStyle(fontFamily: 'PlusJakartaSans', 
                            fontSize: 10,
                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                            color: isSelected
                                ? activeAccent
                                : (isDark ? LevTheme.levDarkTextMuted : LevTheme.levTextDark),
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
      ],
    );
  }
}
