// =============================================================================
// drift_category_repository.dart - CategoryRepository'ning Drift
// implementatsiyasi
// =============================================================================

import 'package:drift/drift.dart';
import 'package:hamyon/core/database/app_database.dart';
import 'package:hamyon/features/transactions/data/mappers/row_mappers.dart';
import 'package:hamyon/features/transactions/domain/entities/category.dart';
import 'package:hamyon/features/transactions/domain/entities/transaction_type.dart';
import 'package:hamyon/features/transactions/domain/repositories/category_repository.dart';

final class DriftCategoryRepository implements CategoryRepository {
  new(this._db, {this._clock = DateTime.now});

  final AppDatabase _db;
  final DateTime Function() _clock;

  $CategoriesTable get _table => _db.categories;

  @override
  Stream<List<Category>> watchAll({TransactionType? type}) {
    final query = _db.select(_table)
      ..where((t) {
        var condition = t.deletedAt.isNull();
        if (type != null) {
          // `equalsValue` - converter/enum orqali solishtiradi
          // (`type = 'expense'`).
          condition &= t.type.equalsValue(type);
        }
        return condition;
      })
      ..orderBy([
        (t) => OrderingTerm.asc(t.sortOrder),
        (t) => OrderingTerm.asc(t.name),
      ]);

    return query.watch().map(
      (rows) => [for (final row in rows) row.toEntity()],
    );
  }

  @override
  Future<Category?> getById(String id) async {
    final query = _db.select(_table)
      ..where((t) => t.id.equals(id) & t.deletedAt.isNull());
    final row = await query.getSingleOrNull();
    return row?.toEntity();
  }

  @override
  Future<void> save(Category category) async {
    await _db.into(_table).insertOnConflictUpdate(category.toCompanion());
  }

  @override
  Future<void> delete(String id) async {
    final now = _clock().toUtc();
    await (_db.update(
      _table,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).write(
      CategoriesCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  }
}
