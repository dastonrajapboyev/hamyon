// =============================================================================
// app_button.dart - TUGMA
// =============================================================================
// `CupertinoButton` ustidan yupqa qobiq (wrapper). Nega to'g'ridan-to'g'ri
// CupertinoButton emas?
//   1) Ilovada tugmalar bir xil ko'rinadi (variant'lar cheklangan).
//   2) Loading holati, ikonka joylashuvi bir joyda yoziladi.
//   3) Ertaga dizayn o'zgarsa, faqat shu fayl o'zgaradi.
// React'da shadcn/ui'dagi <Button variant="destructive" /> bilan bir xil.
// =============================================================================

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:hamyon/core/design_system/tokens/app_colors.dart';
import 'package:hamyon/core/design_system/tokens/app_spacing.dart';

/// Tugma turlari.
//
// Dart enum'lari TS'dagi string union (`'primary' | 'secondary'`) o'rnini
// bosadi, lekin xato yozib bo'lmaydi va `switch` hamma holatni tekshiradi.
enum AppButtonVariant {
  /// Asosiy harakat: to'ldirilgan (filled) tugma. Ekranda bitta bo'ladi.
  primary,

  /// Ikkinchi darajali harakat: och fonli (tinted) tugma.
  secondary,

  /// Xavfli harakat (o'chirish): qizil, och fonli.
  destructive,
}

class AppButton extends StatelessWidget {
  const new({
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.expand = false,
    super.key,
  });

  final String label;

  /// `null` bo'lsa tugma o'chirilgan (disabled) holatda bo'ladi.
  //
  // `VoidCallback` = TS'dagi `() => void`.
  // Flutter'da `disabled` prop'i yo'q: `onPressed: null` uning o'rnida.
  final VoidCallback? onPressed;

  final AppButtonVariant variant;
  final IconData? icon;

  /// `true` bo'lsa matn o'rnida spinner chiqadi va tugma bosilmaydi.
  final bool isLoading;

  /// `true` bo'lsa tugma butun kenglikni egallaydi (CSS `width: 100%`).
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final content = _buildContent();
    final onPressed = isLoading ? null : this.onPressed;

    // `switch` EXPRESSION (Dart 3) - qiymat qaytaradi, TS'dagi
    // obyekt-map yoki ternary zanjiri o'rnida. Enum'ning biror holati
    // qolib ketsa, kompilyator xato beradi (exhaustiveness).
    final Widget button = switch (variant) {
      AppButtonVariant.primary => CupertinoButton.filled(
        borderRadius: AppRadius.button,
        onPressed: onPressed,
        child: content,
      ),
      AppButtonVariant.secondary => CupertinoButton.tinted(
        borderRadius: AppRadius.button,
        onPressed: onPressed,
        child: content,
      ),
      AppButtonVariant.destructive => CupertinoButton.tinted(
        borderRadius: AppRadius.button,
        color: AppColors.expense,
        foregroundColor: AppColors.expense.resolveFrom(context),
        onPressed: onPressed,
        child: content,
      ),
    };

    // Kengaytirish kerak bo'lsa `SizedBox(width: double.infinity)`
    // ichiga o'raymiz: ota widget bergan butun kenglikni oladi.
    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }

  // `_` bilan boshlangan nom - PRIVATE (faqat shu fayl ichida ko'rinadi).
  // TS'dagi `private` yoki modulda export qilinmagan funksiya.
  Widget _buildContent() {
    if (isLoading) {
      return const CupertinoActivityIndicator();
    }

    final icon = this.icon;
    if (icon == null) {
      return Text(label);
    }

    // `Row` - gorizontal flex. `mainAxisSize.min` - faqat kerakli kenglik.
    return Row(
      mainAxisSize: MainAxisSize.min,
      // `spacing` - CSS'dagi `gap` (Flutter 3.27+).
      spacing: AppSpacing.sm,
      children: [
        Icon(icon, size: 20),
        // `Flexible` - uzun matn tugmadan chiqib ketmasin.
        Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
      ],
    );
  }
}
