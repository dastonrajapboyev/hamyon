// =============================================================================
// app_spacing.dart - JOY (SPACING) VA BURCHAK (RADIUS) TOKENLARI
// =============================================================================
// Hamma bo'shliqlar 4 ga karrali shkaladan olinadi (4pt grid).
// Tailwind'dagi `p-4`, `gap-2` shkalasi bilan bir xil g'oya: tasodifiy
// `13`, `17` kabi qiymatlar o'rniga cheklangan to'plam. Natijada UI
// "tartibli" ko'rinadi.
// =============================================================================

import 'package:cupertino_ui/cupertino_ui.dart';

/// Bo'shliq shkalasi (logical pixel).
abstract final class AppSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;

  /// Ekran chetidan kontentgacha standart masofa (iOS'da 16 yoki 20).
  static const double screenHorizontal = lg;
}

/// Burchak radiuslari.
abstract final class AppRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;

  // `BorderRadius` ham `const` bo'la oladi, shuning uchun tayyor
  // obyektlarni ham token qilib saqlaymiz.
  // CSS'dagi `border-radius: 16px`.
  static const BorderRadius card = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius badge = BorderRadius.all(Radius.circular(7));
  static const BorderRadius button = BorderRadius.all(Radius.circular(14));
}
