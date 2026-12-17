import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/audio/sanctuary_audio_service.dart';
import '../../../../core/theme/lev_theme.dart';
import '../../../../core/utils/haptics_helper.dart';

class SanctuaryAudioDialog extends ConsumerWidget {
  const SanctuaryAudioDialog({super.key});

  static void show(BuildContext context) {
    HapticsHelper.light();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? LevTheme.levDarkSurface : LevTheme.levPaper,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: LevTheme.sheetRadius.topLeft),
        side: BorderSide(
          color: isDark ? LevTheme.levDarkBorder : LevTheme.levPaperBorder,
          width: 2.0,
        ),
      ),
      builder: (context) => const SanctuaryAudioDialog(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audioState = ref.watch(sanctuaryAudioProvider);
    final audioNotifier = ref.read(sanctuaryAudioProvider.notifier);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final sounds = SanctuarySound.values.where((s) => s != SanctuarySound.none).toList();

    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 16, 22, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: isDark ? LevTheme.levDarkBorder : LevTheme.levPaperBorder,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: LevTheme.storybookPill(
                  isDark,
                  color: isDark ? LevTheme.levDarkSurfaceVariant : LevTheme.levMatchaLight,
                  radius: 13,
                ),
                child: Icon(
                  Icons.headphones_rounded,
                  size: 21,
                  color: isDark ? LevTheme.levMatchaNight : LevTheme.levMatchaDark,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sonidos del Santuario',
                      style: TextStyle(fontFamily: 'Quicksand', 
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: isDark ? LevTheme.levDarkText : LevTheme.levTextDark,
                      ),
                    ),
                    Text(
                      'Ambientes calmos para desconectar de las redes',
                      style: TextStyle(fontFamily: 'PlusJakartaSans', 
                        fontSize: 12,
                        color: isDark ? LevTheme.levDarkTextMuted : LevTheme.levTextMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Lista de paisajes sonoros en estilo Storybook 3D
          ...sounds.map((sound) {
            final isCurrent = audioState.currentSound == sound && audioState.isPlaying;

            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                decoration: LevTheme.storybookCard(
                  isDark,
                  color: isCurrent
                      ? (isDark ? LevTheme.levDarkSurfaceVariant : LevTheme.levMatchaLight)
                      : null,
                  borderColor: isCurrent
                      ? (isDark ? LevTheme.levMatchaNight : LevTheme.levMatchaDark)
                      : null,
                  ledgeColor: isCurrent
                      ? (isDark ? const Color(0xFF0A120F) : const Color(0xFF4F7245))
                      : null,
                  radius: 16,
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
                  leading: Text(sound.emoji, style: const TextStyle(fontSize: 25)),
                  title: Text(
                    sound.title,
                    style: TextStyle(fontFamily: 'Quicksand', 
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: isDark ? LevTheme.levDarkText : LevTheme.levTextDark,
                    ),
                  ),
                  subtitle: Text(
                    sound.description,
                    style: TextStyle(fontFamily: 'PlusJakartaSans', 
                      fontSize: 11.5,
                      color: isDark ? LevTheme.levDarkTextMuted : LevTheme.levTextMuted,
                    ),
                  ),
                  trailing: IconButton(
                    icon: Icon(
                      isCurrent ? Icons.pause_circle_filled_rounded : Icons.play_circle_fill_rounded,
                      color: isDark ? LevTheme.levMatchaNight : LevTheme.levMatchaDark,
                      size: 32,
                    ),
                    onPressed: () {
                      HapticsHelper.selection();
                      audioNotifier.toggleSound(sound);
                    },
                  ),
                ),
              ),
            );
          }),

          const SizedBox(height: 12),

          // Control de volumen
          if (audioState.isPlaying) ...[
            Row(
              children: [
                const Icon(Icons.volume_down_rounded, size: 20, color: LevTheme.levTextMuted),
                Expanded(
                  child: Slider(
                    value: audioState.volume,
                    activeColor: LevTheme.levMatcha,
                    inactiveColor: LevTheme.levMatchaLight,
                    onChanged: (val) => audioNotifier.setVolume(val),
                  ),
                ),
                const Icon(Icons.volume_up_rounded, size: 20, color: LevTheme.levTextMuted),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

