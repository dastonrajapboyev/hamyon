// =============================================================================
// transaction_summary.dart - DAROMAD / XARAJAT / BALANS HISOBI
// =============================================================================
// Sof funksiya: operatsiyalar ro'yxatidan jami summalarni hisoblaydi.
// Biznes qoidasi (nima "daromad", nima "xarajat") domain'da turadi,
// UI esa tayyor natijani ko'rsatadi.
// =============================================================================

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hamyon/core/domain/money.dart';
import 'package:hamyon/core/domain/syncable.dart';
import 'package:hamyon/features/transactions/domain/entities/transaction.dart';
import 'package:hamyon/features/transactions/domain/entities/transaction_type.dart';

part 'transaction_summary.freezed.dart';

@freezed
abstract class TransactionSummary with _$TransactionSummary {
  // Assert yo'q, shuning uchun `const` bo'la oladi.
  const factory({
    required Money income,
    required Money expense,
    required int count,
  }) = _TransactionSummary;

  /// Ro'yxatdan hisoblash. O'chirilganlar hisobga olinmaydi.
  //
  // `Iterable` - JS'dagi iterable (List, Set, generator...).
  factory fromTransactions(Iterable<Transaction> transactions) {
    var income = Money.zero;
    var expense = Money.zero;
    var count = 0;

    for (final tx in transactions) {
      if (tx.isDeleted) continue;
      count++;
      // `switch` statement: enum'ning hamma holati qamrab olinishi shart.
      switch (tx.type) {
        case TransactionType.income:
          income += tx.amount;
        case TransactionType.expense:
          expense += tx.amount;
      }
    }

    return TransactionSummary(income: income, expense: expense, count: count);
  }

  const new _();

  static const empty = TransactionSummary(
    income: Money.zero,
    expense: Money.zero,
    count: 0,
  );

  Money get balance => income - expense;
}
