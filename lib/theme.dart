import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'brand/motion.dart';

/// ألوان هوية وصلة (من الملف البصري).
class W {
  static const ink = Color(0xFF333333);
  static const grey = Color(0xFF565756);
  static const purple = Color(0xFF5C3CB8);
  static const lavender = Color(0xFFA78ED8);
  static const teal = Color(0xFF20B9A8);
  static const yellow = Color(0xFFE2B64C);
  static const line = Color(0xFFCCCCCC);
  static const bg = Color(0xFFEAECF1);
  static const danger = Color(0xFFD64545);

  static const purpleDeep = Color(0xFF452A96);
  static const tealDeep = Color(0xFF12897C);
  static const yellowDeep = Color(0xFF8A6A12);

  static const purpleSoft = Color(0xFFE6DEF8);
  static const tealSoft = Color(0xFFD3F1ED);
  static const yellowSoft = Color(0xFFF8EBC8);
  static const dangerSoft = Color(0xFFFADCDC);
  static const greySoft = Color(0xFFF3F4F7);
}

/// الطبقة السفلية لكل لون (مثل حرف W البنفسجي الفاتح خلف المشبك في الشعار).
Color layerOf(Color c) {
  if (c == W.purple) return W.lavender;
  if (c == W.teal) return W.tealDeep;
  if (c == W.yellow) return const Color(0xFFC0952C);
  if (c == W.danger) return const Color(0xFFA83434);
  if (c == Colors.white) return W.lavender;
  return Color.lerp(c, Colors.black, 0.28)!;
}

/// أنماط النصوص — Readex Pro بأوزان عريضة مثل الهوية.
class T {
  static const display = TextStyle(fontSize: 30, fontWeight: FontWeight.w700, color: W.ink, height: 1.25);
  static const h1 = TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: W.ink, height: 1.3);
  static const h2 = TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: W.ink, height: 1.35);
  static const h3 = TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600, color: W.ink, height: 1.4);
  static const body = TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: W.ink, height: 1.6);
  static const small = TextStyle(fontSize: 12.5, fontWeight: FontWeight.w400, color: W.grey, height: 1.5);
  static const label = TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: W.grey, height: 1.4);
}

const String kFont = 'ReadexPro';
const List<String> kFontFallback = ['ReadexProLatin'];

ThemeData buildTheme() {
  OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(18),
    borderSide: BorderSide(color: c, width: w),
  );

  const transitions = PageTransitionsTheme(
    builders: {
      TargetPlatform.android: WslaPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.macOS: WslaPageTransitionsBuilder(),
      TargetPlatform.linux: WslaPageTransitionsBuilder(),
      TargetPlatform.windows: WslaPageTransitionsBuilder(),
      TargetPlatform.fuchsia: WslaPageTransitionsBuilder(),
    },
  );

  return ThemeData(
    useMaterial3: true,
    fontFamily: kFont,
    fontFamilyFallback: kFontFallback,
    scaffoldBackgroundColor: W.bg,
    pageTransitionsTheme: transitions,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    colorScheme: ColorScheme.fromSeed(
      seedColor: W.purple,
      primary: W.purple,
      secondary: W.teal,
      tertiary: W.yellow,
      surface: Colors.white,
      error: W.danger,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: W.bg,
      foregroundColor: W.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        fontFamily: kFont,
        fontFamilyFallback: kFontFallback,
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: W.ink,
      ),
    ),
    actionIconTheme: ActionIconThemeData(
      backButtonIconBuilder: (context) => Container(
        width: 40,
        height: 40,
        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
        child: const Icon(Icons.arrow_back_rounded, color: W.purple, size: 22),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      hintStyle: const TextStyle(color: Color(0xFFADAFB6), fontSize: 14),
      border: border(Colors.transparent),
      enabledBorder: border(Colors.transparent),
      disabledBorder: border(Colors.transparent),
      focusedBorder: border(W.purple, 2),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: W.purple,
        textStyle: const TextStyle(
          fontFamily: kFont,
          fontFamilyFallback: kFontFallback,
          fontWeight: FontWeight.w700,
          fontSize: 14,
        ),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: Colors.white,
      selectedColor: W.purple,
      side: BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(99)),
      showCheckmark: false,
      labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    ),
    checkboxTheme: CheckboxThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      side: const BorderSide(color: W.lavender, width: 2),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.all(Colors.white),
      trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? W.purple : W.line),
      trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: W.ink,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      contentTextStyle: const TextStyle(
        fontFamily: kFont,
        fontFamilyFallback: kFontFallback,
        color: Colors.white,
        fontWeight: FontWeight.w500,
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.white,
      showDragHandle: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      textStyle: const TextStyle(fontFamily: kFont, fontFamilyFallback: kFontFallback, color: W.ink, fontSize: 14),
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: Colors.white,
      headerBackgroundColor: W.purple,
      headerForegroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
    ),
    dividerTheme: const DividerThemeData(color: Color(0xFFEDEEF2), thickness: 1, space: 1),
  );
}
