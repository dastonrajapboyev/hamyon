import 'package:flutter_test/flutter_test.dart';
import 'package:hamyon/core/domain/money.dart';
import 'package:hamyon/core/domain/syncable.dart';
import 'package:hamyon/features/transactions/domain/entities/transaction.dart';
import 'package:hamyon/features/transactions/domain/entities/transaction_type.dart';

void main() {
  // Testda vaqt va ID qat'iy: natija har safar bir xil (deterministik).
  final now = DateTime.utc(2026, 11, 29, 10);

  Transaction buildExpense({int amount = 24500000}) => Transaction.create(
    id: 'tx-1',
    now: now,
    type: TransactionType.expense,
    amount: Money(amount),
    categoryId: 'cat-food',
  );

  group('Transaction.create', () {
    test("vaqt maydonlarini UTC qilib to'ldiradi", () {
      final local = DateTime(2026, 11, 29, 15); // lokal vaqt
      final tx = Transaction.create(
        id: 'tx-1',
        now: local,
        type: TransactionType.income,
        amount: const Money.fromMajor(100),
        categoryId: 'cat-salary',
      );

      expect(tx.createdAt.isUtc, isTrue);
      expect(tx.updatedAt, tx.createdAt);
      // `occurredAt` berilmasa - hozirgi vaqt.
      expect(tx.occurredAt, local.toUtc());
      expect(tx.isDeleted, isFalse);
    });

    test("summa musbat bo'lmasa xato beradi", () {
      // `throwsA(isA<AssertionError>())` - Jest'dagi
      // `expect(() => ...).toThrow(AssertionError)`.
      expect(() => buildExpense(amount: 0), throwsA(isA<AssertionError>()));
      expect(() => buildExpense(amount: -5), throwsA(isA<AssertionError>()));
    });
  });

  group('Transaction', () {
    test("qiymat bo'yicha solishtiriladi (freezed ==)", () {
      // Ikki xil obyekt, lekin maydonlari bir xil -> teng.
      // JS'da `{a:1} === {a:1}` false bo'lardi.
      expect(buildExpense(), buildExpense());
      expect(buildExpense().hashCode, buildExpense().hashCode);
    });

    test("copyWith yangi obyekt qaytaradi, asli o'zgarmaydi", () {
      final original = buildExpense();
      final edited = original.copyWith(note: 'Bozor');

      expect(edited.note, 'Bozor');
      expect(original.note, isNull);
      expect(edited, isNot(original));
    });

    test('signedAmount: xarajat manfiy, daromad musbat', () {
      final expense = buildExpense(amount: 500);
      final income = expense.copyWith(type: TransactionType.income);

      expect(expense.signedAmount, const Money(-500));
      expect(income.signedAmount, const Money(500));
    });

    test('markDeleted deletedAt va updatedAt ni yangilaydi', () {
      final later = now.add(const Duration(hours: 1));
      final deleted = buildExpense().markDeleted(later);

      expect(deleted.isDeleted, isTrue);
      expect(deleted.deletedAt, later);
      // Sync uchun muhim: o'chirish ham "o'zgarish".
      expect(deleted.updatedAt, later);
      expect(deleted.createdAt, now);
    });
  });
}
