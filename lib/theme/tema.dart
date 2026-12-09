import 'package:flutter/material.dart';

/// Oranye terakota untuk aksi utama, hijau daun untuk tanda kecocokan bahan.
const Color warnaBata = Color(0xFFC44812);
const Color warnaDaun = Color(0xFF1E6B3A);

const double jarakTepi = 20;
const double radiusKartu = 14;

ThemeData temaTerang() => _buatTema(
  ColorScheme.fromSeed(seedColor: warnaBata).copyWith(
    primary: warnaBata,
    onPrimary: Colors.white,
    secondaryContainer: const Color(0xFFFBE6D8),
    onSecondaryContainer: const Color(0xFF6E2806),
    tertiary: warnaDaun,
    onTertiary: Colors.white,
    surface: const Color(0xFFFBF9F5),
    surfaceContainerLow: Colors.white,
    surfaceContainer: const Color(0xFFFDF8F3),
    surfaceContainerHigh: const Color(0xFFFDF8F3),
    surfaceContainerHighest: const Color(0xFFF1E8E0),
    onSurface: const Color(0xFF1F1B18),
    onSurfaceVariant: const Color(0xFF5F5650),
    outlineVariant: const Color(0xFFE8DCD2),
  ),
);

ThemeData temaGelap() => _buatTema(
  ColorScheme.fromSeed(
    seedColor: warnaBata,
    brightness: Brightness.dark,
  ).copyWith(
    primary: const Color(0xFFFF9466),
    onPrimary: const Color(0xFF401500),
    secondaryContainer: const Color(0xFF4A2A1A),
    onSecondaryContainer: const Color(0xFFFFDCCB),
    tertiary: warnaDaun,
    onTertiary: Colors.white,
    surface: const Color(0xFF17120F),
    surfaceContainerLow: const Color(0xFF221B17),
    surfaceContainer: const Color(0xFF261F1A),
    surfaceContainerHigh: const Color(0xFF2C241F),
    surfaceContainerHighest: const Color(0xFF382E28),
    outlineVariant: const Color(0xFF4A3F38),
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
      scrolledUnderElevation: 0,
      shape: Border(bottom: BorderSide(color: skema.outlineVariant)),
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
      backgroundColor: skema.primary,
      foregroundColor: skema.onPrimary,
      extendedTextStyle: const TextStyle(
        fontFamily: 'PlusJakartaSans',
        fontSize: 15,
        fontWeight: FontWeight.w700,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 68,
      backgroundColor: skema.surface,
      indicatorColor: skema.secondaryContainer,
      iconTheme: WidgetStateProperty.resolveWith(
        (keadaan) => IconThemeData(
          color: keadaan.contains(WidgetState.selected)
              ? skema.primary
              : skema.onSurfaceVariant,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith((keadaan) {
        final terpilih = keadaan.contains(WidgetState.selected);
        return TextStyle(
          fontFamily: 'PlusJakartaSans',
          fontSize: 12,
          fontWeight: terpilih ? FontWeight.w700 : FontWeight.w500,
          color: terpilih ? skema.primary : skema.onSurfaceVariant,
        );
      }),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}
