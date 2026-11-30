// =============================================================================
// transaction_providers_test.dart - PROVIDER VA CONTROLLER TESTLARI
// =============================================================================
// Widget chizmasdan, faqat `ProviderContainer` bilan test qilamiz.
// `ProviderContainer` - `ProviderScope`ning UI'siz versiyasi.
// React'da custom hook'ni `renderHook` bilan test qilishga o'xshaydi,
// lekin komponent umuman kerak emas.
// =============================================================================

import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hamyon/core/database/app_database.dart';
import 'package:hamyon/core/database/database_provider.dart';
import 'package:hamyon/core/domain/id_generator.dart';
import 'package:hamyon/core/domain/money.dart';
import 'package:hamyon/core/providers/core_providers.dart';
import 'package:hamyon/features/transactions/domain/entities/transaction_summary.dart';
import 'package:hamyon/features/transactions/domain/entities/transaction_type.dart';
import 'package:hamyon/features/transactions/presentation/providers/transaction_providers.dart';
import 'package:hamyon/features/transactions/presentation/providers/transactions_controller.dart';

import '../../../helpers/pump_app.dart';

/// Oldindan ma'lum ID'lar: `id-1`, `id-2`, ...
final class _SequentialIdGenerator implements IdGenerator {
  var _next = 0;

  @override
  String newId() => 'id-${++_next}';
}

void main() {
  // Qat'iy "hozir": 2026-yil 29-noyabr (lokal vaqt).
  final now = DateTime(2026, 11, 29, 12);

  late AppDatabase db;
  late ProviderContainer container;

  setUp(() {
    db = createTestDatabase();
    // `ProviderContainer.test` - test tugagach o'zi dispose qilinadi.
    container = ProviderContainer.test(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(() => now),
        idGeneratorProvider.overrideWithValue(_SequentialIdGenerator()),
      ],
    );
  });

  tearDown(() => db.close());

  TransactionsController controller() =>
      container.read(transactionsControllerProvider.notifier);

  /// `selectedMonthSummaryProvider` shartga mos qiymat berguncha kutadi.
  //
  // Stream'dan keladigan qiymatlar asinxron, shuning uchun "keyingi
  // qiymatni" kutish kerak. `container.listen` - provider'ga obuna
  // (React'dagi `useEffect` ichida subscribe).
  Future<TransactionSummary> summaryWhere(
    bool Function(TransactionSummary summary) test,
  ) {
    final completer = Completer<TransactionSummary>();
    final sub = container.listen(selectedMonthSummaryProvider, (_, next) {
      if (next case AsyncData(:final value) when test(value)) {
        if (!completer.isCompleted) completer.complete(value);
      }
    }, fireImmediately: true);
    // `whenComplete` - JS'dagi `.finally()`.
    return completer.future
        .timeout(const Duration(seconds: 2))
        .whenComplete(sub.close);
  }

  test("categoriesProvider tur bo'yicha filtrlaydi", () async {
    final provider = categoriesProvider(type: TransactionType.income);
    // Riverpod 3: `@riverpod` provider'lar autoDispose. Hech kim
    // tinglamasa, `read(...future)` qiymat kelguncha kutmaydi va provider
    // yuklanish paytida yo'q qilinadi (ProviderDisposedException).
    // Shuning uchun avval `listen` bilan tirik ushlab turamiz.
    container.listen(provider, (_, _) {});

    // `.future` - Stream provider'ning birinchi qiymatini kutish.
    final income = await container.read(provider.future);
    expect(income.map((c) => c.id), contains('default-salary'));
    expect(income.every((c) => c.type == TransactionType.income), isTrue);
  });

  test("add: yangi operatsiya oy hisobida darhol ko'rinadi", () async {
    await summaryWhere((s) => s.count == 0);

    final id = await controller().add(
      type: TransactionType.expense,
      amount: const Money.fromMajor(50000),
      categoryId: 'default-food',
    );
    await controller().add(
      type: TransactionType.income,
      amount: const Money.fromMajor(200000),
      categoryId: 'default-salary',
    );

    final summary = await summaryWhere((s) => s.count == 2);
    expect(id, 'id-1');
    expect(summary.expense, const Money.fromMajor(50000));
    expect(summary.income, const Money.fromMajor(200000));
    expect(summary.balance, const Money.fromMajor(150000));
  });

  test("o'tgan oydagi operatsiya joriy oy hisobiga kirmaydi", () async {
    await controller().add(
      type: TransactionType.expense,
      amount: const Money.fromMajor(1000),
      categoryId: 'default-food',
      occurredAt: DateTime(2026, 10, 31, 23, 59),
    );
    await controller().add(
      type: TransactionType.expense,
      amount: const Money.fromMajor(2000),
      categoryId: 'default-food',
      occurredAt: DateTime(2026, 11),
    );

    final summary = await summaryWhere((s) => s.count == 1);
    expect(summary.expense, const Money.fromMajor(2000));
  });

  test('delete: operatsiya hisobdan chiqadi', () async {
    final id = await controller().add(
      type: TransactionType.expense,
      amount: const Money.fromMajor(1000),
      categoryId: 'default-food',
    );
    await summaryWhere((s) => s.count == 1);

    await controller().delete(id);

    final summary = await summaryWhere((s) => s.count == 0);
    expect(summary.balance, Money.zero);
  });

  test("xato bo'lsa state AsyncError bo'ladi va xato qaytadi", () async {
    // Controller autoDispose: obuna bo'lmasak, amal o'rtasida yo'q
    // qilinishi mumkin. `listen` uni tirik ushlab turadi.
    container.listen(transactionsControllerProvider, (_, _) {});

    final future = controller().add(
      type: TransactionType.expense,
      amount: const Money.fromMajor(1000),
      categoryId: 'mavjud-emas', // FOREIGN KEY xatosi
    );

    await expectLater(future, throwsA(isA<SqliteException>()));
    expect(
      container.read(transactionsControllerProvider),
      isA<AsyncError<void>>(),
    );
  });
}
