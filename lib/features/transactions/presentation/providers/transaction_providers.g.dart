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

/// Joriy oydagi operatsiyalar (yangisi birinchi).

@ProviderFor(currentMonthTransactions)
final currentMonthTransactionsProvider = CurrentMonthTransactionsProvider._();

/// Joriy oydagi operatsiyalar (yangisi birinchi).

final class CurrentMonthTransactionsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Transaction>>,
          List<Transaction>,
          Stream<List<Transaction>>
        >
    with
        $FutureModifier<List<Transaction>>,
        $StreamProvider<List<Transaction>> {
  /// Joriy oydagi operatsiyalar (yangisi birinchi).
  CurrentMonthTransactionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentMonthTransactionsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentMonthTransactionsHash();

  @$internal
  @override
  $StreamProviderElement<List<Transaction>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Transaction>> create(Ref ref) {
    return currentMonthTransactions(ref);
  }
}

String _$currentMonthTransactionsHash() =>
    r'1718d1a7e9ee83117314981fb35bb114aea4eece';

/// Joriy oy hisobi: daromad, xarajat, balans.
//
// "Derived state" - boshqa provider'dan hisoblanadi. React'dagi
// `useMemo(() => summarize(data), [data])` ga o'xshaydi, lekin natija
// keshlanadi va bir nechta widget o'rtasida bo'lishiladi.
//
// `whenData` - `AsyncValue` ichidagi ma'lumotni aylantiradi, loading va
// error holatlari o'zgarishsiz o'tadi (Promise'dagi `.then` ga o'xshash).

@ProviderFor(currentMonthSummary)
final currentMonthSummaryProvider = CurrentMonthSummaryProvider._();

/// Joriy oy hisobi: daromad, xarajat, balans.
//
// "Derived state" - boshqa provider'dan hisoblanadi. React'dagi
// `useMemo(() => summarize(data), [data])` ga o'xshaydi, lekin natija
// keshlanadi va bir nechta widget o'rtasida bo'lishiladi.
//
// `whenData` - `AsyncValue` ichidagi ma'lumotni aylantiradi, loading va
// error holatlari o'zgarishsiz o'tadi (Promise'dagi `.then` ga o'xshash).

final class CurrentMonthSummaryProvider
    extends
        $FunctionalProvider<
          AsyncValue<TransactionSummary>,
          AsyncValue<TransactionSummary>,
          AsyncValue<TransactionSummary>
        >
    with $Provider<AsyncValue<TransactionSummary>> {
  /// Joriy oy hisobi: daromad, xarajat, balans.
  //
  // "Derived state" - boshqa provider'dan hisoblanadi. React'dagi
  // `useMemo(() => summarize(data), [data])` ga o'xshaydi, lekin natija
  // keshlanadi va bir nechta widget o'rtasida bo'lishiladi.
  //
  // `whenData` - `AsyncValue` ichidagi ma'lumotni aylantiradi, loading va
  // error holatlari o'zgarishsiz o'tadi (Promise'dagi `.then` ga o'xshash).
  CurrentMonthSummaryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentMonthSummaryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentMonthSummaryHash();

  @$internal
  @override
  $ProviderElement<AsyncValue<TransactionSummary>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<TransactionSummary> create(Ref ref) {
    return currentMonthSummary(ref);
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

String _$currentMonthSummaryHash() =>
    r'e9e77acf062ac5a387eba9e3eb379a97d69beab0';
