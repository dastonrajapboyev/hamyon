// =============================================================================
// transaction_form_test.dart - FORMA QOIDALARI (widget'siz)
// =============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hamyon/core/database/app_database.dart';
import 'package:hamyon/core/database/database_provider.dart';
import 'package:hamyon/core/domain/money.dart';
import 'package:hamyon/core/providers/core_providers.dart';
import 'package:hamyon/features/transactions/data/repository_providers.dart';
import 'package:hamyon/features/transactions/domain/entities/transaction.dart';
import 'package:hamyon/features/transactions/domain/entities/transaction_type.dart';
import 'package:hamyon/features/transactions/presentation/add_transaction/transaction_form_controller.dart';
import 'package:hamyon/features/transactions/presentation/providers/transactions_controller.dart';

import '../../../helpers/pump_app.dart';

void main() {
  final now = DateTime(2026, 11, 29, 14, 30);

  late AppDatabase db;
  late ProviderContainer container;
  final provider = transactionFormProvider(
    initialType: TransactionType.expense,
  );

  setUp(() {
    db = createTestDatabase();
    // `..listen` (cascade): autoDispose provider'larni test davomida tirik
    // ushlab turamiz (6-darsdagi saboq).
    container =
        ProviderContainer.test(
            overrides: [
              appDatabaseProvider.overrideWithValue(db),
              clockProvider.overrideWithValue(() => now),
            ],
          )
          ..listen(provider, (_, _) {})
          ..listen(transactionsControllerProvider, (_, _) {});
  });

  tearDown(() => db.close());

  TransactionForm form() => container.read(provider.notifier);

  test("boshlang'ich holat: tur, hozirgi vaqt, saqlab bo'lmaydi", () {
    final draft = container.read(provider);
    expect(draft.type, TransactionType.expense);
    expect(draft.occurredAt, now);
    expect(draft.canSubmit, isFalse);
  });

  test("summa va kategoriya bo'lsa saqlash mumkin", () {
    form()
      ..setAmount(const Money.fromMajor(1000))
      ..setCategory('default-food');
    expect(container.read(provider).canSubmit, isTrue);
  });

  test("summa 0 yoki juda katta bo'lsa - xato", () {
    form()
      ..setCategory('default-food')
      ..setAmount(Money.zero);
    expect(container.read(provider).amountError, isNotNull);
    expect(container.read(provider).canSubmit, isFalse);

    form().setAmount(const Money.fromMajor(1000000000001));
    expect(container.read(provider).amountError, 'Summa juda katta');
  });

  test("tur o'zgarsa kategoriya tanlovi tozalanadi, summa qoladi", () {
    form()
      ..setAmount(const Money.fromMajor(1000))
      ..setCategory('default-food')
      ..setType(TransactionType.income);

    final draft = container.read(provider);
    expect(draft.type, TransactionType.income);
    expect(draft.categoryId, isNull);
    expect(draft.amount, const Money.fromMajor(1000));
  });

  test('setDate: tanlangan kun + hozirgi soat; kelajak - hozirgacha', () {
    form().setDate(DateTime(2026, 11, 20));
    expect(container.read(provider).occurredAt, DateTime(2026, 11, 20, 14, 30));

    form().setDate(DateTime(2026, 12, 5));
    expect(container.read(provider).occurredAt, now);
  });

  test("submit bazaga yozadi, bo'sh izoh null bo'ladi", () async {
    form()
      ..setAmount(const Money.fromMajor(245000))
      ..setCategory('default-food')
      ..setNote('   ');

    final id = await form().submit();

    final row = await (db.select(
      db.transactions,
    )..where((t) => t.id.equals(id))).getSingle();
    expect(row.amount, const Money.fromMajor(245000));
    expect(row.categoryId, 'default-food');
    expect(row.type, TransactionType.expense);
    expect(row.note, isNull);
  });

  test("to'liq bo'lmagan formani submit qilib bo'lmaydi", () {
    expect(() => form().submit(), throwsStateError);
  });

  group('tahrirlash', () {
    final createdAt = DateTime.utc(2026, 11, 20, 9);
    final original = Transaction.create(
      id: 'tx-1',
      now: createdAt,
      type: TransactionType.expense,
      amount: const Money.fromMajor(50000),
      categoryId: 'default-food',
      occurredAt: DateTime.utc(2026, 11, 20, 9, 15),
      note: 'Bozor',
    );
    final editProvider = transactionFormProvider(
      initialType: TransactionType.expense,
      editing: original,
    );

    test("forma operatsiya qiymatlari bilan to'ladi", () {
      container.listen(editProvider, (_, _) {});
      final draft = container.read(editProvider);

      expect(draft.amount, const Money.fromMajor(50000));
      expect(draft.categoryId, 'default-food');
      expect(draft.note, 'Bozor');
      expect(draft.occurredAt, original.occurredAt.toLocal());
      expect(draft.canSubmit, isTrue);
    });

    test("kun o'zgarsa, operatsiyaning soati saqlanadi", () {
      container.listen(editProvider, (_, _) {});
      container.read(editProvider.notifier).setDate(DateTime(2026, 11, 18));

      final local = original.occurredAt.toLocal();
      expect(
        container.read(editProvider).occurredAt,
        DateTime(2026, 11, 18, local.hour, local.minute, local.second),
      );
    });

    test(
      "submit: o'sha ID yangilanadi, createdAt qoladi, updatedAt yangi",
      () async {
        final repo = container.read(transactionRepositoryProvider);
        await repo.save(original);

        container.listen(editProvider, (_, _) {});
        final form = container.read(editProvider.notifier)
          ..setAmount(const Money.fromMajor(65000))
          ..setNote('');
        final id = await form.submit();

        final saved = await repo.getById(id);
        expect(id, 'tx-1');
        expect(saved?.amount, const Money.fromMajor(65000));
        expect(saved?.note, isNull);
        expect(saved?.createdAt, createdAt);
        expect(saved?.updatedAt, now.toUtc());
      },
    );
  });
}
