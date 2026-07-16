import 'package:flutter/material.dart';

/// AppColors contains raw color definitions matching a curated slate-based palette.
class AppColors {
  AppColors._();

  // Neutral Colors (Slate Palette)
  static const Color slate50 = Color(0xFFF8FAFC);
  static const Color slate100 = Color(0xFFF1F5F9);
  static const Color slate200 = Color(0xFFE2E8F0);
  static const Color slate300 = Color(0xFFCBD5E1);
  static const Color slate400 = Color(0xFF94A3B8);
  static const Color slate500 = Color(0xFF64748B);
  static const Color slate600 = Color(0xFF475569);
  static const Color slate700 = Color(0xFF334155);
  static const Color slate800 = Color(0xFF1E293B);
  static const Color slate900 = Color(0xFF0F172A);
  static const Color slate950 = Color(0xFF090D16); // Extra deep dark slate for premium dark mode background

  // Brand Accents
  static const Color indigoLight = Color(0xFF6366F1);      // Light mode Primary
  static const Color indigoLightDark = Color(0xFF4F46E5);  // Light mode Primary focus
  static const Color violetDark = Color(0xFF8B5CF6);       // Dark mode Primary
  static const Color violetDarkLight = Color(0xFFA78BFA);  // Dark mode Accent

  // Semantic Status Colors
  static const Color success = Color(0xFF10B981);
  static const Color error = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);
}

/// BubbleColors is a custom `ThemeExtension` that holds chat-specific message bubble background and text colors.
/// This allows clean access via `Theme.of(context).extension<BubbleColors>()` in the UI widgets.
class BubbleColors extends ThemeExtension<BubbleColors> {
  final Color? userBubbleBg;
  final Color? userBubbleText;
  final Color? aiBubbleBg;
  final Color? aiBubbleText;

  const BubbleColors({
    required this.userBubbleBg,
    required this.userBubbleText,
    required this.aiBubbleBg,
    required this.aiBubbleText,
  });

  @override
  BubbleColors copyWith({
    Color? userBubbleBg,
    Color? userBubbleText,
    Color? aiBubbleBg,
    Color? aiBubbleText,
  }) {
    return BubbleColors(
      userBubbleBg: userBubbleBg ?? this.userBubbleBg,
      userBubbleText: userBubbleText ?? this.userBubbleText,
      aiBubbleBg: aiBubbleBg ?? this.aiBubbleBg,
      aiBubbleText: aiBubbleText ?? this.aiBubbleText,
    );
  }

  @override
  BubbleColors lerp(ThemeExtension<BubbleColors>? other, double t) {
    if (other is! BubbleColors) {
      return this;
    }
    return BubbleColors(
      userBubbleBg: Color.lerp(userBubbleBg, other.userBubbleBg, t),
      userBubbleText: Color.lerp(userBubbleText, other.userBubbleText, t),
      aiBubbleBg: Color.lerp(aiBubbleBg, other.aiBubbleBg, t),
      aiBubbleText: Color.lerp(aiBubbleText, other.aiBubbleText, t),
    );
  }
}

/// AppTheme exposes premium Light and Dark ThemeData configurations.
class AppTheme {
  AppTheme._();

  /// Helper to create consistent and premium Typography
  static TextTheme _buildTextTheme(Color baseColor) {
    return TextTheme(
      // Headline styles
      headlineLarge: TextStyle(
        fontSize: 28.0,
        fontWeight: FontWeight.bold,
        letterSpacing: -0.5,
        color: baseColor,
        height: 1.25,
      ),
      headlineMedium: TextStyle(
        fontSize: 22.0,
        fontWeight: FontWeight.bold,
        letterSpacing: -0.2,
        color: baseColor,
        height: 1.3,
      ),
      headlineSmall: TextStyle(
        fontSize: 18.0,
        fontWeight: FontWeight.w600,
        color: baseColor,
        height: 1.3,
      ),
      // Body styles
      bodyLarge: TextStyle(
        fontSize: 16.0,
        fontWeight: FontWeight.normal,
        color: baseColor.withValues(alpha: 0.95),
        height: 1.5,
      ),
      bodyMedium: TextStyle(
        fontSize: 14.0,
        fontWeight: FontWeight.normal,
        color: baseColor.withValues(alpha: 0.85),
        height: 1.5,
      ),
      bodySmall: TextStyle(
        fontSize: 12.0,
        fontWeight: FontWeight.normal,
        color: baseColor.withValues(alpha: 0.7),
        height: 1.4,
      ),
      // Label styles
      labelLarge: TextStyle(
        fontSize: 14.0,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
        color: baseColor,
      ),
      labelMedium: TextStyle(
        fontSize: 12.0,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.2,
        color: baseColor.withValues(alpha: 0.8),
      ),
      labelSmall: TextStyle(
        fontSize: 10.0,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.3,
        color: baseColor.withValues(alpha: 0.6),
      ),
    );
  }

  /// Light theme definition
  static ThemeData get light {
    final colorScheme = ColorScheme.light(
      primary: AppColors.indigoLightDark,
      onPrimary: Colors.white,
      secondary: AppColors.violetDark,
      onSecondary: Colors.white,
      surface: Colors.white,
      onSurface: AppColors.slate900,
      error: AppColors.error,
      onError: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.slate50,
      textTheme: _buildTextTheme(AppColors.slate900),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: AppColors.slate800),
        titleTextStyle: TextStyle(
          fontSize: 18.0,
          fontWeight: FontWeight.bold,
          color: AppColors.slate900,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.indigoLightDark,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.slate200, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.slate200, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.indigoLightDark, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.error, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.error, width: 2),
        ),
        labelStyle: const TextStyle(color: AppColors.slate500),
        hintStyle: const TextStyle(color: AppColors.slate400),
      ),
      extensions: const <ThemeExtension<dynamic>>[
        BubbleColors(
          userBubbleBg: AppColors.indigoLightDark,
          userBubbleText: Colors.white,
          aiBubbleBg: AppColors.slate100,
          aiBubbleText: AppColors.slate800,
        ),
      ],
    );
  }

  /// Dark theme definition
  static ThemeData get dark {
    final colorScheme = ColorScheme.dark(
      primary: AppColors.violetDark,
      onPrimary: Colors.white,
      secondary: AppColors.indigoLight,
      onSecondary: Colors.white,
      surface: AppColors.slate900,
      onSurface: AppColors.slate100,
      error: AppColors.error,
      onError: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.slate950,
      textTheme: _buildTextTheme(AppColors.slate100),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: AppColors.slate200),
        titleTextStyle: TextStyle(
          fontSize: 18.0,
          fontWeight: FontWeight.bold,
          color: AppColors.slate100,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.violetDark,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.slate900,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.slate800, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.slate800, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.violetDark, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.error, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.error, width: 2),
        ),
        labelStyle: const TextStyle(color: AppColors.slate400),
        hintStyle: const TextStyle(color: AppColors.slate500),
      ),
      extensions: const <ThemeExtension<dynamic>>[
        BubbleColors(
          userBubbleBg: AppColors.violetDark,
          userBubbleText: Colors.white,
          aiBubbleBg: AppColors.slate800,
          aiBubbleText: AppColors.slate100,
        ),
      ],
    );
  }
}
