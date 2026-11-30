// =============================================================================
// home_screen.dart - BOSH EKRAN
// =============================================================================
// Yuqorida oy balansi, pastda joriy oy operatsiyalari (kun bo'yicha).
// Hamma ma'lumot bazadan Stream orqali keladi: boshqa joyda (Sozlamalar
// debug bo'limi, 8-darsdagi forma) operatsiya qo'shilsa, bu ekran o'zi
// yangilanadi.
// =============================================================================

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hamyon/core/design_system/design_system.dart';
import 'package:hamyon/core/formatting/date_format.dart';
import 'package:hamyon/core/formatting/money_format.dart';
import 'package:hamyon/core/providers/core_providers.dart';
import 'package:hamyon/features/home/presentation/models/day_group.dart';
import 'package:hamyon/features/home/presentation/providers/home_feed_provider.dart';
import 'package:hamyon/features/home/presentation/widgets/month_summary_card.dart';
import 'package:hamyon/features/home/presentation/widgets/transaction_tile.dart';
import 'package:hamyon/features/transactions/domain/entities/transaction_type.dart';
import 'package:hamyon/features/transactions/presentation/add_transaction/add_transaction_sheet.dart';

class HomeScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feed = ref.watch(homeFeedProvider);

    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          CupertinoSliverNavigationBar(
            largeTitle: const Text('Hamyon'),
            // O'ng yuqoridagi "+" - eng tez-tez ishlatiladigan amal (xarajat).
            trailing: CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () => showAddTransactionSheet(
                context,
                type: TransactionType.expense,
              ),
              child: const Icon(
                CupertinoIcons.add_circled_solid,
                semanticLabel: "Xarajat qo'shish",
              ),
            ),
          ),
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.screenHorizontal,
                AppSpacing.sm,
                AppSpacing.screenHorizontal,
                0,
              ),
              child: MonthSummaryCard(),
            ),
          ),
          // Holatga qarab boshqa sliver. Har bir tarmoq SLIVER qaytaradi.
          switch (feed) {
            AsyncData(value: final groups) when groups.isEmpty =>
              const _EmptyFeed(),
            AsyncData(value: final groups) => _FeedList(groups: groups),
            AsyncError(:final error) => _Message(text: 'Xatolik: $error'),
            _ => const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: CupertinoActivityIndicator()),
            ),
          },
        ],
      ),
    );
  }
}

class _FeedList extends ConsumerWidget {
  const new({required this.groups});

  final List<DayGroup> groups;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(clockProvider)();

    // `SliverList.builder` - faqat ekranda ko'rinadigan elementlarni
    // chizadi (lazy). React Native'dagi `FlatList` / web'dagi
    // virtualized list. 1000 ta operatsiya bo'lsa ham tez ishlaydi.
    return SliverList.builder(
      itemCount: groups.length,
      itemBuilder: (context, index) {
        final group = groups[index];
        return AppSection(
          dividerIndent: TransactionTile.dividerIndent,
          header:
              '${formatDayLabel(group.day, today: today)}  ·  '
              '${formatMoney(group.total, sign: MoneySign.always)}',
          children: [
            for (final item in group.items)
              // `key` - ro'yxat elementlari o'zgarganda Flutter qaysi
              // widget qaysi yozuvga tegishli ekanini bilsin. React'dagi
              // `key={item.id}` bilan aynan bir xil.
              TransactionTile(
                key: ValueKey(item.transaction.id),
                item: item,
                // Bosilsa - tahrirlash (o'chirish ham shu oynada).
                onTap: () =>
                    showEditTransactionSheet(context, item.transaction),
              ),
          ],
        );
      },
    );
  }
}

class _EmptyFeed extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final secondary = AppColors.textSecondary.resolveFrom(context);

    return SliverFillRemaining(
      hasScrollBody: false,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: AppSpacing.sm,
          children: [
            const AppIconBadge(
              icon: CupertinoIcons.tray,
              color: AppColors.primary,
              size: 64,
              style: AppIconBadgeStyle.tinted,
            ),
            const SizedBox(height: AppSpacing.sm),
            const Text(
              "Bu oyda hali operatsiya yo'q",
              style: AppTypography.headline,
              textAlign: TextAlign.center,
            ),
            Text(
              "Yuqoridagi tugmalar bilan birinchi operatsiyangizni qo'shing.",
              style: AppTypography.subheadline.copyWith(color: secondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const new({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Text(text, textAlign: TextAlign.center),
        ),
      ),
    );
  }
}
