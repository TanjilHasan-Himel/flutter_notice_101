import 'package:flutter/material.dart';

/// Design tokens derived from the Notice 101 palette:
/// `#0891B2`, `#E6F6FA`, `#0F2530`, `#E5484D`.
@immutable
class NoticeThemeTokens extends ThemeExtension<NoticeThemeTokens> {
  const NoticeThemeTokens({
    required this.brandPrimary,
    required this.unreadCardBg,
    required this.unreadBorder,
    required this.readCardBg,
    required this.readBorder,
    required this.unreadInk,
    required this.readInk,
    required this.mutedInk,
    required this.iconTileBg,
    required this.iconTileFg,
    required this.readIconTileBg,
    required this.readIconTileFg,
    required this.skeletonBase,
    required this.skeletonHighlight,
    required this.errorSoftBg,
    required this.errorInk,
    required this.snackbarBg,
    required this.snackbarAction,
  });

  final Color brandPrimary;
  final Color unreadCardBg;
  final Color unreadBorder;
  final Color readCardBg;
  final Color readBorder;
  final Color unreadInk;
  final Color readInk;
  final Color mutedInk;
  final Color iconTileBg;
  final Color iconTileFg;
  final Color readIconTileBg;
  final Color readIconTileFg;
  final Color skeletonBase;
  final Color skeletonHighlight;
  final Color errorSoftBg;
  final Color errorInk;
  final Color snackbarBg;
  final Color snackbarAction;

  static const double spaceXs = 4;
  static const double spaceSm = 8;
  static const double spaceMd = 12;
  static const double spaceLg = 16;
  static const double spaceXl = 24;

  static const double cardRadius = 14;
  static const double iconTileRadius = 10;
  static const double chipRadius = 20;

  static const light = NoticeThemeTokens(
    brandPrimary: Color(0xFF0891B2),
    unreadCardBg: Color(0xFFFFFFFF),
    unreadBorder: Color(0xFFCDEAF2),
    readCardBg: Color(0xFFF9FBFC),
    readBorder: Color(0xFFE6EDF0),
    unreadInk: Color(0xFF0F2530),
    readInk: Color(0xFF6B7E88),
    mutedInk: Color(0xFF607580),
    iconTileBg: Color(0xFFE6F6FA),
    iconTileFg: Color(0xFF0891B2),
    readIconTileBg: Color(0xFFF0F4F6),
    readIconTileFg: Color(0xFF94A3B8),
    skeletonBase: Color(0xFFE2E8F0),
    skeletonHighlight: Color(0xFFF1F5F9),
    errorSoftBg: Color(0xFFFCE9EA),
    errorInk: Color(0xFFE5484D),
    snackbarBg: Color(0xFF0F2530),
    snackbarAction: Color(0xFFF5B841),
  );

  static const dark = NoticeThemeTokens(
    brandPrimary: Color(0xFF22B8CF),
    unreadCardBg: Color(0xFF122B38),
    unreadBorder: Color(0xFF1F4C61),
    readCardBg: Color(0xFF0D1F29),
    readBorder: Color(0xFF17313F),
    unreadInk: Color(0xFFF1F7FA),
    readInk: Color(0xFF8AA1AE),
    mutedInk: Color(0xFF9DB3BF),
    iconTileBg: Color(0xFF153A4A),
    iconTileFg: Color(0xFF38BDF8),
    readIconTileBg: Color(0xFF142935),
    readIconTileFg: Color(0xFF647D8B),
    skeletonBase: Color(0xFF183240),
    skeletonHighlight: Color(0xFF214253),
    errorSoftBg: Color(0xFF3B1D22),
    errorInk: Color(0xFFFB6B70),
    snackbarBg: Color(0xFF173645),
    snackbarAction: Color(0xFFF5B841),
  );

