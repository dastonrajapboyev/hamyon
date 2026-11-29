// =============================================================================
// app_typography.dart - TIPOGRAFIYA TOKENLARI
// =============================================================================
// Apple Human Interface Guidelines'dagi matn uslublari (Large Title, Body,
// Footnote...). O'lcham va harf oralig'i (letterSpacing) HIG'dan olingan.
//
// MUHIM: bu uslublarda RANG YO'Q. Rang `DefaultTextStyle`dan (temadan)
// meros bo'lib keladi va dark rejimda o'zi o'zgaradi. Kerak bo'lsa:
//   AppTypography.body.copyWith(
//     color: AppColors.textSecondary.resolveFrom(context),
//   )
// CSS'dagi `color: inherit` bilan bir xil mantiq.
// =============================================================================

import 'package:cupertino_ui/cupertino_ui.dart';

/// iOS matn uslublari.
abstract final class AppTypography {
  static const TextStyle largeTitle = TextStyle(
    fontSize: 34,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.37,
  );

  static const TextStyle title1 = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.36,
  );

  static const TextStyle title2 = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.35,
  );

  static const TextStyle headline = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.41,
  );

  static const TextStyle body = TextStyle(fontSize: 17, letterSpacing: -0.41);

  static const TextStyle subheadline = TextStyle(
    fontSize: 15,
    letterSpacing: -0.24,
  );

  static const TextStyle footnote = TextStyle(
    fontSize: 13,
    letterSpacing: -0.08,
  );

  static const TextStyle caption = TextStyle(fontSize: 12);

  /// Pul summalari uchun katta raqamlar.
  //
  // `tabularFigures` - hamma raqamlar bir xil kenglikda bo'ladi
  // (CSS'dagi `font-variant-numeric: tabular-nums`). Summa o'zgarganda
  // matn "sakramaydi", ustunlarda raqamlar tekis turadi.
  static const TextStyle amount = TextStyle(
    fontSize: 34,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.37,
    fontFeatures: [FontFeature.tabularFigures()],
  );
}
