import 'package:flutter/cupertino.dart'
    show CupertinoPageRoute, NoDefaultCupertinoThemeData;
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:ayre_scanner/shared/layout/ayre_tab_host.dart';

export 'app_text.dart';

part 'color_tokens.dart';
part 'shape_and_elevation.dart';
part 'motion.dart';
part 'typography.dart';
part 'spacing.dart';
part 'page_transitions.dart';

// ─── Theme builder ─────────────────────────────────────────────────────────
abstract final class AppTheme {
  static const Color transparent = Color(0x00000000);

  /// System-bar style for [brightness] (the *effective* theme brightness):
  /// transparent status bar with icons contrasting the page canvas; the
  /// Android navigation bar defaults to the navigation surface. The floating
  /// dock overrides it with the page background below the bar.
  static SystemUiOverlayStyle overlayStyle(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final t = dark ? _dark : _light;
    return SystemUiOverlayStyle(
      statusBarColor: transparent,
      statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
      statusBarBrightness: dark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: t.navBg,
      systemNavigationBarDividerColor: transparent,
      systemNavigationBarIconBrightness: dark
          ? Brightness.light
          : Brightness.dark,
      systemNavigationBarContrastEnforced: false,
      systemStatusBarContrastEnforced: false,
    );
  }

  /// Like [overlayStyle], but status-bar icons contrast [statusSurface] (a
  /// mast fill, e.g. light icons over the deep-green Home mast).
  static SystemUiOverlayStyle overlayStyleOver(
    Color statusSurface,
    Brightness brightness,
  ) {
    final base = overlayStyle(brightness);
    final darkSurface = statusSurface.computeLuminance() < 0.179;
    return base.copyWith(
      statusBarIconBrightness: darkSurface ? Brightness.light : Brightness.dark,
      statusBarBrightness: darkSurface ? Brightness.dark : Brightness.light,
    );
  }

  static const _lightMast = MastPalette._lightTab(Color(0xFF0F3D2E));
  static const _ivory = Color(0xFFF4F0E6);
  static const _amber = Color(0xFFE9A23B);
  static const _darkSage = Color(0xFF25372E);
  static const _darkMast = MastPalette._darkTab(
    Color(0xFF14432F),
    Color(0xFFD0DDD0),
  );

  // Keep text on bright Material surfaces independent of the page colour.
  static const _darkInverseInk = Color(0xFF0C1310);

  // Black page and charcoal cards. Use the dark equivalent of light mode's
  // sage for branded insets, segmented controls, icon tiles and avatars.
  static const _dark = AppThemeTokens(
    isDark: true,
    background: Color(0xFF000000),
    surface: Color(0xFF141413),
    surfaceRaised: Color(0xFF1D1C1A),
    surfaceSunken: Color(0xFF1D1C1A),
    surfaceOverlay: Color(0xFF272522),
    accent: _ivory,
    accentInk: _ivory,
    accentSoft: _darkSage,
    onAccent: Color(0xFF133326),
    positive: Color(0xFF80D8AA),
    positiveSoft: Color(0xFF133B2C),
    negative: Color(0xFFFF9E8C),
    negativeSoft: Color(0xFF3C2422),
    neutral: Color(0xFFFFC076),
    neutralSoft: Color(0xFF382D1D),
    textPrimary: _ivory,
    foregroundMuted: Color(0xFFBCCBC1),
    foregroundSubtle: Color(0xFFBCCBC1),
    textDisabled: Color(0xFF88988E),
    hairline: Color(0xFF2F2E2C),
    featuredBorder: Color(0xFF333331),
    fieldBorder: Color(0xFF817E76),
    navHairline: Color(0xFF373532),
    shadowColor: transparent,
    navBg: Color(0xFF1D1C1A),
    skeleton: Color(0xFF1D1C1A),
    avatarFill: _darkSage,
    avatarInk: _ivory,
    positiveText: Color(0xFF80D8AA),
    negativeText: Color(0xFFFF9E8C),
    neutralText: Color(0xFFFFC076),
    highlight: _amber,
    onHighlight: Color(0xFF2B1600),
    highlightSoft: Color(0xFF382D1D),
    highlightText: Color(0xFFFFC076),
    mast: _darkMast,
    mastChampagne: MastPalette._darkTab(Color(0xFF25382F), Color(0xFFE5CF9F)),
    mastHome: _darkMast,
    mastReports: _darkMast,
    mastLearn: _darkMast,
    mastProfile: _darkMast,
    notch: _amber,
    homeAvatarFill: _ivory,
    homeAvatarInk: Color(0xFF14432F),
    focusRing: _ivory,
    scrim: Color(0x99000000),
    splashTrack: Color(0xFF333331),
  );

