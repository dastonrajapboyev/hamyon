// =============================================================================
// app_sheet.dart - ADAPTIV SHEET (telefonda pastdan, desktop'da markazda)
// =============================================================================
// iOS sheet'ida orqadagi ekran kichrayib, orqaga "ketadi". Telefonda bu
// chiroyli, lekin 1920px desktop oynasida butun sahifa kichrayib sakraydi
// va ortida katta bo'sh maydon ochiladi. iPad'da Apple ham boshqa uslub
// ishlatadi: "form sheet" - markazdagi oyna, ortidagi ekran faqat
// xiralashadi. Biz ham shunday qilamiz:
//
//   tor ekran  (< 700)  -> showCupertinoSheet (pastga surib yopiladi)
//   keng ekran (>= 700) -> markazdagi oyna (fonni bosish yoki Esc yopadi)
//
// Chaqiruvchi farqni bilmaydi: ikkalasida ham natija `pop(value)` bilan
// qaytadi. React'dagi responsive <Modal> / <Drawer> almashinuviga o'xshaydi
// (masalan, shadcn'dagi Dialog desktop'da, Drawer mobil'da).
// =============================================================================

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:hamyon/core/design_system/tokens/app_colors.dart';
import 'package:hamyon/core/design_system/tokens/app_spacing.dart';

/// Sheet kontentini quradi. `scrollController` faqat telefondagi sheet'da
/// bor (pastga surib yopish scroll bilan kelishib ishlashi uchun),
/// desktop oynasida `null`.
typedef AppSheetBuilder = Widget Function(
  BuildContext context,
  ScrollController? scrollController,
);

Future<T?> showAppSheet<T>({
  required BuildContext context,
  required AppSheetBuilder builder,
}) {
  if (!AppLayout.isWide(context)) {
    return showCupertinoSheet<T>(context: context, scrollableBuilder: builder);
  }

  // `showGeneralDialog` - eng "xom" dialog: o'lcham, fon, animatsiyani
  // o'zimiz beramiz (`widgets` kutubxonasida, Material'ga bog'liq emas).
  return showGeneralDialog<T>(
    context: context,
    // Fonni bosish yoki Esc - yopish (web/desktop odati).
    barrierDismissible: true,
    barrierLabel: 'Yopish',
    barrierColor: AppColors.scrim,
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (context, _, _) => SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppLayout.dialogMaxWidth,
              maxHeight: AppLayout.dialogMaxHeight,
            ),
            child: DecoratedBox(
              decoration: const BoxDecoration(
                borderRadius: AppRadius.dialog,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.shadow,
                    blurRadius: 40,
                    offset: Offset(0, 16),
                  ),
                ],
              ),
              // `ClipRRect` - ichidagi nav bar va ro'yxat burchakdan
              // chiqib ketmasin (CSS: `overflow: hidden`).
              child: ClipRRect(
                borderRadius: AppRadius.dialog,
                child: builder(context, null),
              ),
            ),
          ),
        ),
      ),
    ),
    // Ochilish: shaffoflik + ozgina kattalashish (0.96 -> 1).
    // CSS: `transition: opacity, transform` bilan `scale(.96)`dan.
    transitionBuilder: (context, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.96, end: 1).animate(curved),
          child: child,
        ),
      );
    },
  );
}