  @override
  NoticeThemeTokens copyWith({
    Color? brandPrimary,
    Color? unreadCardBg,
    Color? unreadBorder,
    Color? readCardBg,
    Color? readBorder,
    Color? unreadInk,
    Color? readInk,
    Color? mutedInk,
    Color? iconTileBg,
    Color? iconTileFg,
    Color? readIconTileBg,
    Color? readIconTileFg,
    Color? skeletonBase,
    Color? skeletonHighlight,
    Color? errorSoftBg,
    Color? errorInk,
    Color? snackbarBg,
    Color? snackbarAction,
  }) {
    return NoticeThemeTokens(
      brandPrimary: brandPrimary ?? this.brandPrimary,
      unreadCardBg: unreadCardBg ?? this.unreadCardBg,
      unreadBorder: unreadBorder ?? this.unreadBorder,
      readCardBg: readCardBg ?? this.readCardBg,
      readBorder: readBorder ?? this.readBorder,
      unreadInk: unreadInk ?? this.unreadInk,
      readInk: readInk ?? this.readInk,
      mutedInk: mutedInk ?? this.mutedInk,
      iconTileBg: iconTileBg ?? this.iconTileBg,
      iconTileFg: iconTileFg ?? this.iconTileFg,
      readIconTileBg: readIconTileBg ?? this.readIconTileBg,
      readIconTileFg: readIconTileFg ?? this.readIconTileFg,
      skeletonBase: skeletonBase ?? this.skeletonBase,
      skeletonHighlight: skeletonHighlight ?? this.skeletonHighlight,
      errorSoftBg: errorSoftBg ?? this.errorSoftBg,
      errorInk: errorInk ?? this.errorInk,
      snackbarBg: snackbarBg ?? this.snackbarBg,
      snackbarAction: snackbarAction ?? this.snackbarAction,
    );
  }

  @override
  NoticeThemeTokens lerp(ThemeExtension<NoticeThemeTokens>? other, double t) {
    if (other is! NoticeThemeTokens) return this;
    return NoticeThemeTokens(
      brandPrimary: Color.lerp(brandPrimary, other.brandPrimary, t)!,
      unreadCardBg: Color.lerp(unreadCardBg, other.unreadCardBg, t)!,
      unreadBorder: Color.lerp(unreadBorder, other.unreadBorder, t)!,
      readCardBg: Color.lerp(readCardBg, other.readCardBg, t)!,
      readBorder: Color.lerp(readBorder, other.readBorder, t)!,
      unreadInk: Color.lerp(unreadInk, other.unreadInk, t)!,
      readInk: Color.lerp(readInk, other.readInk, t)!,
      mutedInk: Color.lerp(mutedInk, other.mutedInk, t)!,
      iconTileBg: Color.lerp(iconTileBg, other.iconTileBg, t)!,
      iconTileFg: Color.lerp(iconTileFg, other.iconTileFg, t)!,
      readIconTileBg: Color.lerp(readIconTileBg, other.readIconTileBg, t)!,
      readIconTileFg: Color.lerp(readIconTileFg, other.readIconTileFg, t)!,
      skeletonBase: Color.lerp(skeletonBase, other.skeletonBase, t)!,
      skeletonHighlight: Color.lerp(
        skeletonHighlight,
        other.skeletonHighlight,
        t,
      )!,
      errorSoftBg: Color.lerp(errorSoftBg, other.errorSoftBg, t)!,
      errorInk: Color.lerp(errorInk, other.errorInk, t)!,
      snackbarBg: Color.lerp(snackbarBg, other.snackbarBg, t)!,
      snackbarAction: Color.lerp(snackbarAction, other.snackbarAction, t)!,
    );
  }
}

extension NoticeThemeContext on BuildContext {
  NoticeThemeTokens get noticeColors =>
      Theme.of(this).extension<NoticeThemeTokens>() ?? NoticeThemeTokens.light;
}

class AppTheme {
  static ThemeData light() {
    const tokens = NoticeThemeTokens.light;
    final scheme = ColorScheme.fromSeed(
      seedColor: tokens.brandPrimary,
      brightness: Brightness.light,
      primary: tokens.brandPrimary,
      error: tokens.errorInk,
      surface: const Color(0xFFFFFFFF),
    );
    return _buildTheme(
      scheme: scheme,
      tokens: tokens,
      scaffoldBg: const Color(0xFFFDFEFE),
    );
  }

  static ThemeData dark() {
    const tokens = NoticeThemeTokens.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: tokens.brandPrimary,
      brightness: Brightness.dark,
      primary: tokens.brandPrimary,
      error: tokens.errorInk,
      surface: const Color(0xFF0F2530),
    );
    return _buildTheme(
      scheme: scheme,
      tokens: tokens,
      scaffoldBg: const Color(0xFF09171F),
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme scheme,
    required NoticeThemeTokens tokens,
    required Color scaffoldBg,
  }) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffoldBg,
      extensions: [tokens],
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBg,
        foregroundColor: tokens.unreadInk,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: tokens.unreadInk,
          letterSpacing: -0.3,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: tokens.snackbarBg,
        contentTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        actionTextColor: tokens.snackbarAction,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
