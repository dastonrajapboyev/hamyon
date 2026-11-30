// =============================================================================
// transaction_providers.dart - UI UCHUN O'QISH (QUERY) PROVIDER'LARI
// =============================================================================
// React Query bilan solishtirish:
//   const { data, isLoading, error } = useQuery({ queryKey: [...], queryFn })
//   final AsyncValue<List<Category>> cats = ref.watch(categoriesProvider());
//
// Farqi: bizning so'rovlar Stream. Bazada o'zgarish bo'lsa, provider yangi
// qiymat oladi va uni `watch` qilgan widget'lar o'zi qayta chiziladi.
// `invalidateQueries` ham, `refetch` ham kerak emas.
// =============================================================================

import 'package:hamyon/core/domain/clock.dart';
import 'package:hamyon/core/providers/core_providers.dart';
import 'package:hamyon/features/transactions/data/repository_providers.dart';
import 'package:hamyon/features/transactions/domain/entities/category.dart';
import 'package:hamyon/features/transactions/domain/entities/transaction.dart';
import 'package:hamyon/features/transactions/domain/entities/transaction_summary.dart';
import 'package:hamyon/features/transactions/domain/entities/transaction_type.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'transaction_providers.g.dart';

/// Kategoriyalar (ixtiyoriy tur bo'yicha filtr).
//
// Parametrli provider = "family". Har bir parametr qiymati uchun alohida
// kesh: `categoriesProvider(type: expense)` va `categoriesProvider()` -
// ikki xil provider. React Query'da `queryKey: ['categories', type]`.
@riverpod
Stream<List<Category>> categories(Ref ref, {TransactionType? type}) =>
    ref.watch(categoryRepositoryProvider).watchAll(type: type);

/// Bosh ekranda ko'rsatilayotgan oy: oyning 1-kuni, 00:00, lokal vaqtda.
//
// `@riverpod class` - o'zgaradigan holat (React'dagi `useState`, lekin
// global: hero kartochka va ro'yxat bir xil oyni ko'radi). Boshlang'ich
// qiymat - joriy oy.
@riverpod
class SelectedMonth extends _$SelectedMonth {
  @override
  DateTime build() => _currentMonth();

  DateTime _currentMonth() => monthRangeOf(ref.read(clockProvider)()).start;

  /// Kelajakdagi oyga o'tib bo'lmaydi (u yerda hali hech narsa yo'q).
  bool get canGoNext => state.isBefore(_currentMonth());

  bool get isCurrent => !canGoNext;

  // `DateTime(2026, 0)` -> Dart o'zi `2025-12-01` ga aylantiradi.
  void previous() => state = DateTime(state.year, state.month - 1);

  void next() {
    if (canGoNext) state = DateTime(state.year, state.month + 1);
  }

  void goToCurrent() => state = _currentMonth();
}

/// Tanlangan oydagi operatsiyalar (yangisi birinchi).
@riverpod
Stream<List<Transaction>> selectedMonthTransactions(Ref ref) {
  final month = monthRangeOf(ref.watch(selectedMonthProvider));
  return ref
      .watch(transactionRepositoryProvider)
      .watchAll(from: month.start, to: month.end);
}

/// Tanlangan oy hisobi: daromad, xarajat, balans.
//
// "Derived state" - boshqa provider'dan hisoblanadi. React'dagi
// `useMemo(() => summarize(data), [data])` ga o'xshaydi, lekin natija
// keshlanadi va bir nechta widget o'rtasida bo'lishiladi.
//
// `whenData` - `AsyncValue` ichidagi ma'lumotni aylantiradi, loading va
// error holatlari o'zgarishsiz o'tadi (Promise'dagi `.then` ga o'xshash).
@riverpod
AsyncValue<TransactionSummary> selectedMonthSummary(Ref ref) => ref
    .watch(selectedMonthTransactionsProvider)
    .whenData(TransactionSummary.fromTransactions);
