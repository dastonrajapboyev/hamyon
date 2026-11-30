// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transaction_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Kategoriyalar (ixtiyoriy tur bo'yicha filtr).
//
// Parametrli provider = "family". Har bir parametr qiymati uchun alohida
// kesh: `categoriesProvider(type: expense)` va `categoriesProvider()` -
// ikki xil provider. React Query'da `queryKey: ['categories', type]`.

@ProviderFor(categories)
final categoriesProvider = CategoriesFamily._();

/// Kategoriyalar (ixtiyoriy tur bo'yicha filtr).
//
// Parametrli provider = "family". Har bir parametr qiymati uchun alohida
// kesh: `categoriesProvider(type: expense)` va `categoriesProvider()` -
// ikki xil provider. React Query'da `queryKey: ['categories', type]`.

final class CategoriesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Category>>,
          List<Category>,
          Stream<List<Category>>
        >
    with $FutureModifier<List<Category>>, $StreamProvider<List<Category>> {
  /// Kategoriyalar (ixtiyoriy tur bo'yicha filtr).
  //
  // Parametrli provider = "family". Har bir parametr qiymati uchun alohida
  // kesh: `categoriesProvider(type: expense)` va `categoriesProvider()` -
  // ikki xil provider. React Query'da `queryKey: ['categories', type]`.
  CategoriesProvider._({
    required CategoriesFamily super.from,
    required TransactionType? super.argument,
  }) : super(
         retry: null,
         name: r'categoriesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$categoriesHash();

  @override
  String toString() {
    return r'categoriesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<Category>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Category>> create(Ref ref) {
    final argument = this.argument as TransactionType?;
    return categories(ref, type: argument);
  }

  @override
  bool operator ==(Object other) {
    return other is CategoriesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$categoriesHash() => r'74cc153e2b0ebf790f43756f477171c5a332c3f2';

/// Kategoriyalar (ixtiyoriy tur bo'yicha filtr).
//
// Parametrli provider = "family". Har bir parametr qiymati uchun alohida
// kesh: `categoriesProvider(type: expense)` va `categoriesProvider()` -
// ikki xil provider. React Query'da `queryKey: ['categories', type]`.

final class CategoriesFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<Category>>, TransactionType?> {
  CategoriesFamily._()
    : super(
        retry: null,
        name: r'categoriesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Kategoriyalar (ixtiyoriy tur bo'yicha filtr).
  //
  // Parametrli provider = "family". Har bir parametr qiymati uchun alohida
  // kesh: `categoriesProvider(type: expense)` va `categoriesProvider()` -
  // ikki xil provider. React Query'da `queryKey: ['categories', type]`.

  CategoriesProvider call({TransactionType? type}) =>
      CategoriesProvider._(argument: type, from: this);

  @override
  String toString() => r'categoriesProvider';
}

/// Bosh ekranda ko'rsatilayotgan oy: oyning 1-kuni, 00:00, lokal vaqtda.
//
// `@riverpod class` - o'zgaradigan holat (React'dagi `useState`, lekin
// global: hero kartochka va ro'yxat bir xil oyni ko'radi). Boshlang'ich
// qiymat - joriy oy.

@ProviderFor(SelectedMonth)
final selectedMonthProvider = SelectedMonthProvider._();

/// Bosh ekranda ko'rsatilayotgan oy: oyning 1-kuni, 00:00, lokal vaqtda.
//
// `@riverpod class` - o'zgaradigan holat (React'dagi `useState`, lekin
// global: hero kartochka va ro'yxat bir xil oyni ko'radi). Boshlang'ich
// qiymat - joriy oy.
final class SelectedMonthProvider
    extends $NotifierProvider<SelectedMonth, DateTime> {
  /// Bosh ekranda ko'rsatilayotgan oy: oyning 1-kuni, 00:00, lokal vaqtda.
  //
  // `@riverpod class` - o'zgaradigan holat (React'dagi `useState`, lekin
  // global: hero kartochka va ro'yxat bir xil oyni ko'radi). Boshlang'ich
  // qiymat - joriy oy.
  SelectedMonthProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'selectedMonthProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$selectedMonthHash();

  @$internal
  @override
  SelectedMonth create() => SelectedMonth();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DateTime value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DateTime>(value),
    );
  }
}

String _$selectedMonthHash() => r'ad5d52afd0bff7bbbd94cbbbc9677fb7f531f864';

/// Bosh ekranda ko'rsatilayotgan oy: oyning 1-kuni, 00:00, lokal vaqtda.
//
// `@riverpod class` - o'zgaradigan holat (React'dagi `useState`, lekin
// global: hero kartochka va ro'yxat bir xil oyni ko'radi). Boshlang'ich
// qiymat - joriy oy.

abstract class _$SelectedMonth extends $Notifier<DateTime> {
  DateTime build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<DateTime, DateTime>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<DateTime, DateTime>,
              DateTime,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Tanlangan oydagi operatsiyalar (yangisi birinchi).

@ProviderFor(selectedMonthTransactions)
final selectedMonthTransactionsProvider = SelectedMonthTransactionsProvider._();

/// Tanlangan oydagi operatsiyalar (yangisi birinchi).

final class SelectedMonthTransactionsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Transaction>>,
          List<Transaction>,
          Stream<List<Transaction>>
        >
    with
        $FutureModifier<List<Transaction>>,
        $StreamProvider<List<Transaction>> {
  /// Tanlangan oydagi operatsiyalar (yangisi birinchi).
  SelectedMonthTransactionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'selectedMonthTransactionsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$selectedMonthTransactionsHash();

  @$internal
  @override
  $StreamProviderElement<List<Transaction>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Transaction>> create(Ref ref) {
    return selectedMonthTransactions(ref);
  }
}

String _$selectedMonthTransactionsHash() =>
    r'f607e57dc3564b3693281d25eb272d02e238c399';

/// Tanlangan oy hisobi: daromad, xarajat, balans.
//
// "Derived state" - boshqa provider'dan hisoblanadi. React'dagi
// `useMemo(() => summarize(data), [data])` ga o'xshaydi, lekin natija
// keshlanadi va bir nechta widget o'rtasida bo'lishiladi.
//
// `whenData` - `AsyncValue` ichidagi ma'lumotni aylantiradi, loading va
// error holatlari o'zgarishsiz o'tadi (Promise'dagi `.then` ga o'xshash).

@ProviderFor(selectedMonthSummary)
final selectedMonthSummaryProvider = SelectedMonthSummaryProvider._();

/// Tanlangan oy hisobi: daromad, xarajat, balans.
//
// "Derived state" - boshqa provider'dan hisoblanadi. React'dagi
// `useMemo(() => summarize(data), [data])` ga o'xshaydi, lekin natija
// keshlanadi va bir nechta widget o'rtasida bo'lishiladi.
//
// `whenData` - `AsyncValue` ichidagi ma'lumotni aylantiradi, loading va
// error holatlari o'zgarishsiz o'tadi (Promise'dagi `.then` ga o'xshash).

final class SelectedMonthSummaryProvider
    extends
        $FunctionalProvider<
          AsyncValue<TransactionSummary>,
          AsyncValue<TransactionSummary>,
          AsyncValue<TransactionSummary>
        >
    with $Provider<AsyncValue<TransactionSummary>> {
  /// Tanlangan oy hisobi: daromad, xarajat, balans.
  //
  // "Derived state" - boshqa provider'dan hisoblanadi. React'dagi
  // `useMemo(() => summarize(data), [data])` ga o'xshaydi, lekin natija
  // keshlanadi va bir nechta widget o'rtasida bo'lishiladi.
  //
  // `whenData` - `AsyncValue` ichidagi ma'lumotni aylantiradi, loading va
  // error holatlari o'zgarishsiz o'tadi (Promise'dagi `.then` ga o'xshash).
  SelectedMonthSummaryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'selectedMonthSummaryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$selectedMonthSummaryHash();

  @$internal
  @override
  $ProviderElement<AsyncValue<TransactionSummary>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<TransactionSummary> create(Ref ref) {
    return selectedMonthSummary(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<TransactionSummary> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<TransactionSummary>>(
        value,
      ),
    );
  }
}

String _$selectedMonthSummaryHash() =>
    r'4ec54df15e7bc3008d996bd75d12c8ad0ee444fe';
