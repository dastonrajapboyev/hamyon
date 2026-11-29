// =============================================================================
// row_mappers.dart - BAZA QATORI <-> DOMAIN ENTITY
// =============================================================================
// Drift generatsiya qilgan `CategoryRow`/`TransactionRow` faqat `data/`
// qatlamida yashaydi. Tashqariga (UI, state) doim domain entity chiqadi.
// Ertaga baza tuzilmasi o'zgarsa (ustun nomi, yangi jadval), faqat shu
// fayl o'zgaradi. Backend'dagi "DTO <-> Entity" mapper'lari bilan bir xil.
// =============================================================================

import 'package:drift/drift.dart';
import 'package:hamyon/core/database/app_database.dart';
import 'package:hamyon/features/transactions/domain/entities/category.dart';
import 'package:hamyon/features/transactions/domain/entities/transaction.dart';

// `extension ... on CategoryRow` - generatsiya qilingan class'ni
// o'zgartirmasdan unga metod qo'shamiz.
extension CategoryRowMapper on CategoryRow {
  Category toEntity() => Category(
    id: id,
    name: name,
    type: type,
    iconKey: iconKey,
    colorArgb: colorArgb,
    sortOrder: sortOrder,
    createdAt: createdAt,
    updatedAt: updatedAt,
    deletedAt: deletedAt,
  );
}

extension CategoryEntityMapper on Category {
  // `Companion` - drift'ning "insert/update uchun qiymatlar" obyekti.
  // `Value(x)` - "bu ustunga x yoz"; `Value.absent()` - "tegma".
  // TS'dagi `Partial<Row>` ga o'xshaydi, lekin `null` yozish va
  // "umuman yozmaslik"ni farqlaydi.
  CategoriesCompanion toCompanion() => CategoriesCompanion(
    id: Value(id),
    name: Value(name),
    type: Value(type),
    iconKey: Value(iconKey),
    colorArgb: Value(colorArgb),
    sortOrder: Value(sortOrder),
    createdAt: Value(createdAt),
    updatedAt: Value(updatedAt),
    deletedAt: Value(deletedAt),
  );
}

extension TransactionRowMapper on TransactionRow {
  Transaction toEntity() => Transaction(
    id: id,
    type: type,
    amount: amount,
    categoryId: categoryId,
    note: note,
    occurredAt: occurredAt,
    createdAt: createdAt,
    updatedAt: updatedAt,
    deletedAt: deletedAt,
  );
}

extension TransactionEntityMapper on Transaction {
  TransactionsCompanion toCompanion() => TransactionsCompanion(
    id: Value(id),
    type: Value(type),
    amount: Value(amount),
    categoryId: Value(categoryId),
    note: Value(note),
    occurredAt: Value(occurredAt),
    createdAt: Value(createdAt),
    updatedAt: Value(updatedAt),
    deletedAt: Value(deletedAt),
  );
}
