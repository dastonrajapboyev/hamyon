// =============================================================================
// drift_transaction_repository.dart - TransactionRepository'ning Drift
// implementatsiyasi
// =============================================================================
// Domain'dagi interfeysni (`TransactionRepository`) amalga oshiradi.
// UI va state bu class haqida BILMAYDI: ular faqat interfeys bilan
// ishlaydi. 12-darsda sync qo'shilganda ham UI o'zgarmaydi.
// =============================================================================

import 'package:drift/drift.dart';
import 'package:hamyon/core/database/app_database.dart';
import 'package:hamyon/features/transactions/data/mappers/row_mappers.dart';
import 'package:hamyon/features/transactions/domain/entities/transaction.dart';
import 'package:hamyon/features/transactions/domain/repositories/transaction_repository.dart';

final class DriftTransactionRepository implements TransactionRepository {
  // `clock` - hozirgi vaqtni beruvchi funksiya. Default `DateTime.now`,
  // testda esa qat'iy vaqt beramiz. Domain'dagi kabi: deterministik.
  //
  // `this._clock` - Dart 3.14 private named parameter: field private
  // (`_clock`), lekin chaqiruvchi oddiy `clock:` deb yozadi.
  // Field tipi `DateTime Function()` - TS'dagi `() => Date`.
  new(this._db, {this._clock = DateTime.now});

  final AppDatabase _db;
  final DateTime Function() _clock;

  // `$TransactionsTable` - drift generatsiya qilgan jadval obyekti.
  $TransactionsTable get _table => _db.transactions;

  @override
  Stream<List<Transaction>> watchAll({DateTime? from, DateTime? to}) {
    // Drift so'rov builder'i - Drizzle'dagi
    //   db.select().from(transactions).where(and(...)).orderBy(desc(...))
    // bilan deyarli bir xil.
    //
    // `..where(...)` - cascade: har bir metod `query` obyektining o'zini
    // o'zgartiradi, natijada zanjir hosil bo'ladi.
    final query = _db.select(_table)
      ..where((t) {
        var condition = t.deletedAt.isNull();
        // `occurred_at >= ?`. Solishtirish SQL tipida (int ms) bo'ladi,
        // shuning uchun `DateTime` ni `_ms` bilan aylantiramiz.
        if (from != null) {
          condition &= t.occurredAt.isBiggerOrEqualValue(_ms(from));
        }
        if (to != null) {
          condition &= t.occurredAt.isSmallerThanValue(_ms(to));
        }
        return condition;
      })
      ..orderBy([
        (t) => OrderingTerm.desc(t.occurredAt),
        (t) => OrderingTerm.desc(t.createdAt),
      ]);

    // `.watch()` - so'rov natijasini Stream qilib beradi. Jadvalga
    // yozuv qo'shilsa/o'zgarsa, drift so'rovni qayta bajaradi va yangi
    // ro'yxatni yuboradi. `.map` - har bir ro'yxatni entity'ga aylantirish.
    return query.watch().map(
      (rows) => [for (final row in rows) row.toEntity()],
    );
  }

  @override
  Future<Transaction?> getById(String id) async {
    final query = _db.select(_table)
      ..where((t) => t.id.equals(id) & t.deletedAt.isNull());
    final row = await query.getSingleOrNull();
    // `?.` - TS'dagi optional chaining: row null bo'lsa natija ham null.
    return row?.toEntity();
  }

  @override
  Future<void> save(Transaction transaction) async {
    // UPSERT: `INSERT ... ON CONFLICT(id) DO UPDATE`.
    await _db.into(_table).insertOnConflictUpdate(transaction.toCompanion());
  }

  @override
  Future<void> delete(String id) async {
    // Soft delete: `UPDATE transactions SET deleted_at = ?, updated_at = ?`.
    // Allaqachon o'chirilganini qayta "o'chirmaymiz" (updatedAt o'zgarmasin).
    final now = _clock().toUtc();
    await (_db.update(
      _table,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).write(
      TransactionsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  }

  // Ustun Dart'da `DateTime`, SQL'da int. `isBiggerOrEqualValue` kabi
  // solishtirishlar converter'dan o'tmaydi, SQL tipini (int) kutadi.
  // Shuning uchun qiymatni o'zimiz `UtcDateTimeConverter` bilan bir xil
  // formatga (UTC ms) aylantiramiz.
  static int _ms(DateTime value) => value.toUtc().millisecondsSinceEpoch;
}