  // The existing dial and amount panel have their own calibrated surfaces
  // and endpoint colours. Keep these independent of the surrounding cards.
  static final _darkInstrument = _dark.copyWith(
    surface: const Color(0xFF141413),
    surfaceRaised: const Color(0xFF1D1C1A),
    hairline: const Color(0xFF2F2E2C),
    featuredBorder: const Color(0xFF333331),
    foregroundMuted: const Color(0xFFB9B4A8),
    foregroundSubtle: const Color(0xFFB9B4A8),
    positive: const Color(0xFF46C28A),
    negative: const Color(0xFFE5695A),
    positiveText: const Color(0xFF5FD3A0),
    negativeText: const Color(0xFFF48777),
  );

  static ThemeData riskPanelThemeOf(BuildContext context) {
    final theme = Theme.of(context);
    if (!context.tokens.isDark) return theme;
    return theme.copyWith(extensions: [
      ...theme.extensions.values.where((value) => value is! AppThemeTokens),
      _darkInstrument,
    ]);
  }

  // Light — ivory canvas, white cards, deep-green brand.
  static const _light = AppThemeTokens(
    background: Color(0xFFF7F5EF),
    surface: Color(0xFFFFFFFF),
    surfaceRaised: Color(0xFFECF1E6),
    surfaceSunken: Color(0xFFECF1E6),
    surfaceOverlay: Color(0xFFFFFFFF),
    accent: Color(0xFF0F3D2E),
    accentInk: Color(0xFF0F3D2E),
    accentSoft: Color(0xFFECF1E6),
    onAccent: Color(0xFFF7F5EF),
    positive: Color(0xFF1B7A4E),
    positiveSoft: Color(0xFFDDEBDD),
    negative: Color(0xFFB23A2A),
    // `rgba(178,58,42,.12)` over the card, as in the reference outcome pill.
    negativeSoft: Color(0x1FB23A2A),
    // Stale / attention: `#6B6130` on the champagne fill.
    neutral: Color(0xFF6B6130),
    neutralSoft: Color(0xFFF0E6C8),
    textPrimary: Color(0xFF15211B),
    foregroundMuted: Color(0xFF5A6660),
    foregroundSubtle: Color(0xFF5A6660),
    textDisabled: Color(0xFF79867F),
    hairline: Color(0xFFE3E3D6),
    featuredBorder: Color(0xFFE3E3D6),
    fieldBorder: Color(0xFF76837B),
    navHairline: Color(0xFFE3E3D6),
    // `rgba(7,34,25,…)` base for the reference shadows.
    shadowColor: Color(0xFF072219),
    navBg: Color(0xFFFFFFFF),
    skeleton: Color(0xFFECF1E6),
    avatarFill: Color(0xFFECF1E6),
    avatarInk: Color(0xFF0F3D2E),
    positiveText: Color(0xFF156B44),
    negativeText: Color(0xFFA53325),
    neutralText: Color(0xFF6B6130),
    // Saffron is accent-only on ivory (graphics, notch, dots).
    highlight: Color(0xFFFF9933),
    onHighlight: Color(0xFF2B1600),
    highlightSoft: Color(0x29FF9933),
    highlightText: Color(0xFF8A4500),
    mast: _lightMast,
    mastChampagne: MastPalette(
      fill: Color(0xFFF0E6C8),
      ink: Color(0xFF0F3D2E),
      muted: Color(0xFF6B6130),
      glass: Color(0x142B2A12),
      motif: Color(0x120F3D2E),
    ),
    mastHome: _lightMast,
    mastReports: _lightMast,
    mastLearn: _lightMast,
    mastProfile: _lightMast,
    notch: Color(0xFFFF9933),
    homeAvatarFill: Color(0xFFF7F5EF),
    homeAvatarInk: Color(0xFF0F3D2E),
    focusRing: Color(0xFF0F3D2E),
    // Ink at 50%.
    scrim: Color(0x8015211B),
    splashTrack: Color(0xFFE4E0D4),
  );

