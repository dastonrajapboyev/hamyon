// =============================================================================
// transactions_table.dart - `transactions` JADVALI
// =============================================================================

// `check(amount...)` - drift'ning DSL idiomasi: getter ichida o'zining
// nomi ishlatiladi. Bu haqiqiy rekursiya emas, generator uni SQL'ga
// (`CHECK (amount > 0)`) aylantiradi. Lint buni bilmaydi, shuning uchun
// faqat shu faylda o'chiramiz.
// ignore_for_file: recursive_getters

import 'package:drift/drift.dart';
import 'package:hamyon/core/database/converters.dart';
import 'package:hamyon/features/transactions/data/tables/categories_table.dart';
import 'package:hamyon/features/transactions/domain/entities/transaction_type.dart';

// Indekslar - tez-tez filtrlanadigan/saralanadigan ustunlar uchun.
//   occurred_at: bosh ekran va statistika "shu oy" bo'yicha so'raydi.
//   updated_at:  sync "since" so'rovi (11-12-darslar).
// SQL'dagi `CREATE INDEX ...` ni drift o'zi yozadi.
@TableIndex(name: 'transactions_occurred_at', columns: {#occurredAt})
@TableIndex(name: 'transactions_updated_at', columns: {#updatedAt})
@DataClassName('TransactionRow')
class Transactions extends Table {
  TextColumn get id => text()();
  TextColumn get type => textEnum<TransactionType>()();

  // `check` - bazaning o'zi ham noto'g'ri summani qabul qilmaydi.
  // Domain'dagi `@Assert` faqat debug'da ishlaydi, bu esa har doim.
  // Ikki qavatli himoya: xato kod ham yaroqsiz ma'lumot yoza olmaydi.
  // `amount` getter ichida yana `amount` ishlatiladi. Bu drift DSL'i
  // (fayl boshidagi `ignore_for_file` izohiga qarang).
  IntColumn get amount => integer()
      .check(amount.isBiggerThanValue(0))
      .map(const MoneyConverter())();

  // `references` - FOREIGN KEY. Mavjud bo'lmagan kategoriyaga
  // operatsiya yozib bo'lmaydi (PRAGMA foreign_keys yoqilgan bo'lsa).
  TextColumn get categoryId => text().references(Categories, #id)();

  TextColumn get note => text().nullable()();
  IntColumn get occurredAt => integer().map(const UtcDateTimeConverter())();
  IntColumn get createdAt => integer().map(const UtcDateTimeConverter())();
  IntColumn get updatedAt => integer().map(const UtcDateTimeConverter())();
  IntColumn get deletedAt =>
      integer().map(const UtcDateTimeConverter()).nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
