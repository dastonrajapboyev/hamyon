// =============================================================================
// month_summary_card.dart - OY BALANSI ("hero" kartochka) + TEZKOR AMALLAR
// =============================================================================
// Ekranning eng muhim qismi: bir qarashda "bu oy qancha qoldi?".
// Gradient fon kartochkani ro'yxatdan ajratib turadi, ichidagi hamma narsa
// oq rangda (gradient ustida o'qilishi uchun).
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
    final summary =
        ref.watch(currentMonthSummaryProvider).value ??
        TransactionSummary.empty;

    return Column(
      spacing: AppSpacing.md,
      children: [
        _HeroCard(monthName: formatMonthName(now), summary: summary),
        Row(
          spacing: AppSpacing.md,
          children: [
            Expanded(
              child: AppButton(
                label: 'Daromad',
                icon: CupertinoIcons.arrow_down_left,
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
                icon: CupertinoIcons.arrow_up_right,
                onPressed: () => showAddTransactionSheet(
                  context,
                  type: TransactionType.expense,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _HeroCard extends StatelessWidget {
  const new({required this.monthName, required this.summary});

  final String monthName;
  final TransactionSummary summary;

  // Gradient ustidagi ikkinchi darajali matn: oq, biroz shaffof.
  static final Color _muted = AppColors.onAccent.withValues(alpha: 0.75);

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.all(Radius.circular(24)),
        // CSS: `background: linear-gradient(135deg, start, end)`.
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.heroStart.resolveFrom(context),
            AppColors.heroEnd.resolveFrom(context),
          ],
        ),
        // Yumshoq rangli soya: kartochka fondan "ko'tarilib" turadi.
        boxShadow: [
          BoxShadow(
            color: AppColors.heroEnd
                .resolveFrom(context)
                .withValues(alpha: 0.28),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$monthName balansi',
              style: AppTypography.subheadline.copyWith(
                color: _muted,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            // `FittedBox` - matn sig'masa, kichraytiradi (juda katta summa
            // yoki tor ekran). CSS'dagi `font-size: clamp(...)` ga o'xshash.
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                formatMoney(summary.balance),
                style: AppTypography.amount.copyWith(
                  color: AppColors.onAccent,
                  letterSpacing: -0.8,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              spacing: AppSpacing.sm,
              children: [
                Expanded(
                  child: _Stat(
                    label: 'Daromad',
                    icon: CupertinoIcons.arrow_down_left,
                    amount: summary.income,
                  ),
                ),
                Expanded(
                  child: _Stat(
                    label: 'Xarajat',
                    icon: CupertinoIcons.arrow_up_right,
                    amount: summary.expense,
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

/// Gradient ustidagi shaffof "pill": ikonka + yozuv + summa.
class _Stat extends StatelessWidget {
  const new({required this.label, required this.icon, required this.amount});

  final String label;
  final IconData icon;
  final Money amount;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        // Oq rang 15% shaffoflikda: gradient ko'rinib turadi
        // (CSS: `background: rgb(255 255 255 / 0.15)`).
        color: AppColors.onAccent.withValues(alpha: 0.15),
        borderRadius: const BorderRadius.all(Radius.circular(14)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          spacing: AppSpacing.sm,
          children: [
            Icon(icon, size: 18, color: AppColors.onAccent),
            // `Expanded` - qolgan kenglik matnga. Usiz uzun summa
            // ekrandan chiqib ketadi (overflow).
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: AppTypography.caption.copyWith(
                      color: _HeroCard._muted,
                    ),
                  ),
                  Text(
                    formatMoney(amount, sign: MoneySign.never),
                    style: AppTypography.subheadline.copyWith(
                      color: AppColors.onAccent,
                      fontWeight: FontWeight.w600,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
