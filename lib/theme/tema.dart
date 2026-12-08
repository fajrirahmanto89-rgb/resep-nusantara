import 'package:flutter/material.dart';

/// Warna diambil dari dapur Nusantara: hijau pandan dan kuning kunyit.
const Color warnaPandan = Color(0xFF17503A);
const Color warnaKunyit = Color(0xFFF4B223);

const double jarakTepi = 20;
const double radiusKartu = 14;

ThemeData temaTerang() => _buatTema(
  ColorScheme.fromSeed(seedColor: warnaPandan).copyWith(
    primary: warnaPandan,
    onPrimary: Colors.white,
    secondaryContainer: const Color(0xFFDCEBD5),
    onSecondaryContainer: warnaPandan,
    tertiary: warnaKunyit,
    onTertiary: const Color(0xFF2B1E00),
    surface: const Color(0xFFF7F9F5),
    surfaceContainerLow: Colors.white,
    surfaceContainerHighest: const Color(0xFFE6ECE3),
    outlineVariant: const Color(0xFFD3DCD0),
  ),
);

ThemeData temaGelap() => _buatTema(
  ColorScheme.fromSeed(
    seedColor: warnaPandan,
    brightness: Brightness.dark,
  ).copyWith(
    tertiary: warnaKunyit,
    onTertiary: const Color(0xFF2B1E00),
    surface: const Color(0xFF0F1713),
    surfaceContainerLow: const Color(0xFF18221D),
    surfaceContainerHighest: const Color(0xFF2A352F),
  ),
);

ThemeData _buatTema(ColorScheme skema) {
  OutlineInputBorder garis(Color warna, [double lebar = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: warna, width: lebar),
      );

  final dasar = ThemeData(
    colorScheme: skema,
    fontFamily: 'PlusJakartaSans',
    // Huruf Plus Jakarta Sans sudah lebar, jadi jarak antarhuruf bawaan
    // Material dihilangkan.
    typography: Typography.material2021(
      englishLike: Typography.englishLike2021.apply(letterSpacingFactor: 0),
    ),
  );
  const ukuranTombol = Size(64, 50);
  final bentukTombol = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(12),
  );

  return dasar.copyWith(
    scaffoldBackgroundColor: skema.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: skema.surface,
      foregroundColor: skema.onSurface,
      scrolledUnderElevation: 1,
      centerTitle: false,
      titleTextStyle: dasar.textTheme.titleLarge?.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: skema.onSurface,
      ),
    ),
    cardTheme: CardThemeData(
      color: skema.surfaceContainerLow,
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radiusKartu),
        side: BorderSide(color: skema.outlineVariant),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: skema.surfaceContainerLow,
      border: garis(skema.outlineVariant),
      enabledBorder: garis(skema.outlineVariant),
      focusedBorder: garis(skema.primary, 2),
      errorBorder: garis(skema.error),
      focusedErrorBorder: garis(skema.error, 2),
      errorMaxLines: 2,
      helperMaxLines: 3,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: ukuranTombol,
        shape: bentukTombol,
        textStyle: const TextStyle(
          fontFamily: 'PlusJakartaSans',
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: ukuranTombol,
        shape: bentukTombol,
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: skema.tertiary,
      foregroundColor: skema.onTertiary,
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}
