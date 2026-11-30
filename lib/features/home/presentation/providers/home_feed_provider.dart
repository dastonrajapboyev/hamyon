// =============================================================================
// home_feed_provider.dart - BOSH EKRAN RO'YXATI
// =============================================================================
// Ikki manbani birlashtiradi: joriy oy operatsiyalari + kategoriyalar.
// SQL'dagi JOIN'ni bu yerda Dart'da qilamiz: kategoriyalar soni kichik
// (o'nlab), Map orqali qidirish O(1).
// =============================================================================

import 'package:hamyon/features/home/presentation/models/day_group.dart';
import 'package:hamyon/features/transactions/presentation/providers/transaction_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'home_feed_provider.g.dart';

@riverpod
AsyncValue<List<DayGroup>> homeFeed(Ref ref) {
  final transactions = ref.watch(selectedMonthTransactionsProvider);
  final categories = ref.watch(categoriesProvider());

  // Ikki `AsyncValue`ni bitta `switch`da birlashtiramiz (record pattern).
  // React Query'da `useQueries` natijalarini qo'lda birlashtirishga o'xshaydi.
  return switch ((transactions, categories)) {
    // Ikkalasi ham tayyor.
    (AsyncData(value: final txs), AsyncData(value: final cats)) => AsyncData(
      groupByDay(txs, {for (final c in cats) c.id: c}),
    ),
    // Biri xato bo'lsa - xato. `||` - "or-pattern": ikkala tarmoqda ham
    // bir xil nomli o'zgaruvchilar bo'lishi shart.
    (AsyncError(:final error, :final stackTrace), _) ||
    (
      _,
      AsyncError(:final error, :final stackTrace),
    ) => AsyncError(error, stackTrace),
    // Qolgan holatlar - hali yuklanmoqda.
    _ => const AsyncLoading(),
  };
}
