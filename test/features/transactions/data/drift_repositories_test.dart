// =============================================================================
// drift_repositories_test.dart - REPOSITORY'LARNI HAQIQIY SQLITE BILAN TEST
// =============================================================================
// Mock emas, HAQIQIY SQLite ishlatiladi, lekin faylda emas, xotirada
// (`NativeDatabase.memory()`). Har bir test toza bazadan boshlanadi.
// Backend'da testcontainers / SQLite in-memory bilan integratsion test
// yozishga o'xshaydi: SQL so'rovlarining o'zi ham tekshiriladi.
// =============================================================================

import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hamyon/core/database/app_database.dart';
import 'package:hamyon/core/domain/money.dart';
import 'package:hamyon/features/transactions/data/repositories/drift_category_repository.dart';
import 'package:hamyon/features/transactions/data/repositories/drift_transaction_repository.dart';
import 'package:hamyon/features/transactions/domain/entities/transaction.dart';
import 'package:hamyon/features/transactions/domain/entities/transaction_type.dart';

void main() {
  // `late` - qiymat keyinroq (setUp'da) beriladi.
  // TS'dagi `let db!: AppDatabase`.
  late AppDatabase db;
  late DriftTransactionRepository transactions;
  late DriftCategoryRepository categories;

  final now = DateTime.utc(2026, 11, 29, 12);
  final deleteTime = now.add(const Duration(hours: 1));

  // `setUp` / `tearDown` - Jest'dagi `beforeEach` / `afterEach`.
  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    transactions = DriftTransactionRepository(db, clock: () => deleteTime);
    categories = DriftCategoryRepository(db, clock: () => deleteTime);
  });

  tearDown(() => db.close());

  Transaction tx(
    String id, {
    required DateTime occurredAt,
    TransactionType type = TransactionType.expense,
    int amount = 10000,
  }) => Transaction.create(
    id: id,
    now: now,
    type: type,
    amount: Money(amount),
    categoryId: 'default-food',
    occurredAt: occurredAt,
  );

  group('Baza yaratilganda', () {
    test("default kategoriyalar qo'shiladi", () async {
      // `stream.first` - Stream'ning birinchi qiymatini kutadi.
      // RxJS'dagi `firstValueFrom(obs$)`.
      final expense = await categories
          .watchAll(type: TransactionType.expense)
          .first;
      final income = await categories
          .watchAll(type: TransactionType.income)
          .first;

      expect(expense.map((c) => c.name), contains('Oziq-ovqat'));
      expect(income.map((c) => c.name), contains('Maosh'));
      // `every` - JS'dagi `array.every(...)`.
      expect(expense.every((c) => c.type == TransactionType.expense), isTrue);
      // sortOrder bo'yicha tartiblangan.
      expect(expense.first.id, 'default-food');
    });
  });

  group('DriftTransactionRepository', () {
    test("save va getById: ma'lumot o'zgarmasdan qaytadi", () async {
      final original = tx('a', occurredAt: now).copyWith(note: 'Bozor');

      await transactions.save(original);

      expect(await transactions.getById('a'), original);
    });

    test('save mavjud yozuvni yangilaydi (upsert)', () async {
      await transactions.save(tx('a', occurredAt: now));
      await transactions.save(
        tx('a', occurredAt: now).copyWith(amount: const Money(777)),
      );

      final all = await transactions.watchAll().first;
      expect(all, hasLength(1));
      expect(all.single.amount, const Money(777));
    });

    test("watchAll: yangisi birinchi, vaqt oralig'i bo'yicha filtr", () async {
      final nov1 = DateTime.utc(2026, 11);
      final nov15 = DateTime.utc(2026, 11, 15);
      final dec1 = DateTime.utc(2026, 12);

      await transactions.save(
        tx('old', occurredAt: DateTime.utc(2026, 10, 31)),
      );
      await transactions.save(tx('mid', occurredAt: nov15));
      await transactions.save(tx('start', occurredAt: nov1));
      await transactions.save(tx('next', occurredAt: dec1));

      final all = await transactions.watchAll().first;
      expect(all.map((t) => t.id), ['next', 'mid', 'start', 'old']);

      // Noyabr: [1-noyabr, 1-dekabr) - boshi kiradi, oxiri kirmaydi.
      final november = await transactions.watchAll(from: nov1, to: dec1).first;
      expect(november.map((t) => t.id), ['mid', 'start']);
    });

    test("delete: soft delete, ro'yxatdan yo'qoladi", () async {
      await transactions.save(tx('a', occurredAt: now));

      await transactions.delete('a');

      expect(await transactions.getById('a'), isNull);
      expect(await transactions.watchAll().first, isEmpty);

      // Bazada esa yozuv bor, faqat belgi qo'yilgan (sync uchun kerak).
      final row = await (db.select(
        db.transactions,
      )..where((t) => t.id.equals('a'))).getSingle();
      expect(row.deletedAt, deleteTime);
      expect(row.updatedAt, deleteTime);
    });

    test("watchAll Stream'i bazadagi o'zgarishni o'zi yuboradi", () async {
      // `StreamIterator` - Stream'dan qiymatlarni BITTALAB, navbat bilan
      // olish. `await moveNext()` keyingi qiymat kelguncha kutadi.
      // Bu poyga (race) holatini yo'qotadi: har bir yozuvdan oldin
      // oldingi natija kelganiga ishonch hosil qilamiz.
      final ids = StreamIterator(
        transactions.watchAll().map((list) => [for (final t in list) t.id]),
      );
      addTearDown(ids.cancel);

      expect(await ids.moveNext(), isTrue);
      expect(ids.current, isEmpty);

      await transactions.save(tx('a', occurredAt: now));
      await ids.moveNext();
      expect(ids.current, ['a']);

      await transactions.save(
        tx('b', occurredAt: now.add(const Duration(minutes: 1))),
      );
      await ids.moveNext();
      expect(ids.current, ['b', 'a']);
    });
  });

  group('Baza cheklovlari (constraints)', () {
    test("mavjud bo'lmagan kategoriyaga yozib bo'lmaydi (FOREIGN KEY)", () {
      final orphan = tx('a', occurredAt: now).copyWith(categoryId: 'yoq');

      // `throwsA(isA<SqliteException>())` - SQLite xatosi kutiladi.
      expect(transactions.save(orphan), throwsA(isA<SqliteException>()));
    });

    test("baza summasi 0 bo'lgan yozuvni qabul qilmaydi (CHECK)", () {
      // Domain'dagi `@Assert`ni chetlab o'tib, to'g'ridan-to'g'ri bazaga
      // yozamiz. Baza baribir rad etishi kerak.
      final insert = db
          .into(db.transactions)
          .insert(
            TransactionsCompanion.insert(
              id: 'bad',
              type: TransactionType.expense,
              amount: Money.zero,
              categoryId: 'default-food',
              occurredAt: now,
              createdAt: now,
              updatedAt: now,
            ),
          );

      expect(insert, throwsA(isA<SqliteException>()));
    });

    test('kategoriyani soft delete qilish', () async {
      await categories.delete('default-food');

      expect(await categories.getById('default-food'), isNull);
      final expense = await categories
          .watchAll(type: TransactionType.expense)
          .first;
      expect(expense.map((c) => c.id), isNot(contains('default-food')));
    });
  });
}
