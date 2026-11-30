// =============================================================================
// app_theme.dart - ILOVA TEMASI
// =============================================================================
// Tokenlarni `CupertinoThemeData`ga ulaymiz. Shundan keyin tayyor iOS
// widget'lari (CupertinoButton, nav bar, tab bar, text field, picker...)
// avtomatik brend rangi va shriftini oladi. React'dagi
// <ThemeProvider theme={theme}> ga beriladigan obyekt.
// =============================================================================

import 'package:cupertino_ui/cupertino_ui.dart';
// `kIsWeb` - web'da kompilyatsiya qilinganda `true` (compile-time const).
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:hamyon/core/design_system/tokens/app_colors.dart';

abstract final class AppTheme {
  /// Ilovaning shrifti (pubspec.yaml -> fonts -> family).
  static const String fontFamily = 'Inter';

  /// Yagona tema: light/dark farqi dinamik ranglarning o'zida.
  //
  // `brightness` berilmagan: tema tizim sozlamasiga (telefon yoki brauzer
  // dark mode) avtomatik ergashadi. CSS'dagi `prefers-color-scheme`.
  //
  // `static final` (const emas): matn uslublarini standart uslublardan
  // `copyWith` bilan yasaymiz, bu esa runtime'da hisoblanadi.
  static final CupertinoThemeData theme = CupertinoThemeData(
    primaryColor: AppColors.primary,
    scaffoldBackgroundColor: AppColors.background,
    // Telefonda iOS'dagidek shaffof + blur, web'da noshaffof (tezlik uchun).
    barBackgroundColor: kIsWeb ? AppColors.barOpaque : AppColors.bar,
    textTheme: _textTheme(),
  );

  // Nega har bir uslubni alohida? `CupertinoTextThemeData`dagi har bir
  // uslubning (nav bar sarlavhasi, tab yozuvi, picker...) o'z shrifti bor.
  // Faqat `textStyle`ni o'zgartirsak, nav bar va tab bar eski shriftda
  // qolardi. Standart uslublarni olib, faqat SHRIFT va RANGni almashtiramiz:
  // o'lcham, qalinlik va harf oralig'i iOS'dagidek qoladi.
  static CupertinoTextThemeData _textTheme() {
    const base = CupertinoTextThemeData(primaryColor: AppColors.primary);

    TextStyle withFont(TextStyle style) =>
        style.copyWith(fontFamily: fontFamily);
    TextStyle body(TextStyle style) =>
        withFont(style).copyWith(color: AppColors.textPrimary);

    return CupertinoTextThemeData(
      primaryColor: AppColors.primary,
      textStyle: body(base.textStyle),
      actionTextStyle: withFont(base.actionTextStyle),
      actionSmallTextStyle: withFont(base.actionSmallTextStyle),
      tabLabelTextStyle: withFont(base.tabLabelTextStyle),
      navTitleTextStyle: body(base.navTitleTextStyle),
      navLargeTitleTextStyle: body(base.navLargeTitleTextStyle)
          .copyWith(letterSpacing: -0.6),
      navActionTextStyle: withFont(base.navActionTextStyle),
      pickerTextStyle: body(base.pickerTextStyle),
      dateTimePickerTextStyle: body(base.dateTimePickerTextStyle),
    );
  }
}
