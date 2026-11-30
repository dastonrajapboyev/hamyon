// =============================================================================
// database_debug_section.dart - BAZANI "JONLI" KO'RISH (faqat debug)
// =============================================================================
// 6-dars namunasi: provider'lar orqali bazadan o'qish va yozish.
// "Namuna xarajat qo'shish" bosilganda bazaga yozuv tushadi, Stream yangi
// qiymat beradi va sonlar O'ZI yangilanadi: hech qanday setState/refetch yo'q.
// Sahifani yangilasangiz (F5) ham ma'lumot saqlanib qoladi: bu haqiqiy baza.
// =============================================================================

import 'dart:math';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hamyon/core/design_system/design_system.dart';
import 'package:hamyon/core/domain/money.dart';
import 'package:hamyon/features/transactions/domain/entities/transaction_type.dart';
import 'package:hamyon/features/transactions/presentation/providers/transaction_providers.dart';
import 'package:hamyon/features/transactions/presentation/providers/transactions_controller.dart';

class DatabaseDebugSection extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // `ref.watch` - qiymatni oladi VA tinglaydi: o'zgarsa widget qayta
    // chiziladi. React'dagi `const data = useQuery(...)` ga o'xshash.
    final categories = ref.watch(
      categoriesProvider(type: TransactionType.expense),
    );
    final summary = ref.watch(selectedMonthSummaryProvider);
    final isSaving = ref.watch(transactionsControllerProvider).isLoading;

    return AppSection(
      header: 'Debug: baza',
      footer:
          "Faqat debug build'da ko'rinadi. Sahifani yangilasangiz ham "
          "ma'lumot saqlanib qoladi.",
      children: [
        CupertinoListTile(
          title: const Text('Xarajat kategoriyalari'),
          // `AsyncValue` - sealed class. Dart 3 `switch` pattern'i bilan
          // har bir holatni ochamiz (TS'dagi discriminated union'ni
          // `switch (x.status)` bilan ochishga o'xshaydi).
          additionalInfo: Text(switch (categories) {
            AsyncData(:final value) => '${value.length}',
            AsyncError() => 'xato',
            _ => '…',
          }),
        ),
        CupertinoListTile(
          title: const Text('Shu oy operatsiyalari'),
          additionalInfo: Text(switch (summary) {
            AsyncData(:final value) => '${value.count}',
            AsyncError() => 'xato',
            _ => '…',
          }),
        ),
        CupertinoListTile(
          title: const Text('Shu oy balansi'),
          additionalInfo: Text(switch (summary) {
            // Vaqtinchalik oddiy format. Chiroyli format 7-darsda.
            AsyncData(:final value) =>
              "${value.balance.minorUnits ~/ Money.minorPerMajor} so'm",
            AsyncError() => 'xato',
            _ => '…',
          }),
        ),
        CupertinoListTile(
          leading: const Icon(CupertinoIcons.add_circled_solid),
          title: const Text("Namuna xarajat qo'shish"),
          trailing: isSaving ? const CupertinoActivityIndicator() : null,
          // Saqlanayotganda qayta bosib bo'lmaydi (double submit himoyasi).
          onTap: isSaving ? null : () => _addSample(context, ref),
        ),
      ],
    );
  }

  Future<void> _addSample(BuildContext context, WidgetRef ref) async {
    // `.value` - ma'lumot bo'lsa ro'yxat, bo'lmasa null.
    final categories = ref
        .read(categoriesProvider(type: TransactionType.expense))
        .value;
    if (categories == null || categories.isEmpty) return;

    final random = Random();
    final category = categories[random.nextInt(categories.length)];

    try {
      // `ref.read(provider.notifier)` - controller obyektining o'zi
      // (state emas). Zustand'dagi `useStore.getState().add(...)`.
      await ref
          .read(transactionsControllerProvider.notifier)
          .add(
            type: TransactionType.expense,
            // 10 000 - 200 000 so'm oralig'ida, mingga yaxlitlangan.
            amount: Money.fromMajor((random.nextInt(191) + 10) * 1000),
            categoryId: category.id,
            note: 'Namuna',
          );
    } on Object catch (error) {
      // `await`dan keyin widget ekrandan olib tashlangan bo'lishi mumkin.
      // React'dagi "unmounted komponentda setState" muammosining oldini
      // olish: `context.mounted` tekshiriladi.
      if (!context.mounted) return;
      await showCupertinoDialog<void>(
        context: context,
        builder: (context) => CupertinoAlertDialog(
          title: const Text("Saqlab bo'lmadi"),
          content: Text('$error'),
          actions: [
            CupertinoDialogAction(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }
}
