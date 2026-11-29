// =============================================================================
// categories_table.dart - `categories` JADVALI
// =============================================================================
// Drift'da jadval Dart class sifatida yoziladi, SQL (CREATE TABLE)
// generatsiya qilinadi. Drizzle ORM'dagi `sqliteTable('categories', {...})`
// bilan deyarli bir xil: 9-darsda serverda Drizzle bilan AYNAN shu
// jadvalni yozamiz, ikkalasi ham SQLite.
// =============================================================================

import 'package:drift/drift.dart';
import 'package:hamyon/core/database/converters.dart';
import 'package:hamyon/features/transactions/domain/entities/transaction_type.dart';

// `@DataClassName` - drift har bir jadval uchun "qator" class'ini
// generatsiya qiladi. Default nomi `Category` bo'lardi va domain'dagi
// `Category` bilan to'qnashardi. Shuning uchun `CategoryRow` deymiz.
@DataClassName('CategoryRow')
class Categories extends Table {
  // `text()()` - ikkinchi `()` ustun ta'rifini "yopadi" (builder pattern).
  // Drizzle: `id: text('id').primaryKey()`.
  TextColumn get id => text()();

  TextColumn get name => text().withLength(min: 1, max: 50)();

  // `textEnum` - enum'ni NOMI bilan saqlaydi ('income', 'expense').
  // `intEnum` (indeks: 0, 1) xavfli: enum tartibi o'zgarsa, eski
  // ma'lumotlar boshqa qiymatni bildirib qoladi.
  TextColumn get type => textEnum<TransactionType>()();

  TextColumn get iconKey => text()();
  IntColumn get colorArgb => integer()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  // `.map(converter)` - ustun SQL'da INTEGER, Dart'da esa `DateTime`.
  IntColumn get createdAt => integer().map(const UtcDateTimeConverter())();
  IntColumn get updatedAt => integer().map(const UtcDateTimeConverter())();
  IntColumn get deletedAt =>
      integer().map(const UtcDateTimeConverter()).nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
