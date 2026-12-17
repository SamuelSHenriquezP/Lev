import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lev/core/theme/lev_theme.dart';
import 'package:lev/core/utils/haptics_helper.dart';
import 'package:lev/core/widgets/lev_motion.dart';
import 'package:lev/features/companion/domain/chat_message.dart';
import 'package:lev/features/companion/presentation/controllers/companion_controller.dart';
import 'package:lev/features/habits/domain/micro_habit.dart';
import 'package:lev/features/habits/presentation/habit_timer_screen.dart';
import 'package:lev/features/sanctuary/domain/sanctuary_state.dart';
import 'package:lev/features/sanctuary/presentation/controllers/sanctuary_controller.dart';
import '../../../core/widgets/pin_protection_gate.dart';

class CompanionChatScreen extends ConsumerStatefulWidget {
  const CompanionChatScreen({super.key});

  @override
  ConsumerState<CompanionChatScreen> createState() => _CompanionChatScreenState();
}

class _CompanionChatScreenState extends ConsumerState<CompanionChatScreen> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  void _sendMessage([String? quickText]) {
    final text = quickText ?? _textController.text.trim();
    if (text.isEmpty) return;

    ref.read(companionProvider.notifier).sendUserMessage(text);
    if (quickText == null) {
      _textController.clear();
    }
    _scrollToBottom();
  }

  void _openHabit(MicroHabit habit) {
    HapticsHelper.light();
    Navigator.of(context).push(
      LevPageRoute(
        builder: (context) => HabitTimerScreen(habit: habit),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(companionProvider);
    final sanctuaryState = ref.watch(sanctuaryProvider);
    final lastLevMessage = state.messages.reversed.where((m) => m.isFromLev).firstOrNull;
    final quickReplies = lastLevMessage?.quickReplies ?? const <String>[];

    ref.listen(companionProvider, (prev, next) {
      if (prev?.messages.length != next.messages.length) {
        _scrollToBottom();
      }
    });

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final activeAccent = isDark ? LevTheme.levMatchaNight : LevTheme.levMatchaDark;

    return PinProtectionGate(
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        body: Container(
          decoration: BoxDecoration(gradient: LevTheme.storybookBackdrop(isDark)),
          child: SafeArea(
            child: Column(
              children: [
                // Cabecera táctil Storybook 3D
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                  child: Row(
                    children: [
                      if (Navigator.of(context).canPop()) ...[
                        LevBounceTap(
                          useSelectionHaptic: true,
                          onTap: () => Navigator.of(context).pop(),
                          child: Container(
                            width: 42,
                            height: 42,
                            decoration: LevTheme.storybookPill(isDark, radius: 13),
                            child: Icon(
                              Icons.arrow_back_ios_new_rounded,
                              size: 18,
                              color: isDark ? LevTheme.levDarkText : LevTheme.levTextDark,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                      ],
                      Container(
                        width: 40,
                        height: 40,
                        decoration: LevTheme.storybookPill(
                          isDark,
                          color: isDark
                              ? LevTheme.levMatchaNight.withValues(alpha: 0.16)
                              : LevTheme.levMatchaLight,
                          radius: 12,
                        ),
                        child: Center(
                          child: Icon(Icons.spa_rounded, color: activeAccent, size: 19),
                        ),
                      ),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Espacio de Diálogo',
                              style: TextStyle(
                                fontFamily: 'Quicksand',
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: isDark ? LevTheme.levDarkText : LevTheme.levTextDark,
                              ),
                            ),
                            Text(
                              _getStatusSubtitle(sanctuaryState.emotion),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: 'PlusJakartaSans',
                                fontSize: 11.5,
                                color: activeAccent,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              // --- LISTA DE MENSAJES ESTILO TARJETAS ---
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                itemCount: state.messages.length,
                itemBuilder: (context, index) {
                  final msg = state.messages[index];
                  return _buildMessageItem(msg, isDark);
                },
              ),
            ),

            // Indicador sutil de respiración/escucha
            if (state.isTyping)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                child: Row(
                  children: [
                    SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(activeAccent),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Lev está sintiendo tus palabras...',
                      style: TextStyle(fontFamily: 'PlusJakartaSans', 
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                        color: isDark ? LevTheme.levDarkTextMuted : LevTheme.levTextMuted,
                      ),
                    ),
                  ],
                ),
              ),

            // --- PÍLDORAS TÁCTILES DE RESPUESTA RÁPIDA (sin recorte de sombra 3D) ---
            if (quickReplies.isNotEmpty)
              SizedBox(
                height: 52,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.none,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
                  itemCount: quickReplies.length,
                  separatorBuilder: (context, index) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final reply = quickReplies[index];
                    return LevBounceTap(
                      useSelectionHaptic: true,
                      pressedScale: 0.94,
                      onTap: () => _sendMessage(reply),
                      child: Container(
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: LevTheme.storybookPill(isDark, radius: 13),
                        child: Text(
                          reply,
                          style: TextStyle(fontFamily: 'PlusJakartaSans', 
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: isDark ? LevTheme.levDarkText : LevTheme.levTextDark,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

            // --- BARRA DE ENTRADA DE TEXTO STORYBOOK 3D ---
            Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              decoration: BoxDecoration(
                color: isDark ? LevTheme.levDarkSurface : LevTheme.levPaper,
                border: Border(
                  top: BorderSide(
                    color: isDark ? LevTheme.levDarkBorder : LevTheme.levPaperBorder,
                    width: 1.6,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _textController,
                      style: TextStyle(fontFamily: 'PlusJakartaSans', 
                        fontSize: 14,
                        color: isDark ? LevTheme.levDarkText : LevTheme.levTextDark,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Cuéntale a Lev cómo estás...',
                        hintStyle: TextStyle(fontFamily: 'PlusJakartaSans', 
                          fontSize: 14,
                          color: isDark ? LevTheme.levDarkTextMuted : LevTheme.levTextMuted,
                        ),
                        fillColor: isDark
                            ? LevTheme.levDarkSurfaceVariant
                            : LevTheme.levCream,
                        filled: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: LevTheme.pillRadius,
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: LevTheme.pillRadius,
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: LevTheme.pillRadius,
                          borderSide: BorderSide(
                            color: isDark ? LevTheme.levMatchaNight : LevTheme.levMatcha,
                            width: 1.5,
                          ),
                        ),
                      ),
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  LevBounceTap(
                    pressedScale: 0.90,
                    onTap: () => _sendMessage(),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: LevTheme.storybookPill(
                        isDark,
                        color: isDark ? LevTheme.levMatchaNight : LevTheme.levMatchaDark,
                        borderColor: isDark ? LevTheme.levMatchaNight : const Color(0xFF42613A),
                        ledgeColor: isDark ? const Color(0xFF0A120F) : const Color(0xFF3E5B37),
                        radius: 13,
                      ),
                      child: Icon(
                        Icons.arrow_upward_rounded,
                        color: isDark ? LevTheme.levDarkBg : Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
        ),
    ));
  }

  Widget _buildMessageItem(ChatMessage msg, bool isDark) {
    final activeAccent = isDark ? LevTheme.levMatchaNight : LevTheme.levMatchaDark;

    if (msg.isFromLev) {
      return TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.0, end: 1.0),
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        builder: (context, value, child) => Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1.0 - value) * 8.0),
            child: child,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 32,
                height: 32,
                margin: const EdgeInsets.only(top: 2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isDark
                      ? LevTheme.levMatchaNight.withValues(alpha: 0.16)
                      : LevTheme.levMatchaLight,
                  border: Border.all(
                    color: (isDark ? LevTheme.levMatchaNight : LevTheme.levMatcha)
                        .withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: Center(
                  child: Icon(Icons.eco_rounded, size: 16, color: activeAccent),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Tarjeta de mensaje no-obvio
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                      decoration: BoxDecoration(
                        color: isDark ? LevTheme.levDarkSurface : Colors.white,
                        borderRadius: const BorderRadius.only(
                          topRight: Radius.circular(20),
                          bottomLeft: Radius.circular(20),
                          bottomRight: Radius.circular(20),
                          topLeft: Radius.circular(6),
                        ),
                        border: Border.all(
                          color: isDark ? LevTheme.levDarkBorder : LevTheme.levBorder,
                        ),
                        boxShadow: isDark ? LevTheme.darkSoftShadow : LevTheme.softShadow,
                      ),
                      child: Text(
                        msg.text,
                        style: TextStyle(fontFamily: 'PlusJakartaSans', 
                          fontSize: 14,
                          color: isDark ? LevTheme.levDarkText : LevTheme.levTextDark,
                          height: 1.48,
                        ),
                      ),
                    ),
                    if (msg.recommendedHabit != null) ...[
                      const SizedBox(height: 10),
                      _buildEmbeddedHabitCard(msg.recommendedHabit!, isDark),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    } else {
      // Mensaje del usuario en tarjeta
      return TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.0, end: 1.0),
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        builder: (context, value, child) => Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1.0 - value) * 8.0),
            child: child,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: isDark ? LevTheme.levMatchaNight : LevTheme.levMatcha,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(6),
                      bottomLeft: Radius.circular(20),
                      bottomRight: Radius.circular(20),
                    ),
                    boxShadow: isDark ? LevTheme.darkSoftShadow : LevTheme.softShadow,
                  ),
                  child: Text(
                    msg.text,
                    style: TextStyle(fontFamily: 'PlusJakartaSans', 
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: isDark ? LevTheme.levDarkBg : Colors.white,
                      height: 1.4,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }
  }

  Widget _buildEmbeddedHabitCard(MicroHabit habit, bool isDark) {
    final activeAccent = isDark ? LevTheme.levMatchaNight : LevTheme.levMatchaDark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark
            ? LevTheme.levDarkSurfaceVariant
            : LevTheme.levMatchaLight.withValues(alpha: 0.72),
        borderRadius: LevTheme.cardRadius,
        border: Border.all(
          color: (isDark ? LevTheme.levMatchaNight : LevTheme.levMatcha).withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: isDark ? LevTheme.levDarkSurface : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Icon(habit.icon, size: 20, color: activeAccent),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  habit.title,
                  style: TextStyle(fontFamily: 'Quicksand', 
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: isDark ? LevTheme.levDarkText : LevTheme.levTextDark,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: isDark ? LevTheme.levDarkSurface : Colors.white,
                  borderRadius: LevTheme.pillRadius,
                ),
                child: Text(
                  '60s',
                  style: TextStyle(fontFamily: 'PlusJakartaSans', 
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: activeAccent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            habit.psychologicalBasis,
            style: TextStyle(fontFamily: 'PlusJakartaSans', 
              fontSize: 12,
              height: 1.38,
              color: isDark ? LevTheme.levDarkTextMuted : LevTheme.levTextMuted,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _openHabit(habit),
              icon: const Icon(Icons.play_arrow_rounded, size: 18),
              label: const Text('Hacer 60s con Lev'),
              style: ElevatedButton.styleFrom(
                backgroundColor: isDark ? LevTheme.levMatchaNight : LevTheme.levMatcha,
                foregroundColor: isDark ? LevTheme.levDarkBg : Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 11),
                shape: RoundedRectangleBorder(
                  borderRadius: LevTheme.pillRadius,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getStatusSubtitle(LevEmotion emotion) {
    switch (emotion) {
      case LevEmotion.breathing:
        return 'Respirando contigo • Sin juicios';
      case LevEmotion.sleeping:
        return 'Descansando en paz • En silencio';
      case LevEmotion.sheltered:
        return 'Protegiéndote con su hoja';
      case LevEmotion.curious:
        return 'Curioso y atento contigo';
      case LevEmotion.joyJump:
      case LevEmotion.happy:
      case LevEmotion.celebrating:
        return 'Sintiendo tu alivio';
      case LevEmotion.sad:
        return 'Acompañándote en la tristeza';
      case LevEmotion.anxious:
        return 'Calmando juntos la tormenta';
      case LevEmotion.tired:
        return 'Descansando a tu lado';
      case LevEmotion.praying:
        return 'Orando contigo • Paz y confianza en Dios';
      case LevEmotion.peaceful:
        return 'Aquí contigo • Sin juicios';
    }
  }
}

