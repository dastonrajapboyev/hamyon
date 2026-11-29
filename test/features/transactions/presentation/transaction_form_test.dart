// =============================================================================
// transaction_form_test.dart - FORMA QOIDALARI (widget'siz)
// =============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hamyon/core/database/app_database.dart';
import 'package:hamyon/core/database/database_provider.dart';
import 'package:hamyon/core/domain/money.dart';
import 'package:hamyon/core/providers/core_providers.dart';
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
}
