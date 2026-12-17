import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Sistema de diseño visual oficial de "Lev" (Cozy Botanical & Warm Pastels).
class LevTheme {
  // Paleta oficial obligatoria
  static const Color levMatcha = Color(0xFF7A9A60); // Acento principal y acciones saludables
  static const Color levMatchaDark = Color(0xFF587B4C); // Contraste y hover activo
  static const Color levMatchaLight = Color(0xFFEAF2E8); // Fondo secundario y contenedores suaves
  static const Color levCream = Color(0xFFFAF8F5); // Fondo principal de la app
  static const Color levPeach = Color(0xFFF4A28C); // Afecto, calidez y apoyo emocional
  static const Color levPeachDark = Color(0xFFE76F51); // Acento cálido intenso
  static const Color levSky = Color(0xFFD0E8F2); // Módulos cognitivos y calma
  static const Color levLavanda = Color(0xFFE2D9F3); // Diario TCC e introspección
  static const Color levTextDark = Color(0xFF23332B); // Tinta bosque cálida (nunca negro ni gris frío)
  static const Color levTextMuted = Color(0xFF5D7066); // Gris salvia cálido para subtítulos y metadatos
  static const Color levCardWhite = Color(0xD9FFFFFF); // Blanco 85% opacidad para glassmorphism
  static const Color levPaper = Color(0xFFFCFBF6); // Papel cálido oficial Storybook 3D
  static const Color levPaperBorder = Color(0xFFB7CEAE); // Borde salvia firme oficial
  static const Color levLedge = Color(0xFFC0D3BA); // Relieve sólido 3D inferior
  static const Color levBorder = Color(0xFFC0D3BA); // Borde orgánico cálido unificado en toda la app

  // Paleta oficial nocturna (Circadiana / Dark Mode)
  static const Color levDarkBg = Color(0xFF0E1714); // Verde bosque profundo / obsidiana botánica
  static const Color levDarkSurface = Color(0xFF162420); // Tarjetas y superficies nocturnas
  static const Color levDarkSurfaceVariant = Color(0xFF1E302B); // Tarjetas secundarias nocturnas
  static const Color levDarkBorder = Color(0xFF263D36); // Borde tenue nocturno
  static const Color levDarkText = Color(0xFFF0F4F2); // Texto luminescente suave
  static const Color levDarkTextMuted = Color(0xFFA0B5AC); // Texto secundario menta tenue
  static const Color levMatchaNight = Color(0xFF80E2BF); // Acento matcha luminoso
  static const Color levPeachNight = Color(0xFFFFAB91); // Acento cálido suave
  static const Color levSkyNight = Color(0xFF80CBC4); // Calma nocturna

  // Sombras táctiles 3D "Storybook Botanical" (contraste limpio y definido)
  static List<BoxShadow> get tactileShadow => const [
        BoxShadow(
          color: Color(0xFFC0D3BA),
          blurRadius: 0,
          offset: Offset(0, 3.5),
        ),
        BoxShadow(
          color: Color(0x0F23332B),
          blurRadius: 10,
          offset: Offset(0, 7),
        ),
      ];

  static List<BoxShadow> get darkTactileShadow => const [
        BoxShadow(
          color: Color(0xFF0A120F),
          blurRadius: 0,
          offset: Offset(0, 4),
        ),
        BoxShadow(
          color: Color(0x33000000),
          blurRadius: 14,
          offset: Offset(0, 8),
        ),
      ];

  static List<BoxShadow> tactileColorShadow(Color ledgeColor) => [
        BoxShadow(
          color: ledgeColor,
          blurRadius: 0,
          offset: const Offset(0, 4),
        ),
        BoxShadow(
          color: ledgeColor.withValues(alpha: 0.22),
          blurRadius: 12,
          offset: const Offset(0, 7),
        ),
      ];

  // Sombras táctiles unificadas en toda la app (relieve sólido Storybook 3D + halo suave)
  static List<BoxShadow> get softShadow => tactileShadow;

