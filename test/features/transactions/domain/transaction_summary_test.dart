import 'package:flutter_test/flutter_test.dart';
import 'package:hamyon/core/domain/clock.dart';
import 'package:hamyon/core/domain/money.dart';
import 'package:hamyon/features/transactions/domain/entities/transaction.dart';
import 'package:hamyon/features/transactions/domain/entities/transaction_summary.dart';
import 'package:hamyon/features/transactions/domain/entities/transaction_type.dart';

void main() {
  final now = DateTime.utc(2026, 11, 29);

  Transaction tx(String id, TransactionType type, int major) =>
      Transaction.create(
        id: id,
        now: now,
        type: type,
        amount: Money.fromMajor(major),
        categoryId: 'c',
      );

  group('TransactionSummary.fromTransactions', () {
    test(
      "daromad, xarajat va balansni hisoblaydi, o'chirilganni tashlaydi",
      () {
        final summary = TransactionSummary.fromTransactions([
          tx('1', TransactionType.income, 1000),
          tx('2', TransactionType.expense, 300),
          tx('3', TransactionType.expense, 200),
          tx('4', TransactionType.expense, 999).markDeleted(now),
        ]);

        expect(summary.income, const Money.fromMajor(1000));
        expect(summary.expense, const Money.fromMajor(500));
        expect(summary.balance, const Money.fromMajor(500));
        expect(summary.count, 3);
      },
    );

    test("bo'sh ro'yxat - empty", () {
      expect(TransactionSummary.fromTransactions([]), TransactionSummary.empty);
    });
  });

  group('monthRangeOf', () {
    test('oy boshi kiradi, keyingi oy boshi kirmaydi (lokal vaqt)', () {
      final range = monthRangeOf(DateTime(2026, 11, 29, 15));
      expect(range.start, DateTime(2026, 11));
      expect(range.end, DateTime(2026, 12));
    });

    test('dekabrdan keyin keyingi yilning yanvari', () {
      final range = monthRangeOf(DateTime(2026, 12, 31, 23, 59));
      expect(range.start, DateTime(2026, 12));
      expect(range.end, DateTime(2027));
    });
  });
}
