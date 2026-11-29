// =============================================================================
// month_summary_card.dart - OY BALANSI KARTOCHKASI
// =============================================================================

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hamyon/core/design_system/design_system.dart';
import 'package:hamyon/core/domain/money.dart';
import 'package:hamyon/core/formatting/date_format.dart';
import 'package:hamyon/core/formatting/money_format.dart';
import 'package:hamyon/core/providers/core_providers.dart';
import 'package:hamyon/features/transactions/domain/entities/transaction_summary.dart';
import 'package:hamyon/features/transactions/domain/entities/transaction_type.dart';
import 'package:hamyon/features/transactions/presentation/add_transaction/add_transaction_sheet.dart';
import 'package:hamyon/features/transactions/presentation/providers/transaction_providers.dart';

class MonthSummaryCard extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(clockProvider)();
    // Yuklanayotganda yoki xato bo'lsa - nol qiymatlar. Kartochka "sakramaydi":
    // bir xil o'lchamda qoladi, faqat raqamlar yangilanadi.
    // `.value` - ma'lumot bo'lsa qiymat, bo'lmasa null; `??` - default.
    final summary =
        ref.watch(currentMonthSummaryProvider).value ??
        TransactionSummary.empty;
    final secondary = AppColors.textSecondary.resolveFrom(context);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${formatMonthName(now)} balansi',
            style: AppTypography.subheadline.copyWith(color: secondary),
          ),
          const SizedBox(height: AppSpacing.xs),
          // `FittedBox` - matn sig'masa, kichraytiradi (juda katta summa
          // yoki tor ekran). CSS'dagi `font-size: clamp(...)` ga o'xshash.
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatMoney(summary.balance),
              style: AppTypography.amount,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            spacing: AppSpacing.md,
            children: [
              Expanded(
                child: _Stat(
                  label: 'Daromad',
                  icon: CupertinoIcons.arrow_down_left,
                  color: AppColors.income,
                  amount: summary.income,
                ),
              ),
              Expanded(
                child: _Stat(
                  label: 'Xarajat',
                  icon: CupertinoIcons.arrow_up_right,
                  color: AppColors.expense,
                  amount: summary.expense,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          // 8-dars: tugmalar formani ochadi. Natijani (`id`) kutish shart
          // emas: saqlangan operatsiya Stream orqali ro'yxatga o'zi tushadi.
          Row(
            spacing: AppSpacing.md,
            children: [
              Expanded(
                child: AppButton(
                  label: 'Daromad',
                  icon: CupertinoIcons.add,
                  variant: AppButtonVariant.secondary,
                  onPressed: () => showAddTransactionSheet(
                    context,
                    type: TransactionType.income,
                  ),
                ),
              ),
              Expanded(
                child: AppButton(
                  label: 'Xarajat',
                  icon: CupertinoIcons.add,
                  onPressed: () => showAddTransactionSheet(
                    context,
                    type: TransactionType.expense,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const new({
    required this.label,
    required this.icon,
    required this.color,
    required this.amount,
  });

  final String label;
  final IconData icon;
  final CupertinoDynamicColor color;
  final Money amount;

  @override
  Widget build(BuildContext context) {
    final resolved = color.resolveFrom(context);

    return Row(
      spacing: AppSpacing.sm,
      children: [
        AppIconBadge(icon: icon, color: resolved, size: 32),
        // `Expanded` - qolgan kenglik matnga. Usiz uzun summa
        // ekrandan chiqib ketadi (overflow).
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTypography.footnote.copyWith(
                  color: AppColors.textSecondary.resolveFrom(context),
                ),
              ),
              Text(
                formatMoney(amount, sign: MoneySign.never),
                style: AppTypography.headline.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