  static AppThemeTokens get lightTokens => _light;
  static AppThemeTokens get darkTokens => _dark;

  static final light = _build(Brightness.light, _light);
  static final dark = _build(Brightness.dark, _dark);
  static final highContrastLight = _build(Brightness.light, _contrast(_light));
  static final highContrastDark = _build(Brightness.dark, _contrast(_dark));

  // Preserve the same fills and semantic hues while strengthening the parts
  // that normally recede: captions, field outlines and group boundaries.
  static AppThemeTokens _contrast(AppThemeTokens t) => t.copyWith(
    foregroundMuted: Color.lerp(t.foregroundMuted, t.textPrimary, 0.55),
    foregroundSubtle: t.foregroundMuted,
    textDisabled: t.foregroundMuted,
    hairline: t.fieldBorder,
    featuredBorder: t.foregroundMuted,
    navHairline: t.fieldBorder,
    fieldBorder: t.foregroundMuted,
    focusRing: t.textPrimary,
    notch: t.notch,
  );

  static ThemeData _build(Brightness brightness, AppThemeTokens t) {
    final isDark = brightness == Brightness.dark;

    final scheme = ColorScheme(
      brightness: brightness,
      primary: t.accent,
      onPrimary: t.onAccent,
      secondary: t.accentSoft,
      onSecondary: t.accentInk,
      tertiary: t.highlight,
      onTertiary: t.onHighlight,
      error: t.negativeText,
      onError: isDark ? _darkInverseInk : t.surface,
      surface: t.surface,
      onSurface: t.textPrimary,
      onSurfaceVariant: t.foregroundMuted,
      outline: t.fieldBorder,
      outlineVariant: t.hairline,
      shadow: t.shadowColor,
      scrim: t.scrim,
      surfaceTint: transparent,
      surfaceDim: t.background,
      surfaceBright: t.surfaceOverlay,
      surfaceContainerLowest: t.background,
      // Custom insets sit above the card. Material's low container sits below.
      surfaceContainerLow: isDark
          ? Color.lerp(t.background, t.surface, .7)
          : t.background,
      surfaceContainer: t.surface,
      surfaceContainerHigh: t.surfaceRaised,
      surfaceContainerHighest: t.surfaceOverlay,
      inverseSurface: t.textPrimary,
      onInverseSurface: isDark ? _darkInverseInk : t.background,
      // Light's inverse colour is independent of the dark link colour.
      inversePrimary: isDark ? _light.accentInk : const Color(0xFFD2E6DB),
      primaryContainer: t.accentSoft,
      onPrimaryContainer: t.accentInk,
      secondaryContainer: t.accentSoft,
      onSecondaryContainer: t.accentInk,
      tertiaryContainer: t.highlightSoft,
      onTertiaryContainer: t.highlightText,
      errorContainer: t.negativeSoft,
      onErrorContainer: t.negativeText,
    );

    final text = TextTheme(
      displayLarge: AppTypo.display(
        fontSize: 44,
        color: t.textPrimary,
        height: 1.1,
        letterSpacing: -0.8,
      ),
      displayMedium: AppTypo.display(
        fontSize: 40,
        color: t.textPrimary,
        height: 1.1,
        letterSpacing: -0.8,
      ),
      displaySmall: AppTypo.display(
        fontSize: 34,
        color: t.textPrimary,
        height: 1.1,
        letterSpacing: -0.8,
      ),
      headlineLarge: AppTypo.display(
        fontSize: 21,
        color: t.textPrimary,
        height: 1.2,
      ),
      headlineMedium: AppTypo.display(
        fontSize: 21,
        color: t.textPrimary,
        height: 1.2,
      ),
      headlineSmall: AppTypo.display(
        fontSize: 17,
        color: t.textPrimary,
        height: 1.25,
        letterSpacing: -0.2,
      ),
      titleLarge: AppTypo.display(
        fontSize: 17,
        color: t.textPrimary,
        height: 1.25,
        letterSpacing: -0.2,
      ),
      titleMedium: AppTypo.rowLabel(t),
      titleSmall: AppTypo.ui(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: t.textPrimary,
      ),
      bodyLarge: AppTypo.reading(t),
      bodyMedium: AppTypo.body(t),
      bodySmall: AppTypo.hint(t),
      labelLarge: AppTypo.button(t, color: t.textPrimary),
      labelMedium: AppTypo.fieldLabel(t, color: t.foregroundMuted),
      labelSmall: AppTypo.label(t),
    );

    final base = ThemeData(
      brightness: brightness,
      colorScheme: scheme,
      useMaterial3: true,
      extensions: [t],
      scaffoldBackgroundColor: t.background,
      fontFamily: AppTypo.family,
    );

    const buttonShape = RoundedRectangleBorder(borderRadius: AppShape.button);
    const buttonPadding = EdgeInsets.symmetric(
      horizontal: AppSpace.s21,
      vertical: AppSpace.sm,
    );
    const buttonMin = Size(64, AppShape.controlHeight);

    return base.copyWith(
      textTheme: text,
      primaryTextTheme: text,
      disabledColor: t.textDisabled,
      hintColor: t.foregroundSubtle,
      canvasColor: t.surface,
      dividerColor: t.hairline,
      dividerTheme: DividerThemeData(color: t.hairline, thickness: 1, space: 1),
      cardColor: t.surface,
      cardTheme: CardThemeData(
        color: t.surface,
        elevation: 0,
        shadowColor: transparent,
        surfaceTintColor: transparent,
        margin: EdgeInsets.zero,
        shape: AppShape.cardBorder(t),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: t.background,
        foregroundColor: t.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: AppSpace.s13,
        titleTextStyle: AppTypo.sectionTitle(t),
        surfaceTintColor: transparent,
        systemOverlayStyle: overlayStyle(brightness),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: t.surfaceOverlay,
        surfaceTintColor: transparent,
        elevation: 0,
        modalElevation: 0,
        modalBackgroundColor: t.surfaceOverlay,
        modalBarrierColor: t.scrim,
        dragHandleColor: t.foregroundMuted,
        dragHandleSize: const Size(34, 4),
        shape: AppShape.cardBorder(t, radius: AppShape.sheetTop),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: t.surface,
        hintStyle: AppTypo.fieldValue(t, color: t.foregroundSubtle),
        labelStyle: AppTypo.fieldLabel(t),
        floatingLabelStyle: AppTypo.fieldLabel(t, color: t.accentInk),
        helperStyle: AppTypo.meta(t),
        errorStyle: AppTypo.meta(t, color: t.negativeText),
        prefixIconColor: t.foregroundMuted,
        suffixIconColor: t.foregroundMuted,
        iconColor: t.foregroundMuted,
        constraints: const BoxConstraints(minHeight: AppShape.controlHeight),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpace.md,
          vertical: AppSpace.md,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppShape.field,
          borderSide: BorderSide(color: t.fieldBorder),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: AppShape.field,
          borderSide: BorderSide(color: t.fieldBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppShape.field,
          borderSide: BorderSide(color: t.focusRing, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppShape.field,
          borderSide: BorderSide(color: t.negative),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppShape.field,
          borderSide: BorderSide(color: t.negative, width: 2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: t.accent,
          foregroundColor: t.onAccent,
          disabledBackgroundColor: t.surfaceRaised,
          disabledForegroundColor: t.textDisabled,
          surfaceTintColor: transparent,
          elevation: 0,
          minimumSize: buttonMin,
          padding: buttonPadding,
          shape: buttonShape,
          textStyle: AppTypo.button(t),
        ).copyWith(side: t.optionFocus(selected: true)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: t.accent,
          foregroundColor: t.onAccent,
          disabledBackgroundColor: t.surfaceRaised,
          disabledForegroundColor: t.textDisabled,
          surfaceTintColor: transparent,
          shadowColor: transparent,
          elevation: 0,
          minimumSize: buttonMin,
          padding: buttonPadding,
          shape: buttonShape,
          textStyle: AppTypo.button(t),
        ).copyWith(side: t.optionFocus(selected: true)),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style:
            OutlinedButton.styleFrom(
              foregroundColor: t.textPrimary,
              disabledForegroundColor: t.textDisabled,
              backgroundColor: transparent,
              disabledBackgroundColor: t.surfaceRaised,
              surfaceTintColor: transparent,
              elevation: 0,
              minimumSize: buttonMin,
              padding: buttonPadding,
              shape: buttonShape,
              textStyle: AppTypo.button(t),
            ).copyWith(
              side: WidgetStateProperty.resolveWith(
                (states) => states.contains(WidgetState.focused)
                    ? BorderSide(color: t.focusRing, width: 2)
                    : BorderSide(
                        color: isDark ? t.fieldBorder : t.textPrimary,
                        width: 1.5,
                      ),
              ),
            ),
      ),
      textButtonTheme: TextButtonThemeData(
        style:
            TextButton.styleFrom(
              foregroundColor: t.accentInk,
              disabledForegroundColor: t.textDisabled,
              surfaceTintColor: transparent,
              minimumSize: const Size(AppSpace.minTarget, AppSpace.minTarget),
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.md),
              shape: const RoundedRectangleBorder(borderRadius: AppShape.field),
              textStyle: AppTypo.ui(fontSize: 13, fontWeight: FontWeight.w800),
            ).copyWith(
              side: _buttonFocusEdge(t),
              overlayColor: WidgetStateProperty.resolveWith(
                (states) => states.contains(WidgetState.pressed)
                    ? t.surfaceRaised
                    : null,
              ),
            ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size.square(AppSpace.minTarget),
        ).copyWith(side: _buttonFocusEdge(t)),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: t.optionTrack,
        selectedColor: t.accent,
        disabledColor: t.surfaceRaised,
        surfaceTintColor: transparent,
        labelStyle: AppTypo.chip(t),
        secondaryLabelStyle: AppTypo.chip(t, color: t.onAccent),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        shape: const RoundedRectangleBorder(borderRadius: AppShape.field),
        side: BorderSide.none,
        checkmarkColor: t.onAccent,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: t.progress,
        circularTrackColor: t.surfaceRaised,
        linearTrackColor: t.surfaceRaised,
        refreshBackgroundColor: t.surface,
        linearMinHeight: 3,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: t.surfaceOverlay,
        contentTextStyle: AppTypo.bodyStrong(t),
        actionTextColor: t.link,
        disabledActionTextColor: t.textDisabled,
        closeIconColor: t.foregroundMuted,
        elevation: 0,
        behavior: SnackBarBehavior.floating,
        shape: AppShape.cardBorder(t, radius: AppShape.field),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: t.accentInk,
        selectionColor: t.accent.withValues(alpha: 0.24),
        selectionHandleColor: t.accentInk,
      ),
      splashFactory: NoSplash.splashFactory,
      splashColor: t.accent.withValues(alpha: 0.06),
      highlightColor: t.accentInk.withValues(alpha: 0.12),
      hoverColor: t.accent.withValues(alpha: 0.05),
      focusColor: t.focusRing.withValues(alpha: 0.14),
      iconTheme: IconThemeData(color: t.textPrimary),
      primaryIconTheme: IconThemeData(color: t.textPrimary),
      dialogTheme: DialogThemeData(
        backgroundColor: t.surfaceOverlay,
        surfaceTintColor: transparent,
        elevation: 0,
        shadowColor: transparent,
        barrierColor: t.scrim,
        titleTextStyle: AppTypo.sectionTitle(t),
        contentTextStyle: AppTypo.body(t),
        shape: AppShape.cardBorder(t),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: t.surfaceOverlay,
        surfaceTintColor: transparent,
        elevation: 0,
        shadowColor: transparent,
        textStyle: AppTypo.bodyStrong(t),
        shape: AppShape.cardBorder(t, radius: AppShape.field),
      ),
      menuTheme: MenuThemeData(
        style: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(t.surfaceOverlay),
          surfaceTintColor: const WidgetStatePropertyAll(transparent),
          elevation: const WidgetStatePropertyAll(0),
          shape: WidgetStatePropertyAll(
            AppShape.cardBorder(t, radius: AppShape.field),
          ),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.sm,
          vertical: AppSpace.s8,
        ),
        decoration: BoxDecoration(
          color: t.surfaceOverlay,
          borderRadius: AppShape.field,
          border: Border.all(color: t.hairline),
        ),
        textStyle: AppTypo.ui(
          fontSize: AppTextScale.hint,
          fontWeight: FontWeight.w700,
          color: t.textPrimary,
          height: 1.35,
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) {
            if (states.contains(WidgetState.disabled)) return t.textDisabled;
            return states.contains(WidgetState.selected)
                ? t.switchThumb
                : t.foregroundMuted;
          },
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) &&
                  !states.contains(WidgetState.disabled)
              ? t.switchTrack
              : t.switchOffTrack,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? t.switchTrack
              : t.fieldBorder,
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? t.accent : transparent,
        ),
        checkColor: WidgetStatePropertyAll(t.onAccent),
        side: BorderSide(color: t.fieldBorder, width: 1.5),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? t.accent
              : t.fieldBorder,
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: t.textPrimary,
        textColor: t.textPrimary,
        tileColor: transparent,
        selectedColor: t.accentInk,
        selectedTileColor: t.accentSoft,
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStatePropertyAll(
          t.foregroundMuted.withValues(alpha: 0.5),
        ),
        trackColor: const WidgetStatePropertyAll(transparent),
      ),
      cupertinoOverrideTheme: NoDefaultCupertinoThemeData(
        brightness: brightness,
        primaryColor: t.accent,
        scaffoldBackgroundColor: t.background,
        barBackgroundColor: t.navBg,
      ),
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {
          TargetPlatform.android: PredictiveBackPageTransitionsBuilder(
            fallbackColor: t.background,
          ),
          TargetPlatform.iOS: const TerminalPageTransitions(),
          TargetPlatform.macOS: const TerminalPageTransitions(),
          TargetPlatform.windows: const TerminalPageTransitions(),
          TargetPlatform.linux: const TerminalPageTransitions(),
          TargetPlatform.fuchsia: const TerminalPageTransitions(),
        },
      ),
    );
  }

  static WidgetStateProperty<BorderSide?> _buttonFocusEdge(AppThemeTokens t) =>
      WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.focused)
            ? BorderSide(color: t.focusRing, width: 2)
            : null,
      );
}
