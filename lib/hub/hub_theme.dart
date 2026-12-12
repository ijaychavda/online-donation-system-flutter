import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Clean light palette for the Donation Hub experience.
class HubColors {
  static const background = Color(0xFFF7F8F5);
  static const backgroundSoft = Color(0xFFF1F4EF);
  static const card = Color(0xFFFFFFFF);
  static const cardSoft = Color(0xFFF3F5F1);
  static const cardRaised = Color(0xFFE9EDE7);
  static const border = Color(0xFFE2E6DF);
  static const borderBright = Color(0xFFD3D9D0);
  static const primary = Color(0xFF14795D);
  static const primaryDeep = Color(0xFF0E604A);
  static const primarySoft = Color(0xFFE5F2EC);
  static const textPrimary = Color(0xFF161A17);
  static const textSecondary = Color(0xFF5D655E);
  static const textMuted = Color(0xFF8A928A);
  static const mint = Color(0xFF2E8F6E);
  static const mintSoft = Color(0xFFE2F3EB);
  static const green = Color(0xFF2E9E6B);
  static const coral = Color(0xFFC26F5D);
  static const danger = Color(0xFFC94F4F);
  static const gold = Color(0xFF14795D);
  static const ink = Color(0xFFFFFFFF);

  static const goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF239476), Color(0xFF14795D), Color(0xFF0E604A)],
    stops: [0, 0.55, 1],
  );

  static const goldLine = LinearGradient(
    colors: [Color(0x0014795D), Color(0x5514795D), Color(0x0014795D)],
  );

  static const heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFECF6F1), Color(0xFFF7FAF7)],
  );

  static const cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFFFFF), Color(0xFFFCFDFB)],
  );

  static const authGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFF1F8F3), Color(0xFFF7F8F5), Color(0xFFEFF5F0)],
    stops: [0, 0.55, 1],
  );

  static const pageGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFF7F8F5), Color(0xFFF2F5EF)],
  );

  static Color goldAlpha(double opacity) => primary.withValues(alpha: opacity);
}

class HubTheme {
  static const _sans = 'Manrope';

  static TextStyle _display(double size, {double height = 1.08}) {
    return TextStyle(
      fontFamily: _sans,
      fontSize: size,
      fontWeight: FontWeight.w800,
      height: height,
      letterSpacing: -1,
      color: HubColors.textPrimary,
    );
  }

  static ThemeData get light {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: _sans,
    );
    const scheme = ColorScheme.light(
      primary: HubColors.primary,
      onPrimary: Colors.white,
      primaryContainer: HubColors.primarySoft,
      onPrimaryContainer: HubColors.textPrimary,
      secondary: HubColors.mint,
      onSecondary: Colors.white,
      surface: HubColors.card,
      onSurface: HubColors.textPrimary,
      surfaceContainerHighest: HubColors.cardSoft,
      outline: HubColors.border,
      error: HubColors.danger,
      onError: Colors.white,
    );

