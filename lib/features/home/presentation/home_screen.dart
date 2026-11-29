// =============================================================================
// home_screen.dart - BOSH EKRAN (vaqtinchalik design system namunasi)
// =============================================================================
// 2-darsda bu ekran design system komponentlarini ko'rsatadi.
// Ma'lumotlar soxta (hardcode). 7-darsda haqiqiy bosh ekranga aylanadi.
// =============================================================================

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:hamyon/core/design_system/design_system.dart';

class HomeScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          const CupertinoSliverNavigationBar(largeTitle: Text('Hamyon')),

          // Oddiy (sliver bo'lmagan) widget'ni sliver ro'yxatiga qo'yish
          // uchun `SliverToBoxAdapter` kerak.
          const SliverToBoxAdapter(child: _BalanceCard()),

          SliverToBoxAdapter(
            child: AppSection(
              header: 'Oxirgi xarajatlar',
              footer: "Namuna ma'lumotlar. 7-darsda bazadan olinadi.",
              children: [
                _demoTile(
                  context,
                  icon: CupertinoIcons.cart_fill,
                  color: CupertinoColors.systemOrange,
                  title: 'Oziq-ovqat',
                  amount: '−245 000',
                ),
                _demoTile(
                  context,
                  icon: CupertinoIcons.car_fill,
                  color: CupertinoColors.systemBlue,
                  title: 'Transport',
                  amount: '−32 000',
                ),
                _demoTile(
                  context,
                  icon: CupertinoIcons.heart_fill,
                  color: CupertinoColors.systemPink,
                  title: "Sog'liq",
                  amount: '−120 000',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Kichik takrorlanuvchi bo'lak uchun private metod yetarli.
  // Katta yoki o'z state'iga ega bo'lsa, alohida widget class qilinadi
  // (pastdagi `_BalanceCard` kabi): Flutter uni alohida qayta chiza oladi.
  Widget _demoTile(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String title,
    required String amount,
  }) {
    return CupertinoListTile(
      leading: AppIconBadge(icon: icon, color: color),
      title: Text(title),
      additionalInfo: Text(
        amount,
        style: TextStyle(color: AppColors.expense.resolveFrom(context)),
      ),
      trailing: const CupertinoListTileChevron(),
      onTap: () {},
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final secondary = AppColors.textSecondary.resolveFrom(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenHorizontal,
        AppSpacing.sm,
        AppSpacing.screenHorizontal,
        0,
      ),
      child: AppCard(
        child: Column(
          // Bolalarni chapga tekislaydi (CSS `align-items: flex-start`).
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Joriy balans',
              style: AppTypography.subheadline.copyWith(color: secondary),
            ),
            const SizedBox(height: AppSpacing.xs),
            const Text("4 250 000 so'm", style: AppTypography.amount),
            const SizedBox(height: AppSpacing.lg),
            Row(
              spacing: AppSpacing.md,
              children: [
                // `Expanded` - qolgan joyni teng bo'lib oladi (CSS `flex: 1`).
                Expanded(
                  child: AppButton(
                    label: 'Daromad',
                    icon: CupertinoIcons.arrow_down_left,
                    variant: AppButtonVariant.secondary,
                    onPressed: () {},
                  ),
                ),
                Expanded(
                  child: AppButton(
                    label: 'Xarajat',
                    icon: CupertinoIcons.arrow_up_right,
                    onPressed: () {},
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
