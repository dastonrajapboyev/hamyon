// =============================================================================
// about_screen.dart - ILOVA HAQIDA (ichki sahifa)
// =============================================================================
// `/settings/about` manzili. Tab bar ko'rinib turadi, chunki sahifa
// Sozlamalar tabining O'Z stekiga qo'shilgan (butun ekranga emas).
// =============================================================================

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:hamyon/core/design_system/design_system.dart';

class AboutScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          // Orqaga tugmasini o'zimiz yozmaymiz: stekda oldingi sahifa
          // bo'lgani uchun nav bar uni o'zi qo'shadi.
          // `previousPageTitle` - tugma yonidagi matn ("< Sozlamalar").
          const CupertinoSliverNavigationBar(
            largeTitle: Text('Ilova haqida'),
            previousPageTitle: 'Sozlamalar',
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.xs,
                  children: [
                    const Text('Hamyon', style: AppTypography.title2),
                    Text(
                      'Shaxsiy xarajatlar hisobi. Flutter bilan yozilgan.',
                      style: AppTypography.subheadline.copyWith(
                        color: AppColors.textSecondary.resolveFrom(context),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
