// =============================================================================
// app_card.dart - KARTOCHKA
// =============================================================================
// Kulrang fon ustidagi oq (dark'da to'q kulrang) yumaloq blok.
// Bosh ekrandagi balans, statistika bloklari shu widget bilan quriladi.
// =============================================================================

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:hamyon/core/design_system/tokens/app_colors.dart';
import 'package:hamyon/core/design_system/tokens/app_spacing.dart';

class AppCard extends StatelessWidget {
  // Named parametrlar `{}` ichida - React'dagi props obyekti.
  // `required` - TS'dagi majburiy prop (`?` siz).
  // `this.padding = ...` - default qiymat (`padding = 16` destructuring).
  const new({
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.color,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  /// Berilmasa `AppColors.surface` ishlatiladi.
  //
  // `Color?` - nullable tip, TS'dagi `color?: Color`.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    // `DecoratedBox` + `Padding` - CSS'dagi `background`, `border-radius`,
    // `padding` ga ega <div>. `Container` ham shu ishni qiladi, lekin u
    // bir nechta widget'ning "kombayni"; aniq widget'lar yengilroq.
    return DecoratedBox(
      decoration: BoxDecoration(
        // `??` - TS'dagi kabi: chap tomon null bo'lsa, o'ng tomon olinadi.
        color: color ?? AppColors.surface.resolveFrom(context),
        borderRadius: AppRadius.card,
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}
