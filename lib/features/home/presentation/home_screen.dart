// =============================================================================
// home_screen.dart - BOSH EKRAN
// =============================================================================
// Yuqorida oy balansi, pastda joriy oy operatsiyalari (kun bo'yicha).
// Hamma ma'lumot bazadan Stream orqali keladi: boshqa joyda (Sozlamalar
// debug bo'limi, 8-darsdagi forma) operatsiya qo'shilsa, bu ekran o'zi
// yangilanadi.
// =============================================================================

import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hamyon/core/design_system/design_system.dart';
import 'package:hamyon/core/formatting/date_format.dart';
import 'package:hamyon/core/formatting/money_format.dart';
import 'package:hamyon/core/providers/core_providers.dart';
import 'package:hamyon/features/home/presentation/models/day_group.dart';
import 'package:hamyon/features/home/presentation/providers/home_feed_provider.dart';
import 'package:hamyon/features/home/presentation/widgets/month_summary_card.dart';
import 'package:hamyon/features/home/presentation/widgets/transaction_tile.dart';
import 'package:hamyon/features/transactions/domain/entities/transaction.dart';
import 'package:hamyon/features/transactions/domain/entities/transaction_type.dart';
import 'package:hamyon/features/transactions/presentation/add_transaction/add_transaction_sheet.dart';
import 'package:hamyon/features/transactions/presentation/providers/transactions_controller.dart';
import 'package:hamyon/features/transactions/presentation/undo_delete.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  // Surib o'chirilgan, lekin baza Stream'i hali yangilanmagan qatorlar.
  //
  // Nega kerak? `Dismissible` surilgandan keyin qator DARHOL daraxtdan
  // chiqishini talab qiladi, aks holda xato beradi. Baza esa asinxron:
  // yangi ro'yxat bir necha millisekunddan keyin keladi. Shu oraliqda
  // qatorni o'zimiz yashiramiz - "optimistic update" (React Query'dagi
  // `onMutate` bilan keshni oldindan yangilashga o'xshaydi).
  final _pendingDeletes = <String>{};

  Future<void> _deleteBySwipe(Transaction transaction) async {
    setState(() => _pendingDeletes.add(transaction.id));
    unawaited(HapticFeedback.mediumImpact());
    await ref
        .read(transactionsControllerProvider.notifier)
        .delete(transaction.id);
    if (!mounted) return;
    // Surishdan keyin "Ishonchingiz komilmi?" deb so'ramaymiz: buning
    // o'rniga 4 soniya "Qaytarish" imkoni.
    showDeletedToast(context, transaction);
  }

  /// Yashirilganlarni chiqarib tashlab, bo'sh qolgan kunlarni ham olib
  /// tashlaydi.
  List<DayGroup> _visible(List<DayGroup> groups) {
    // Stream'da endi yo'q bo'lgan ID'larni ro'yxatdan tozalaymiz: ular
    // bazadan o'chdi, yashirishning hojati qolmadi. Aks holda "Qaytarish"
    // bosilganda qator ko'rinmay qolardi.
    final present = {
      for (final group in groups)
        for (final item in group.items) item.transaction.id,
    };
    _pendingDeletes.retainAll(present);
    if (_pendingDeletes.isEmpty) return groups;

    return [
      for (final group in groups)
        if (group.items
                .where((item) => !_pendingDeletes.contains(item.transaction.id))
                .toList()
            case final items when items.isNotEmpty)
          DayGroup(day: group.day, items: items),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final feed = ref.watch(homeFeedProvider);
    // Yozish controller'i autoDispose: hech kim tinglamasa, `await`
    // o'rtasida yo'q qilinib ketishi mumkin (6-dars saboqi). Bosh ekran
    // doim tirik (IndexedStack), shuning uchun shu yerda tirik saqlaymiz.
    ref.listen(transactionsControllerProvider, (_, _) {});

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
          switch (feed.whenData(_visible)) {
            AsyncData(value: final groups) when groups.isEmpty =>
              const _EmptyFeed(),
            AsyncData(value: final groups) => _FeedList(
              groups: groups,
              onDelete: _deleteBySwipe,
            ),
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
  const new({required this.groups, required this.onDelete});

  final List<DayGroup> groups;
  final ValueChanged<Transaction> onDelete;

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
              // `Dismissible` - surib olib tashlanadigan element (iOS Mail,
              // Telegram'dagi chatni surish). `key` MAJBURIY va unikal:
              // Flutter qaysi yozuv surilganini aynan shu orqali biladi
              // (React'dagi `key={item.id}` bilan bir xil).
              Dismissible(
                key: ValueKey(item.transaction.id),
                // Faqat o'ngdan chapga (iOS odati).
                direction: DismissDirection.endToStart,
                background: const _DeleteBackground(),
                onDismissed: (_) => onDelete(item.transaction),
                child: TransactionTile(
                  item: item,
                  // Bosilsa - tahrirlash (o'chirish ham shu oynada).
                  onTap: () =>
                      showEditTransactionSheet(context, item.transaction),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Qator surilganda ostidan chiqadigan qizil fon.
class _DeleteBackground extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.expense.resolveFrom(context),
      child: const Align(
        alignment: Alignment.centerRight,
        child: Padding(
          padding: EdgeInsets.only(right: AppSpacing.xl),
          child: Icon(
            CupertinoIcons.trash_fill,
            color: AppColors.onAccent,
            semanticLabel: "O'chirish",
          ),
        ),
      ),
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