    final rounded = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    );

    return base.copyWith(
      colorScheme: scheme,
      scaffoldBackgroundColor: HubColors.background,
      canvasColor: HubColors.background,
      cardColor: HubColors.card,
      splashColor: HubColors.primary.withValues(alpha: 0.06),
      highlightColor: Colors.black.withValues(alpha: 0.02),
      dividerColor: HubColors.border,
      textTheme: base.textTheme
          .apply(
            fontFamily: _sans,
            bodyColor: HubColors.textPrimary,
            displayColor: HubColors.textPrimary,
          )
          .copyWith(
            displayLarge: _display(46, height: 1.04),
            displayMedium: _display(39),
            displaySmall: _display(34),
            headlineMedium: _display(28, height: 1.12),
            headlineSmall: _display(23, height: 1.16),
            titleLarge: const TextStyle(
              fontFamily: _sans,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              height: 1.25,
              letterSpacing: -0.3,
              color: HubColors.textPrimary,
            ),
            titleMedium: const TextStyle(
              fontFamily: _sans,
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
              height: 1.3,
              letterSpacing: -0.1,
              color: HubColors.textPrimary,
            ),
            titleSmall: const TextStyle(
              fontFamily: _sans,
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              height: 1.3,
              color: HubColors.textPrimary,
            ),
            bodyLarge: const TextStyle(
              fontFamily: _sans,
              fontSize: 16,
              fontWeight: FontWeight.w500,
              height: 1.55,
              color: HubColors.textSecondary,
            ),
            bodyMedium: const TextStyle(
              fontFamily: _sans,
              fontSize: 14.5,
              fontWeight: FontWeight.w500,
              height: 1.5,
              color: HubColors.textSecondary,
            ),
            bodySmall: const TextStyle(
              fontFamily: _sans,
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              height: 1.45,
              color: HubColors.textMuted,
            ),
            labelLarge: const TextStyle(
              fontFamily: _sans,
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.1,
            ),
          ),
      appBarTheme: const AppBarTheme(
        backgroundColor: HubColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: HubColors.textPrimary),
        titleTextStyle: TextStyle(
          fontFamily: _sans,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: HubColors.textPrimary,
          letterSpacing: 0.1,
        ),
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          systemNavigationBarColor: HubColors.background,
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        labelStyle: const TextStyle(
          color: HubColors.textMuted,
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
        floatingLabelStyle: const TextStyle(
          color: HubColors.primary,
          fontWeight: FontWeight.w700,
          fontSize: 12.5,
          letterSpacing: 0.2,
        ),
        hintStyle: const TextStyle(
          color: HubColors.textMuted,
          fontWeight: FontWeight.w500,
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        prefixIconColor: HubColors.textMuted,
        suffixIconColor: HubColors.textMuted,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: HubColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: HubColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: HubColors.primary, width: 1.4),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: HubColors.danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: HubColors.danger, width: 1.4),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: HubColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(54),
          textStyle: const TextStyle(
            fontFamily: _sans,
            fontSize: 15,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.1,
          ),
          shape: rounded,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: HubColors.primary,
          textStyle: const TextStyle(
            fontFamily: _sans,
            fontSize: 13.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.1,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: HubColors.textPrimary,
          backgroundColor: Colors.white,
          side: const BorderSide(color: HubColors.borderBright),
          minimumSize: const Size.fromHeight(52),
          shape: rounded,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: HubColors.textSecondary,
          highlightColor: HubColors.primary.withValues(alpha: 0.07),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: HubColors.primary,
        foregroundColor: Colors.white,
        elevation: 4,
        focusElevation: 6,
        hoverElevation: 6,
        shape: StadiumBorder(),
      ),
      dropdownMenuTheme: const DropdownMenuThemeData(
        textStyle: TextStyle(color: HubColors.textPrimary),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: const Color(0xFF202622),
        contentTextStyle: const TextStyle(
          fontFamily: _sans,
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: HubColors.primary,
        linearTrackColor: Color(0xFFE7EBE5),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.transparent,
        modalBackgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(26),
          side: const BorderSide(color: HubColors.border),
        ),
        titleTextStyle: const TextStyle(
          fontFamily: _sans,
          color: HubColors.textPrimary,
          fontSize: 22,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.4,
        ),
        contentTextStyle: const TextStyle(
          fontFamily: _sans,
          color: HubColors.textSecondary,
          fontSize: 14.5,
          height: 1.55,
          fontWeight: FontWeight.w500,
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? Colors.white
              : Colors.white,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? HubColors.primary
              : const Color(0xFFD7DDD4),
        ),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: HubColors.border),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: Color(0xFFECEFE9),
        thickness: 1,
        space: 1,
      ),
      listTileTheme: const ListTileThemeData(
        iconColor: HubColors.textSecondary,
        textColor: HubColors.textPrimary,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: const Color(0xFF202622),
          borderRadius: BorderRadius.circular(10),
        ),
        textStyle: const TextStyle(
          fontFamily: _sans,
          color: Colors.white,
          fontSize: 12,
        ),
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStatePropertyAll(HubColors.goldAlpha(0.28)),
        radius: const Radius.circular(20),
      ),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: HubColors.primary,
        selectionColor: HubColors.primarySoft,
        selectionHandleColor: HubColors.primary,
      ),
    );
  }
}
