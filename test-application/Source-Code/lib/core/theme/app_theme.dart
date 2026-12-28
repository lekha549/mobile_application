import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';
import 'app_spacing.dart';

class AppTheme {
  AppTheme._();

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;

    final Color scaffoldBg =
        isDark ? AppColors.scaffoldDark : AppColors.scaffoldLight;
    final Color cardBg = isDark ? AppColors.cardDark : AppColors.cardLight;
    final Color borderColor =
        isDark ? AppColors.borderDark : AppColors.borderLight;
    final Color primaryText =
        isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final Color mutedText =
        isDark ? AppColors.textMutedDark : AppColors.textMutedLight;

    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: AppColors.seed,
      brightness: brightness,
      primary: isDark ? AppColors.primaryDark : AppColors.primaryLight,
      onPrimary: isDark ? AppColors.scaffoldDark : const Color(0xFFFFFBF6),
      primaryContainer:
          isDark ? AppColors.sandalSoftDark : AppColors.sandalSoftLight,
      onPrimaryContainer:
          isDark ? AppColors.textPrimaryDark : AppColors.primaryLight,
      secondary: isDark ? AppColors.caramel : AppColors.bronze,
      onSecondary: isDark ? AppColors.scaffoldDark : const Color(0xFFFFFBF6),
      secondaryContainer:
          isDark ? AppColors.surfaceTintDark : AppColors.surfaceTintLight,
      onSecondaryContainer: primaryText,
      surface: cardBg,
      onSurface: primaryText,
      onSurfaceVariant: mutedText,
      outlineVariant: borderColor,
      error: isDark ? const Color(0xFFF28B82) : AppColors.danger,
      errorContainer: isDark
          ? AppColors.dangerContainerDark
          : AppColors.dangerContainerLight,
    );

    final TextTheme rawBase = ThemeData(
      useMaterial3: true,
      brightness: brightness,
    ).textTheme;

    // Pair modern geometric Plus Jakarta Sans for UI with editorial Fraunces for display headlines.
    // Apply per TextStyle so it works cleanly with Flutter 3.50's TextTheme regardless of package split.
    TextStyle? bodyStyle(TextStyle? base, {FontWeight? weight, double? letterSpacing, double? height, Color? color}) {
      return GoogleFonts.plusJakartaSans(
        textStyle: base?.copyWith(
          fontWeight: weight ?? base.fontWeight,
          letterSpacing: letterSpacing ?? base.letterSpacing,
          height: height ?? base.height,
          color: color ?? primaryText,
        ),
      );
    }

    TextStyle? displayStyle(TextStyle? base, {FontWeight? weight, double? letterSpacing, Color? color}) {
      return GoogleFonts.fraunces(
        textStyle: base?.copyWith(
          fontWeight: weight ?? base.fontWeight,
          letterSpacing: letterSpacing ?? base.letterSpacing,
          color: color ?? primaryText,
        ),
      );
    }

    final TextTheme textTheme = rawBase.copyWith(
      displayLarge: displayStyle(rawBase.displayLarge, weight: FontWeight.w700, letterSpacing: -0.8),
      displayMedium: displayStyle(rawBase.displayMedium, weight: FontWeight.w700, letterSpacing: -0.7),
      displaySmall: displayStyle(rawBase.displaySmall, weight: FontWeight.w700, letterSpacing: -0.6),
      headlineLarge: displayStyle(rawBase.headlineLarge, weight: FontWeight.w700, letterSpacing: -0.5),
      headlineMedium: displayStyle(rawBase.headlineMedium, weight: FontWeight.w700, letterSpacing: -0.45),
      headlineSmall: displayStyle(rawBase.headlineSmall, weight: FontWeight.w700, letterSpacing: -0.4),
      titleLarge: displayStyle(rawBase.titleLarge, weight: FontWeight.w600, letterSpacing: -0.25),
      titleMedium: bodyStyle(rawBase.titleMedium, weight: FontWeight.w700, letterSpacing: -0.15),
      titleSmall: bodyStyle(rawBase.titleSmall, weight: FontWeight.w700),
      bodyLarge: bodyStyle(rawBase.bodyLarge, height: 1.4),
      bodyMedium: bodyStyle(rawBase.bodyMedium, height: 1.4),
      bodySmall: bodyStyle(rawBase.bodySmall, color: mutedText, height: 1.35),
      labelLarge: bodyStyle(rawBase.labelLarge, weight: FontWeight.w600, letterSpacing: 0.1),
      labelMedium: bodyStyle(rawBase.labelMedium, weight: FontWeight.w600),
      labelSmall: bodyStyle(rawBase.labelSmall, color: mutedText),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffoldBg,
      textTheme: textTheme,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: <TargetPlatform, PageTransitionsBuilder>{
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBg,
        foregroundColor: primaryText,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(color: primaryText),
      ),
      cardTheme: CardThemeData(
        color: cardBg,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          side: BorderSide(color: borderColor.withValues(alpha: isDark ? 0.85 : 0.9)),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: cardBg,
        selectedColor: scheme.primaryContainer,
        checkmarkColor: scheme.onPrimaryContainer,
        labelStyle: textTheme.labelMedium?.copyWith(color: primaryText),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(999),
        ),
        side: BorderSide(color: borderColor),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? AppColors.surfaceTintDark : cardBg,
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: mutedText.withValues(alpha: 0.78),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: BorderSide(color: scheme.primary, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: BorderSide(color: scheme.error),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          ),
          side: BorderSide(color: isDark ? borderColor : AppColors.sandal),
          foregroundColor: isDark ? AppColors.primaryDark : AppColors.primaryLight,
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: isDark ? AppColors.primaryDark : AppColors.primaryLight,
          textStyle: textTheme.labelLarge,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: isDark ? AppColors.primaryDark : AppColors.primaryLight,
        foregroundColor: isDark ? AppColors.scaffoldDark : const Color(0xFFFFFBF6),
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: cardBg,
        elevation: 0,
        indicatorColor: scheme.primaryContainer,
        surfaceTintColor: Colors.transparent,
        height: 76,
        labelTextStyle: WidgetStateProperty.resolveWith<TextStyle?>((Set<WidgetState> states) {
          final bool selected = states.contains(WidgetState.selected);
          return textTheme.labelSmall?.copyWith(
            fontSize: 10.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? scheme.primary : mutedText,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith<IconThemeData?>((Set<WidgetState> states) {
          final bool selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? scheme.primary : mutedText,
            size: selected ? 25 : 23,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: cardBg,
        indicatorColor: scheme.primaryContainer,
        selectedIconTheme: IconThemeData(color: scheme.primary),
        unselectedIconTheme: IconThemeData(color: mutedText),
        selectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          color: scheme.primary,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          color: mutedText,
          fontWeight: FontWeight.w500,
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          shape: WidgetStatePropertyAll<OutlinedBorder>(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            ),
          ),
          backgroundColor: WidgetStateProperty.resolveWith<Color?>((Set<WidgetState> states) {
            if (states.contains(WidgetState.selected)) {
              return scheme.primaryContainer;
            }
            return cardBg;
          }),
          side: WidgetStatePropertyAll<BorderSide>(
            BorderSide(color: borderColor),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: cardBg,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: cardBg,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: isDark ? borderColor : AppColors.sandal.withValues(alpha: 0.7),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppSpacing.radiusXl),
          ),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: borderColor,
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? AppColors.surfaceTintDark : AppColors.primaryLight,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: const Color(0xFFFFFBF6),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
      ),
    );
  }
}
