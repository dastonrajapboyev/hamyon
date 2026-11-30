// =============================================================================
// app_section.dart - GURUHLANGAN RO'YXAT (iOS "inset grouped")
// =============================================================================
// iOS Settings ilovasidagi yumaloq burchakli bloklar. Ichida
// `CupertinoListTile`lar turadi, ular orasidagi chiziqlarni
// `CupertinoListSection` o'zi chizadi.
// =============================================================================

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:hamyon/core/design_system/tokens/app_colors.dart';
import 'package:hamyon/core/design_system/tokens/app_spacing.dart';
import 'package:hamyon/core/design_system/tokens/app_typography.dart';

class AppSection extends StatelessWidget {
  const new({
    required this.children,
    this.header,
    this.footer,
    this.dividerIndent,
    super.key,
  });

  /// Odatda `CupertinoListTile`lar.
  //
  // `List<Widget>` - React'dagi `children: ReactNode[]`.
  final List<Widget> children;

  /// Blok ustidagi kichik sarlavha.
  final String? header;

  /// Blok ostidagi izoh matni.
  final String? footer;

  /// Qatorlar orasidagi chiziq chap chetdan qancha ichkarida boshlansin.
  /// Berilmasa - iOS standarti (28px ikonkali qator uchun).
  /// Kattaroq ikonkali qatorlar (masalan, `TransactionTile`) o'z qiymatini
  /// beradi, shunda chiziq aynan matn boshidan boshlanadi.
  final double? dividerIndent;

  @override
  Widget build(BuildContext context) {
    // Field'ni lokal o'zgaruvchiga olamiz: Dart field'lar uchun
    // "null emas" degan xulosani (type promotion) qilmaydi, lokal
    // o'zgaruvchi uchun esa qiladi. TS'dagi narrowing bilan bir xil.
    final header = this.header;
    final footer = this.footer;

    final secondary = AppColors.textSecondary.resolveFrom(context);

    return CupertinoListSection.insetGrouped(
      // Tizim ranglari emas, o'zimizning tokenlar: kartochkalar (AppCard)
      // bilan bir xil sirt va radius, ilova bir butun ko'rinsin.
      backgroundColor: AppColors.background,
      decoration: BoxDecoration(
        color: AppColors.surface.resolveFrom(context),
        borderRadius: AppRadius.card,
      ),
      separatorColor: AppColors.separator.resolveFrom(context),
      // Chiziq boshi = dividerMargin + additionalDividerMargin. O'z
      // qiymatimizni berganda birinchisini 0 qilib, hammasini ikkinchisiga
      // beramiz: hisob-kitob bitta sonda bo'ladi.
      dividerMargin: dividerIndent == null ? 14 : 0,
      additionalDividerMargin: dividerIndent,
      header: header == null
          ? null
          : Text(
              header,
              style: AppTypography.footnote.copyWith(
                color: secondary,
                fontWeight: FontWeight.w600,
              ),
            ),
      footer: footer == null
          ? null
          : Text(footer, style: TextStyle(color: secondary)),
      children: children,
    );
  }
}
