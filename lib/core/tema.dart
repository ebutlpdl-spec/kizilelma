import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoPageTransitionsBuilder;
import 'package:material_ui/material_ui.dart';

import 'renkler.dart';

/// Ayarlar'daki "Tema rengi" seçeneği.
enum TemaRengi { kizil, mavi }

/// Vurgu rengi: halkalar, seriler, ortadaki "+" butonu, seçili sekme.
Color vurguRengi(TemaRengi r) =>
    r == TemaRengi.kizil ? Renkler.kizil : Renkler.mavi;

/// Beyaz zeminde yazı için yeterli kontrastlı vurgu tonu (4.5:1).
Color vurguYaziRengi(TemaRengi r) =>
    r == TemaRengi.kizil ? Renkler.kizilKoyu : Renkler.mavi;

ThemeData temaOlustur({required bool koyu, required TemaRengi renk}) {
  final zemin = koyu ? Renkler.koyuZemin : Renkler.zemin;
  final kart = koyu ? Renkler.koyuKart : Renkler.kart;
  final kenar = koyu ? Renkler.koyuKenarlik : Renkler.kenarlik;
  final ana = koyu ? Renkler.koyuAnaYazi : Renkler.anaYazi;
  final ikincil = koyu ? Renkler.koyuIkincilYazi : Renkler.ikincilYazi;
  final vurgu = vurguRengi(renk);
  final etkilesim = koyu ? const Color(0xFF748FFC) : Renkler.mavi;

  final sema = ColorScheme(
    brightness: koyu ? Brightness.dark : Brightness.light,
    primary: etkilesim,
    onPrimary: koyu ? Renkler.koyuZemin : Colors.white,
    secondary: vurgu,
    onSecondary: Colors.white,
    tertiary: Renkler.yesil,
    onTertiary: Colors.white,
    error: Renkler.kizilKoyu,
    onError: Colors.white,
    surface: kart,
    onSurface: ana,
    onSurfaceVariant: ikincil,
    outline: kenar,
    outlineVariant: kenar,
    surfaceContainerHighest: koyu
        ? const Color(0xFF22273B)
        : const Color(0xFFEEF0F5),
    surfaceContainerHigh: koyu
        ? const Color(0xFF1E2234)
        : const Color(0xFFF1F2F7),
    surfaceContainer: koyu ? const Color(0xFF1B1F31) : const Color(0xFFF4F5F9),
    surfaceContainerLow: koyu
        ? const Color(0xFF151929)
        : const Color(0xFFF8F9FB),
    surfaceContainerLowest: kart,
  );

  const govde = 'Inter';
  const baslik = 'SpaceGrotesk';
  final yazi = TextTheme(
    displayLarge: const TextStyle(
      fontFamily: baslik,
      fontWeight: FontWeight.w700,
      fontSize: 48,
      height: 1.05,
    ),
    displayMedium: const TextStyle(
      fontFamily: baslik,
      fontWeight: FontWeight.w700,
      fontSize: 40,
      height: 1.05,
    ),
    displaySmall: const TextStyle(
      fontFamily: baslik,
      fontWeight: FontWeight.w700,
      fontSize: 32,
      height: 1.1,
    ),
    headlineLarge: const TextStyle(
      fontFamily: baslik,
      fontWeight: FontWeight.w700,
      fontSize: 28,
    ),
    headlineMedium: const TextStyle(
      fontFamily: baslik,
      fontWeight: FontWeight.w700,
      fontSize: 24,
    ),
    headlineSmall: const TextStyle(
      fontFamily: baslik,
      fontWeight: FontWeight.w700,
      fontSize: 20,
    ),
    titleLarge: const TextStyle(
      fontFamily: baslik,
      fontWeight: FontWeight.w700,
      fontSize: 20,
    ),
    titleMedium: const TextStyle(
      fontFamily: govde,
      fontWeight: FontWeight.w600,
      fontSize: 16,
    ),
    titleSmall: const TextStyle(
      fontFamily: govde,
      fontWeight: FontWeight.w600,
      fontSize: 14,
    ),
    bodyLarge: const TextStyle(fontFamily: govde, fontSize: 16),
    bodyMedium: const TextStyle(fontFamily: govde, fontSize: 14),
    bodySmall: const TextStyle(fontFamily: govde, fontSize: 12.5),
    labelLarge: const TextStyle(
      fontFamily: govde,
      fontWeight: FontWeight.w600,
      fontSize: 15,
    ),
    labelMedium: const TextStyle(
      fontFamily: govde,
      fontWeight: FontWeight.w500,
      fontSize: 13,
    ),
    labelSmall: const TextStyle(
      fontFamily: govde,
      fontWeight: FontWeight.w500,
      fontSize: 11.5,
    ),
  ).apply(bodyColor: ana, displayColor: ana);

  final kose = RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));
  return ThemeData(
    // Her platformda iPhone tarzı geçiş: yeni sayfa sağdan kayar, soldan
    // kaydırarak geri dönülür.
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: CupertinoPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
        TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
      },
    ),
    useMaterial3: true,
    colorScheme: sema,
    fontFamily: govde,
    textTheme: yazi,
    scaffoldBackgroundColor: zemin,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    visualDensity: VisualDensity.standard,
    appBarTheme: AppBarTheme(
      backgroundColor: zemin,
      foregroundColor: ana,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: yazi.titleLarge,
    ),
    cardTheme: CardThemeData(
      color: kart,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: kenar),
      ),
    ),
    dividerTheme: DividerThemeData(color: kenar, space: 1, thickness: 1),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(44, 52),
        shape: kose,
        textStyle: yazi.labelLarge,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(44, 48),
        shape: kose,
        side: BorderSide(color: kenar),
        foregroundColor: ana,
        textStyle: yazi.labelLarge,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(minimumSize: const Size(44, 44)),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(minimumSize: const Size(44, 44)),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      side: BorderSide(color: kenar),
      labelStyle: yazi.labelMedium,
      backgroundColor: kart,
      selectedColor: etkilesim.withValues(alpha: koyu ? 0.35 : 0.14),
      showCheckmark: false,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: kart,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: kenar),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: kenar),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: etkilesim, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        minimumSize: const Size(44, 44),
        selectedBackgroundColor: etkilesim.withValues(
          alpha: koyu ? 0.35 : 0.14,
        ),
        selectedForegroundColor: koyu ? Colors.white : const Color(0xFF2B44B0),
        foregroundColor: ana,
        side: BorderSide(color: kenar),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: kart,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
    ),
    dialogTheme: DialogThemeData(backgroundColor: kart, shape: kose),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    listTileTheme: ListTileThemeData(
      minTileHeight: 52,
      iconColor: ikincil,
      shape: kose,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? Colors.white : null,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? etkilesim : null,
      ),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: vurgu,
      linearTrackColor: kenar,
      circularTrackColor: kenar,
    ),
  );
}

/// Temadan sık kullanılan renkler.
extension TemaKisayol on BuildContext {
  ColorScheme get renk => Theme.of(this).colorScheme;
  TextTheme get yazi => Theme.of(this).textTheme;
  bool get koyuMu => Theme.of(this).brightness == Brightness.dark;
}
