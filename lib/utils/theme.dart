import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // ─── Brand Colors ───────────────────────────────────────────
  static const Color primary     = Color(0xFF6366F1); // Indigo
  static const Color primaryDark = Color(0xFF4F46E5);
  static const Color secondary   = Color(0xFF3B82F6); // Blue
  static const Color accent      = Color(0xFF10B981); // Green
  static const Color warning     = Color(0xFFF59E0B); // Amber
  static const Color error       = Color(0xFFEF4444); // Red

  // Legacy aliases (keep backward compat)
  static const Color primaryColor   = primary;
  static const Color secondaryColor = secondary;
  static const Color accentColor    = accent;
  static const Color errorColor     = error;
  static const Color warningColor   = warning;

  // ─── Dark Background ────────────────────────────────────────
  static const Color bg100 = Color(0xFF0F0F1A); // darkest
  static const Color bg200 = Color(0xFF161625);
  static const Color bg300 = Color(0xFF1E1E30);
  static const Color bg400 = Color(0xFF26263C);
  static const Color bg500 = Color(0xFF2E2E48);

  // ─── Gradients ──────────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const LinearGradient greenGradient = LinearGradient(
    colors: [Color(0xFF10B981), Color(0xFF059669)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const LinearGradient redGradient = LinearGradient(
    colors: [Color(0xFFEF4444), Color(0xFFDC2626)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const LinearGradient amberGradient = LinearGradient(
    colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const LinearGradient bgGradient = LinearGradient(
    colors: [Color(0xFF0F0F1A), Color(0xFF1A1A2E)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // ─── Card decoration ────────────────────────────────────────
  static BoxDecoration get glassCard => BoxDecoration(
        color: bg300.withOpacity(0.8),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.07), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      );

  static BoxDecoration glassCardColored(Color color) => BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.15), color.withOpacity(0.05)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.25), width: 1),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.15),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      );

  // ─── Themes ─────────────────────────────────────────────────
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bg100,

      colorScheme: const ColorScheme.dark(
        primary: primary,
        secondary: secondary,
        surface: bg200,
        error: error,
        onPrimary: Colors.white,
        onSurface: Colors.white,
      ),

      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        titleTextStyle: GoogleFonts.cairo(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),

      cardTheme: CardThemeData(
        elevation: 0,
        color: bg300,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: Colors.white.withOpacity(0.06), width: 1),
        ),
        shadowColor: Colors.black54,
      ),

      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: 8,
        shape: StadiumBorder(),
      ),

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: bg200,
        indicatorColor: primary.withOpacity(0.2),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: primary, size: 26);
          }
          return IconThemeData(color: Colors.white.withOpacity(0.5), size: 24);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return GoogleFonts.cairo(
              color: primary,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            );
          }
          return GoogleFonts.cairo(
            color: Colors.white.withOpacity(0.5),
            fontSize: 11,
          );
        }),
        elevation: 0,
        height: 68,
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: bg400,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.08), width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: error, width: 1),
        ),
        labelStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
        hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        prefixIconColor: Colors.white.withOpacity(0.5),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primary,
          textStyle: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: bg300,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        titleTextStyle: GoogleFonts.cairo(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: bg400,
        contentTextStyle: GoogleFonts.cairo(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        behavior: SnackBarBehavior.floating,
      ),

      textTheme: GoogleFonts.cairoTextTheme(ThemeData.dark().textTheme).copyWith(
        displayLarge:  GoogleFonts.cairo(fontSize: 32, fontWeight: FontWeight.bold,  color: Colors.white),
        displayMedium: GoogleFonts.cairo(fontSize: 28, fontWeight: FontWeight.bold,  color: Colors.white),
        displaySmall:  GoogleFonts.cairo(fontSize: 24, fontWeight: FontWeight.bold,  color: Colors.white),
        headlineLarge: GoogleFonts.cairo(fontSize: 22, fontWeight: FontWeight.bold,  color: Colors.white),
        headlineMedium:GoogleFonts.cairo(fontSize: 20, fontWeight: FontWeight.w600,  color: Colors.white),
        headlineSmall: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.w600,  color: Colors.white),
        titleLarge:    GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.w600,  color: Colors.white),
        titleMedium:   GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w500,  color: Colors.white70),
        titleSmall:    GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.w500,  color: Colors.white60),
        bodyLarge:     GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.normal,color: Colors.white),
        bodyMedium:    GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.normal,color: Colors.white70),
        bodySmall:     GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.normal,color: Colors.white60),
      ),
    );
  }

  // Keep light theme for backward compat (now just returns dark)
  static ThemeData get lightTheme => darkTheme;
}
