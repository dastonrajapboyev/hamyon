// =============================================================================
// app_max_width.dart - KONTENTNI MARKAZDA, CHEKLANGAN KENGLIKDA USHLASH
// =============================================================================
// Keng ekranda (web desktop, planshet) ro'yxat qatorlari va tugmalar butun
// 1920px ga cho'zilib ketmasin. Atrofdagi bo'sh joy ilova foni bilan bir
// xil, shuning uchun chegara ko'rinmaydi. CSS'dagi:
//   .page { max-width: 600px; margin: 0 auto; }
// =============================================================================

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:hamyon/core/design_system/tokens/app_colors.dart';
import 'package:hamyon/core/design_system/tokens/app_spacing.dart';

class AppMaxWidth extends StatelessWidget {
  const new({
    required this.child,
    this.maxWidth = AppLayout.maxContentWidth,
    super.key,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.background.resolveFrom(context),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: child,
        ),
      ),
    );
  }
}
