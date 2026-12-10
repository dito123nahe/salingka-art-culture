import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const marun = Color(0xFF8B1E1E);
  static const marunGelap = Color(0xFF5E1111);
  static const marunTerang = Color(0xFFB33232);
  static const emas = Color(0xFFC9A227);
  static const emasTerang = Color(0xFFE5C158);
  static const tersier = Color(0xFF546E7A);
  static const netral = Color(0xFF2B2B2B);
  static const krem = Color(0xFFFFF8F0);
  static const kremKartu = Color(0xFFFFFFFF);
  static const garisTerang = Color(0xFFEADFD4);

  // Warna mode gelap bernuansa hangat khas sanggar
  static const latarGelap = Color(0xFF141010);
  static const kartuGelap = Color(0xFF211A1A);
  static const permukaanGelap = Color(0xFF2B2222);
  static const garisGelap = Color(0xFF3A2D2D);
  static const teksGelap = Color(0xFFF6ECE4);
  static const subTeksGelap = Color(0xFFC5B6AC);

  static const headerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF9C2424), marun, marunGelap],
  );

  static const emasGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [emasTerang, emas],
  );

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color cardBorder(BuildContext context) =>
      isDark(context) ? garisGelap : garisTerang;

  static Color mutedText(BuildContext context) =>
      isDark(context) ? subTeksGelap : tersier;

  static Color softSurface(BuildContext context) =>
      isDark(context) ? permukaanGelap : const Color(0xFFF9EFE4);

  static TextStyle _judul(double size, FontWeight w, Color c) =>
      GoogleFonts.epilogue(fontSize: size, fontWeight: w, color: c);

  static TextStyle _isi(double size, FontWeight w, Color c) =>
      GoogleFonts.inter(fontSize: size, fontWeight: w, color: c);

  static ThemeData get light => _buildTheme(Brightness.light);

  static ThemeData get dark => _buildTheme(Brightness.dark);

  static ThemeData _buildTheme(Brightness brightness) {
    final darkMode = brightness == Brightness.dark;
    final primary = darkMode ? const Color(0xFFD94A4A) : marun;
    final secondary = darkMode ? emasTerang : emas;
    final scaffoldBg = darkMode ? latarGelap : krem;
    final cardBg = darkMode ? kartuGelap : kremKartu;
    final textPrimary = darkMode ? teksGelap : netral;
    final textMuted = darkMode ? subTeksGelap : tersier;
    final borderColor = darkMode ? garisGelap : const Color(0xFFE0D6CC);

    final scheme = ColorScheme.fromSeed(
      seedColor: marun,
      brightness: brightness,
      primary: primary,
      secondary: secondary,
      tertiary: darkMode ? const Color(0xFF8FA9B5) : tersier,
      surface: cardBg,
    );

    final textTheme = TextTheme(
      displayLarge: _judul(57, FontWeight.w700, textPrimary),
      displayMedium: _judul(45, FontWeight.w700, textPrimary),
      displaySmall: _judul(36, FontWeight.w700, textPrimary),
      headlineLarge: _judul(32, FontWeight.w700, textPrimary),
      headlineMedium: _judul(26, FontWeight.w700, textPrimary),
      headlineSmall: _judul(22, FontWeight.w700, textPrimary),
      titleLarge: _judul(20, FontWeight.w700, textPrimary),
      titleMedium: _judul(16, FontWeight.w600, textPrimary),
      titleSmall: _judul(14, FontWeight.w600, textPrimary),
      bodyLarge: _isi(16, FontWeight.w400, textPrimary),
      bodyMedium: _isi(14, FontWeight.w400, textPrimary),
      bodySmall: _isi(12, FontWeight.w400, textMuted),
      labelLarge: _isi(14, FontWeight.w600, textPrimary),
      labelMedium: _isi(12, FontWeight.w500, textMuted),
      labelSmall: _isi(11, FontWeight.w500, textMuted),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffoldBg,
      textTheme: textTheme,
      dividerColor: borderColor,
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBg,
        foregroundColor: darkMode ? teksGelap : marun,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: _judul(
          20,
          FontWeight.w700,
          darkMode ? teksGelap : marun,
        ),
      ),
      cardTheme: CardThemeData(
        color: cardBg,
        elevation: darkMode ? 0 : 0.5,
        shadowColor: marun.withValues(alpha: 0.08),
        margin: const EdgeInsets.symmetric(vertical: 5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: darkMode ? garisGelap : garisTerang),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: cardBg,
        surfaceTintColor: Colors.transparent,
        indicatorColor: darkMode
            ? marun.withValues(alpha: 0.35)
            : const Color(0xFFFFE3E3),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected
                ? (darkMode ? emasTerang : marun)
                : textMuted,
            size: 22,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return _isi(
            12,
            selected ? FontWeight.w700 : FontWeight.w500,
            selected ? (darkMode ? emasTerang : marun) : textMuted,
          );
        }),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: darkMode ? emasTerang : marun,
        unselectedLabelColor: textMuted,
        indicatorColor: darkMode ? emasTerang : marun,
        dividerColor: borderColor,
        labelStyle: _isi(14, FontWeight.w700, textPrimary),
        unselectedLabelStyle: _isi(14, FontWeight.w500, textMuted),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: darkMode ? permukaanGelap : Colors.white,
        selectedColor: darkMode
            ? marun.withValues(alpha: 0.38)
            : const Color(0xFFFFE3E3),
        side: BorderSide(color: borderColor),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        labelStyle: _isi(12, FontWeight.w600, textPrimary),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkMode ? permukaanGelap : Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: primary, width: 1.5),
        ),
        floatingLabelBehavior: FloatingLabelBehavior.auto,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: marun,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: marun,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: marun,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scaffoldBg,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
    );
  }
}
