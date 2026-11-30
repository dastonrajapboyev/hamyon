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

/// Ekran o'lchamiga bog'liq qarorlar (CSS media query'lardagi breakpoint'lar).
abstract final class AppLayout {
  /// Kontent shu kenglikdan oshmaydi: desktop'da ham ro'yxatlar o'qishga
  /// qulay kenglikda qoladi. CSS: `max-width: 600px; margin: 0 auto`.
  static const double maxContentWidth = 600;

  /// Shundan keng ekranda (planshet, desktop) formalar pastdan chiqadigan
  /// sheet emas, markazdagi oyna bo'lib ochiladi (iPad'dagi "form sheet").
  static const double wideBreakpoint = 700;

  /// Keng ekrandagi oyna o'lchami.
  static const double dialogMaxWidth = 520;
  static const double dialogMaxHeight = 760;

  static bool isWide(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= wideBreakpoint;
}

/// Burchak radiuslari.
abstract final class AppRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;

  // `BorderRadius` ham `const` bo'la oladi, shuning uchun tayyor
  // obyektlarni ham token qilib saqlaymiz.
  // CSS'dagi `border-radius: 16px`.
  static const BorderRadius card = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius badge = BorderRadius.all(Radius.circular(7));
  static const BorderRadius button = BorderRadius.all(Radius.circular(14));
  static const BorderRadius dialog = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius sheetTop = BorderRadius.vertical(
    top: Radius.circular(xl),
  );
}
