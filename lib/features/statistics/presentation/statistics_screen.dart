// =============================================================================
// statistics_screen.dart - STATISTIKA (vaqtinchalik)
// =============================================================================
// 13-darsda bu yerda grafiklar (fl_chart) bo'ladi.
// =============================================================================

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:hamyon/core/design_system/design_system.dart';

class StatisticsScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          const CupertinoSliverNavigationBar(largeTitle: Text('Statistika')),
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Text(
                "Grafiklar 13-darsda qo'shiladi",
                style: AppTypography.subheadline.copyWith(
                  color: AppColors.textSecondary.resolveFrom(context),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
