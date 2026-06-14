import 'package:flutter/material.dart';

class AppTheme {
  // ==========================================
  // 1. ӨНГӨНИЙ ПАЛИТР (Dark & Light)
  // ==========================================
  
  // Dark Mode Өнгөнүүд
  static const Color darkBg = Color(0xFF08080A);
  static const Color darkCard = Color(0xFF121216);
  static const Color darkUserBubble = Color(0xFF1E102F);

  // Light Mode Өнгөнүүд
  static const Color lightBg = Color(0xFFF8F9FA);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightUserBubble = Color(0xFFF3E8FF);

  // Дундын өнгөнүүд
  static const Color accentColor = Color(0xFF9D4EDD);
  static const Color accentLightColor = Color(0xFFC77DFF);

  // ==========================================
  // 2. БОРДЕР БОЛОН ХЭЛБЭРҮҮД
  // ==========================================
  static final BorderRadius elementRadius = BorderRadius.circular(16);
  static final BorderRadius bubbleRadius = BorderRadius.circular(20);
  static final BorderRadius inputRadius = BorderRadius.circular(30);

  // ==========================================
  // 3. ТЕКСТИЙН СТИЛИҮД (Уян хатан бүтэц)
  // ==========================================
  static TextStyle getDisplayLarge(bool isDark) => TextStyle(
    fontSize: 26,
    fontWeight: FontWeight.w700,
    color: isDark ? Colors.white : Colors.black87,
    letterSpacing: -0.5,
  );

  static TextStyle getHeadingMedium(bool isDark) => TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: isDark ? Colors.white : Colors.black87,
  );

  static TextStyle getBodyStyle(bool isDark) => TextStyle(
    color: isDark ? Colors.white70 : Colors.black87,
    fontSize: 15,
    height: 1.5,
    fontWeight: FontWeight.w300,
  );

  static TextStyle getHintStyle(bool isDark) => TextStyle(
    color: isDark ? Colors.white38 : Colors.black38,
    fontWeight: FontWeight.w300,
    fontSize: 14,
  );

  // ==========================================
  // 4. ТӨЛӨВӨӨС ХАМААРАХ ЧИМЭГЛЭЛҮҮД
  // ==========================================
  static BoxDecoration getInputDecoration(bool isDark) => BoxDecoration(
    color: isDark ? darkCard : lightCard,
    borderRadius: inputRadius,
    border: Border.all(
      color: isDark ? Colors.white.withValues(alpha: 0.04) : Colors.black.withValues(alpha: 0.05),
      width: 1.5,
    ),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: isDark ? 0.4 : 0.05),
        blurRadius: 12,
        offset: const Offset(0, 4),
      )
    ],
  );

  static BoxDecoration getCardDecoration(bool isDark) => BoxDecoration(
    color: isDark ? darkCard : lightCard,
    borderRadius: elementRadius,
    border: Border.all(
      color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.03),
      width: 1,
    ),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.03),
        blurRadius: 10,
        offset: const Offset(0, 4),
      )
    ],
  );

  // ==========================================
  // 5. ҮНДСЭН THEME DATA (Глобал тохиргоо)
  // ==========================================
  
  // 🌙 DARK THEME
  static ThemeData get darkTheme {
    return ThemeData.dark().copyWith(
      scaffoldBackgroundColor: darkBg,
      primaryColor: accentColor,
      appBarTheme: const AppBarTheme(
        backgroundColor: darkBg,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: Colors.white),
        titleTextStyle: TextStyle(color: Colors.white, fontWeight: FontWeight.w400, fontSize: 19, letterSpacing: 1.2),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: darkCard,
        selectedItemColor: accentColor,
        unselectedItemColor: Colors.white30,
      ),
    );
  }

  // ☀️ LIGHT THEME
  static ThemeData get lightTheme {
    return ThemeData.light().copyWith(
      scaffoldBackgroundColor: lightBg,
      primaryColor: accentColor,
      appBarTheme: const AppBarTheme(
        backgroundColor: lightBg,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: Colors.black),
        titleTextStyle: TextStyle(color: Colors.black, fontWeight: FontWeight.w500, fontSize: 19, letterSpacing: 1.2),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: lightCard,
        selectedItemColor: accentColor,
        unselectedItemColor: Colors.black26,
      ),
    );
  }
}