  static List<BoxShadow> get darkSoftShadow => darkTactileShadow;

  /// Decoración estándar Storybook 3D para tarjetas y paneles en cualquier pantalla.
  static BoxDecoration storybookCard(
    bool isDark, {
    Color? color,
    Color? borderColor,
    Color? ledgeColor,
    double radius = 18,
    double borderWidth = 1.8,
  }) {
    final bg = color ?? (isDark ? levDarkSurface : levPaper);
    final border = borderColor ?? (isDark ? levDarkBorder : levPaperBorder);
    final shadows = ledgeColor != null
        ? tactileColorShadow(ledgeColor)
        : (isDark ? darkTactileShadow : tactileShadow);
    return BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: border, width: borderWidth),
      boxShadow: shadows,
    );
  }

  /// Decoración estándar Storybook 3D para botones/pastillas squircle.
  static BoxDecoration storybookPill(
    bool isDark, {
    Color? color,
    Color? borderColor,
    Color? ledgeColor,
    double radius = 14,
  }) {
    return storybookCard(
      isDark,
      color: color,
      borderColor: borderColor,
      ledgeColor: ledgeColor,
      radius: radius,
      borderWidth: 1.8,
    );
  }

  /// Fondo ambiental sutil compartido (cielo cálido → pradera pastel) para pantallas inmersivas.
  static LinearGradient storybookBackdrop(bool isDark) {
    if (isDark) {
      return const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF0E1714), Color(0xFF13221D), Color(0xFF162922)],
        stops: [0.0, 0.58, 1.0],
      );
    }
    return const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFFFFFCF3), Color(0xFFF7F4E8), Color(0xFFEAF2E7)],
      stops: [0.0, 0.62, 1.0],
    );
  }

  static List<BoxShadow> get glowShadow => [
        BoxShadow(
          color: levMatcha.withValues(alpha: 0.25),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ];

  static List<BoxShadow> get peachGlowShadow => [
        BoxShadow(
          color: levPeach.withValues(alpha: 0.3),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ];

  // Geometría estándar (squircle definido: más cuadrado y arquitectónico)
  static final BorderRadius cardRadius = BorderRadius.circular(18);
  static final BorderRadius squareRadius = BorderRadius.circular(18);
  static final BorderRadius sheetRadius = BorderRadius.circular(24);
  static final BorderRadius pillRadius = BorderRadius.circular(14);

  /// Paleta pastel botánica suave y coherente con el Cozy Botanical System de Lev
  static Color getEmotionBgColor(String category) {
    if (category.contains('Doomscrolling')) return levMatchaLight;
    if (category.contains('Ansiedad')) return const Color(0xFFE7F3F7); // Tinte suave de levSky
    if (category.contains('Tristeza')) return const Color(0xFFFCF0EB); // Tinte suave de levPeach
    if (category.contains('Frustración')) return const Color(0xFFFAF3E6); // Crema cálida botánica
    if (category.contains('Insomnio')) return const Color(0xFFF0EBF8); // Tinte suave de levLavanda
    if (category.contains('Culpa')) return const Color(0xFFF7EEF5); // Rosa lavanda suave
    if (category.contains('Bloqueo')) return const Color(0xFFEDF4E8); // Matcha claro orgánico
    if (category.contains('Oración') || category.contains('Fe')) return const Color(0xFFFAF6E8); // Luz cálida suave
    return levMatchaLight;
  }

  static Color getEmotionAccentColor(String category) {
    if (category.contains('Doomscrolling')) return levMatchaDark;
    if (category.contains('Ansiedad')) return const Color(0xFF4D7F8E); // Azul botánico suave (derivado de levSky)
    if (category.contains('Tristeza')) return const Color(0xFFC87963); // Terracota suave (derivado de levPeach)
    if (category.contains('Frustración')) return const Color(0xFF9F7A46); // Ocre cálido suave
    if (category.contains('Insomnio')) return const Color(0xFF6B5D8A); // Lavanda profundo suave
    if (category.contains('Culpa')) return const Color(0xFF8A5E7A); // Malva botánico suave
    if (category.contains('Bloqueo')) return levMatchaDark;
    if (category.contains('Oración') || category.contains('Fe')) return const Color(0xFF9E8242); // Dorado botánico suave
    return levMatchaDark;
  }

  // Tema global de la aplicación (fuentes locales Quicksand + PlusJakartaSans 100% offline)
  static ThemeData get lightTheme {
    const textTheme = TextTheme(
      displayLarge: TextStyle(
        fontFamily: 'Quicksand',
        fontSize: 32,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        height: 1.18,
        color: levTextDark,
      ),
      displayMedium: TextStyle(
        fontFamily: 'Quicksand',
        fontSize: 26,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
        height: 1.20,
        color: levTextDark,
      ),
      displaySmall: TextStyle(
        fontFamily: 'Quicksand',
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        height: 1.24,
        color: levTextDark,
      ),
      headlineMedium: TextStyle(
        fontFamily: 'Quicksand',
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        height: 1.28,
        color: levTextDark,
      ),
      titleLarge: TextStyle(
        fontFamily: 'Quicksand',
        fontSize: 18,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.1,
        height: 1.30,
        color: levTextDark,
      ),
      titleMedium: TextStyle(
        fontFamily: 'PlusJakartaSans',
        fontSize: 15.5,
        fontWeight: FontWeight.w600,
        height: 1.38,
        color: levTextDark,
      ),
      bodyLarge: TextStyle(
        fontFamily: 'PlusJakartaSans',
        fontSize: 15,
        fontWeight: FontWeight.w500,
        color: levTextDark,
        height: 1.48,
      ),
      bodyMedium: TextStyle(
        fontFamily: 'PlusJakartaSans',
        fontSize: 13.8,
        fontWeight: FontWeight.w400,
        color: levTextDark,
        height: 1.44,
      ),
      labelLarge: TextStyle(
        fontFamily: 'Quicksand',
        fontSize: 14.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.15,
        color: levTextDark,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: 'PlusJakartaSans',
      scaffoldBackgroundColor: levCream,
      colorScheme: const ColorScheme(
        brightness: Brightness.light,
        primary: levMatcha,
        onPrimary: Colors.white,
        secondary: levPeach,
        onSecondary: Colors.white,
        tertiary: levSky,
        onTertiary: levTextDark,
        error: levPeachDark,
        onError: Colors.white,
        surface: levCream,
        onSurface: levTextDark,
      ),
      textTheme: textTheme,
      cardTheme: CardThemeData(
        color: const Color(0xFFFFFDF9),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: cardRadius,
          side: const BorderSide(color: Color(0xFFC0D3BA), width: 1.8),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: const Color(0xFFFFFDF8),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: Color(0xFFB8CEB0), width: 2.0),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Color(0xFFFFFDF8),
        surfaceTintColor: Colors.transparent,
        showDragHandle: false,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          side: BorderSide(color: Color(0xFFB8CEB0), width: 2.0),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: 'Quicksand',
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
          color: levTextDark,
        ),
        iconTheme: IconThemeData(color: levTextDark),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: levMatcha,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(0, 50),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          textStyle: const TextStyle(
            fontFamily: 'Quicksand',
            fontSize: 15.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.2,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: levMatchaDark,
          backgroundColor: const Color(0xFFFFFDF9),
          side: BorderSide(color: levMatcha.withValues(alpha: 0.55), width: 1.6),
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          textStyle: const TextStyle(
            fontFamily: 'Quicksand',
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.15,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: levMatchaDark,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(
            fontFamily: 'Quicksand',
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: levPaper,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: levPaperBorder, width: 1.8),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: levPaperBorder, width: 1.8),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: levMatchaDark, width: 2.0),
        ),
        hintStyle: const TextStyle(
          fontFamily: 'PlusJakartaSans',
          color: levTextMuted,
          fontSize: 14,
        ),
      ),
    );
  }

  /// Tema oscuro oficial de "Lev" (Zen Botánico Nocturno / Circadiano)
  static ThemeData get darkTheme {
    const textTheme = TextTheme(
      displayLarge: TextStyle(
        fontFamily: 'Quicksand',
        fontSize: 32,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        height: 1.18,
        color: levDarkText,
      ),
      displayMedium: TextStyle(
        fontFamily: 'Quicksand',
        fontSize: 26,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
        height: 1.20,
        color: levDarkText,
      ),
      displaySmall: TextStyle(
        fontFamily: 'Quicksand',
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        height: 1.24,
        color: levDarkText,
      ),
      headlineMedium: TextStyle(
        fontFamily: 'Quicksand',
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        height: 1.28,
        color: levDarkText,
      ),
      titleLarge: TextStyle(
        fontFamily: 'Quicksand',
        fontSize: 18,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.1,
        height: 1.30,
        color: levDarkText,
      ),
      titleMedium: TextStyle(
        fontFamily: 'PlusJakartaSans',
        fontSize: 15.5,
        fontWeight: FontWeight.w600,
        height: 1.38,
        color: levDarkText,
      ),
      bodyLarge: TextStyle(
        fontFamily: 'PlusJakartaSans',
        fontSize: 15,
        fontWeight: FontWeight.w500,
        color: levDarkText,
        height: 1.48,
      ),
      bodyMedium: TextStyle(
        fontFamily: 'PlusJakartaSans',
        fontSize: 13.8,
        fontWeight: FontWeight.w400,
        color: levDarkTextMuted,
        height: 1.44,
      ),
      labelLarge: TextStyle(
        fontFamily: 'Quicksand',
        fontSize: 14.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.15,
        color: levDarkText,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: 'PlusJakartaSans',
      brightness: Brightness.dark,
      scaffoldBackgroundColor: levDarkBg,
      colorScheme: const ColorScheme(
        brightness: Brightness.dark,
        primary: levMatchaNight,
        onPrimary: levDarkBg,
        secondary: levPeachNight,
        onSecondary: levDarkBg,
        tertiary: levSkyNight,
        onTertiary: levDarkBg,
        error: levPeachDark,
        onError: Colors.white,
        surface: levDarkSurface,
        onSurface: levDarkText,
      ),
      textTheme: textTheme,
      cardTheme: CardThemeData(
        color: levDarkSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: cardRadius,
          side: const BorderSide(color: levDarkBorder, width: 1.2),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: levDarkSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          side: BorderSide(color: levMatchaNight.withValues(alpha: 0.28), width: 1.8),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: levDarkSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: levMatchaNight.withValues(alpha: 0.30), width: 1.8),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(fontFamily: 'Quicksand', 
          fontSize: 21,
          fontWeight: FontWeight.w700,
          color: levDarkText,
        ),
        iconTheme: IconThemeData(color: levDarkText),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: levMatchaNight,
          foregroundColor: levDarkBg,
          elevation: 0,
          minimumSize: const Size(0, 50),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          textStyle: const TextStyle(fontFamily: 'Quicksand', 
            fontSize: 15.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.2,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: levMatchaNight,
          side: BorderSide(color: levMatchaNight.withValues(alpha: 0.65), width: 1.6),
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          textStyle: const TextStyle(fontFamily: 'Quicksand', 
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.15,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: levMatchaNight,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: TextStyle(fontFamily: 'Quicksand', 
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: levDarkSurfaceVariant,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: levDarkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: levDarkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: levMatchaNight, width: 1.8),
        ),
        hintStyle: TextStyle(fontFamily: 'PlusJakartaSans', 
          color: levDarkTextMuted,
          fontSize: 14,
        ),
      ),
    );
  }

  /// Configuración de fuentes defensiva offline para que la app nunca dependa de internet
  static void configureOfflineFonts() {
    GoogleFonts.config.allowRuntimeFetching = false;
  }
}

