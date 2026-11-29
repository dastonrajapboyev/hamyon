import 'package:hamyon/features/transactions/domain/entities/category.dart';
import 'package:hamyon/features/transactions/domain/entities/transaction_type.dart';

/// Kategoriyalar uchun repository shartnomasi.
abstract interface class CategoryRepository {
  /// O'chirilmagan kategoriyalar, `sortOrder` bo'yicha.
  /// `type` berilsa, faqat shu turdagilari.
  Stream<List<Category>> watchAll({TransactionType? type});

  Future<Category?> getById(String id);

  /// Yaratish yoki yangilash (upsert).
  Future<void> save(Category category);

  /// Soft delete.
  Future<void> delete(String id);
}
