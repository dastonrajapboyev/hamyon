// =============================================================================
// app_theme.dart - ILOVA TEMASI
// =============================================================================
// Tokenlarni `CupertinoThemeData`ga ulaymiz. Shundan keyin tayyor iOS
// widget'lari (CupertinoButton, nav bar, switch...) avtomatik brend rangini
// oladi. React'dagi <ThemeProvider theme={theme}> ga beriladigan obyekt.
// =============================================================================

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:hamyon/core/design_system/tokens/app_colors.dart';

abstract final class AppTheme {
  /// Yagona tema: light/dark farqi dinamik ranglarning o'zida.
  //
  // `brightness` berilmagan, shuning uchun tema tizim sozlamasiga
  // (telefon yoki brauzer dark mode) avtomatik ergashadi.
  // CSS'dagi `@media (prefers-color-scheme: dark)` ga o'xshash.
  static const CupertinoThemeData theme = CupertinoThemeData(
    primaryColor: AppColors.primary,
    scaffoldBackgroundColor: AppColors.background,
  );
}
