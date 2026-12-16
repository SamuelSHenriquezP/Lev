import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:lev/core/theme/lev_theme.dart';
import 'package:lev/core/utils/haptics_helper.dart';

/// Primitivas de movimiento y superficies orgánicas de Lev (Cozy Botanical System).
/// Centraliza micro-interacciones táctiles, entradas escalonadas, glassmorphism
/// y transiciones de ruta suaves para mantener coherencia en toda la app.

/// Contenedor táctil con rebote elástico suave (spring scale-down/release) y háptica opcional.
class LevBounceTap extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double pressedScale;
  final bool enableHaptics;
  final bool useSelectionHaptic;
  final HitTestBehavior behavior;

  const LevBounceTap({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.pressedScale = 0.955,
    this.enableHaptics = true,
    this.useSelectionHaptic = false,
    this.behavior = HitTestBehavior.opaque,
  });

  @override
  State<LevBounceTap> createState() => _LevBounceTapState();
}

class _LevBounceTapState extends State<LevBounceTap> {
  bool _isPressed = false;

  void _handleTapDown(TapDownDetails _) {
    if (widget.onTap == null && widget.onLongPress == null) return;
    setState(() => _isPressed = true);
  }

  void _handleTapUp(TapUpDetails _) {
    if (_isPressed) setState(() => _isPressed = false);
  }

  void _handleTapCancel() {
    if (_isPressed) setState(() => _isPressed = false);
  }

  void _handleTap() {
    if (widget.onTap == null) return;
    if (widget.enableHaptics) {
      if (widget.useSelectionHaptic) {
        HapticsHelper.selection();
      } else {
        HapticsHelper.light();
      }
    }
    widget.onTap!();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: widget.behavior,
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      onTap: widget.onTap != null ? _handleTap : null,
      onLongPress: widget.onLongPress,
      child: AnimatedSlide(
        offset: _isPressed ? const Offset(0, 0.04) : Offset.zero,
        duration: Duration(milliseconds: _isPressed ? 90 : 220),
        curve: Curves.easeOutCubic,
        child: AnimatedScale(
          scale: _isPressed ? widget.pressedScale : 1.0,
          duration: Duration(milliseconds: _isPressed ? 90 : 260),
          curve: _isPressed ? Curves.easeOutCubic : Curves.easeOutBack,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Superficie con efecto glassmorphism botánico suave (BackdropFilter + borde orgánico).
class LevGlassSurface extends StatelessWidget {
  final Widget child;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? padding;
  final Color? color;
  final Color? borderColor;
  final double borderWidth;
  final double blurSigma;
  final List<BoxShadow>? boxShadow;
  final BoxConstraints? constraints;

  const LevGlassSurface({
    super.key,
    required this.child,
    this.borderRadius,
    this.padding,
    this.color,
    this.borderColor,
    this.borderWidth = 1.0,
    this.blurSigma = 12.0,
    this.boxShadow,
    this.constraints,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = borderRadius ?? LevTheme.cardRadius;
    final bgColor = color ??
        (isDark
            ? LevTheme.levDarkSurface.withValues(alpha: 0.84)
            : Colors.white.withValues(alpha: 0.86));
    final bColor = borderColor ??
        (isDark
            ? LevTheme.levDarkBorder.withValues(alpha: 0.85)
            : Colors.white.withValues(alpha: 0.72));

    return Container(
      constraints: constraints,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: boxShadow ?? (isDark ? LevTheme.darkSoftShadow : LevTheme.softShadow),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: radius,
              border: Border.all(color: bColor, width: borderWidth),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Animación de entrada orgánica (fade + micro-desplazamiento vertical) con retardo escalonado.
class LevStaggeredEntrance extends StatefulWidget {
  final Widget child;
  final int index;
  final Duration baseDelay;
  final Duration duration;
  final double offsetY;

  const LevStaggeredEntrance({
    super.key,
    required this.child,
    this.index = 0,
    this.baseDelay = const Duration(milliseconds: 45),
    this.duration = const Duration(milliseconds: 420),
    this.offsetY = 16.0,
  });

  @override
  State<LevStaggeredEntrance> createState() => _LevStaggeredEntranceState();
}

class _LevStaggeredEntranceState extends State<LevStaggeredEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    final curved = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    _opacity = Tween<double>(begin: 0.0, end: 1.0).animate(curved);
    _slide = Tween<Offset>(
      begin: Offset(0, widget.offsetY),
      end: Offset.zero,
    ).animate(curved);
    _scale = Tween<double>(begin: 0.97, end: 1.0).animate(curved);

    final delayMs = (widget.index.clamp(0, 10)) * widget.baseDelay.inMilliseconds;
    if (delayMs == 0) {
      _controller.forward();
    } else {
      Future.delayed(Duration(milliseconds: delayMs), () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Opacity(
          opacity: _opacity.value,
          child: Transform.translate(
            offset: _slide.value,
            child: Transform.scale(
              scale: _scale.value,
              child: child,
            ),
          ),
        );
      },
      child: widget.child,
    );
  }
}

/// Transición de ruta cálida y orgánica (fade + ligera elevación vertical).
class LevPageRoute<T> extends PageRouteBuilder<T> {
  final WidgetBuilder builder;

  LevPageRoute({required this.builder})
      : super(
          transitionDuration: const Duration(milliseconds: 340),
          reverseTransitionDuration: const Duration(milliseconds: 280),
          pageBuilder: (context, animation, secondaryAnimation) => builder(context),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
              reverseCurve: Curves.easeInCubic,
            );
            return FadeTransition(
              opacity: Tween<double>(begin: 0.0, end: 1.0).animate(curved),
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.045),
                  end: Offset.zero,
                ).animate(curved),
                child: child,
              ),
            );
          },
        );
}

/// Contador numérico animado con transición vertical suave (ideal para Gotas de Cuidado).
class LevAnimatedNumber extends StatelessWidget {
  final int value;
  final TextStyle style;

  const LevAnimatedNumber({
    super.key,
    required this.value,
    required this.style,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      switchInCurve: Curves.easeOutBack,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.35),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      child: Text(
        '$value',
        key: ValueKey<int>(value),
        style: style,
      ),
    );
  }
}
