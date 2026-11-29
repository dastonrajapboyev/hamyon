// =============================================================================
// transaction_repository.dart - REPOSITORY SHARTNOMASI
// =============================================================================
// Domain "ma'lumot QAYERDA saqlanishini" bilmaydi: SQLite'dami, serverdami.
// U faqat "nima qila olishini" e'lon qiladi. Implementatsiya `data/`
// qatlamida (5-dars: Drift). Clean Architecture'dagi asosiy g'oya:
//
//   presentation  ->  domain (interfeys)  <-  data (implementatsiya)
//
// TS'dagi:  interface TransactionRepository { watchAll(): Observable<T[]> }
// va NestJS'dagi DI orqali beriladigan provider'ga o'xshaydi.
// =============================================================================

import 'package:hamyon/features/transactions/domain/entities/transaction.dart';

abstract interface class TransactionRepository {
  /// O'chirilmagan operatsiyalar, `occurredAt` bo'yicha yangisi birinchi.
  /// `from` (kiradi) va `to` (kirmaydi) - ixtiyoriy vaqt oralig'i.
  //
  // `Stream` - vaqt o'tishi bilan bir nechta qiymat beradigan oqim.
  // RxJS'dagi `Observable` yoki React Query'ning "live" so'roviga o'xshaydi:
  // bazada o'zgarish bo'lsa, UI yangi ro'yxatni avtomatik oladi.
  Stream<List<Transaction>> watchAll({DateTime? from, DateTime? to});

  /// `Future` = TS'dagi `Promise`. `Transaction?` - topilmasa `null`.
  Future<Transaction?> getById(String id);

  /// Yaratish yoki yangilash (upsert).
  Future<void> save(Transaction transaction);

  /// Soft delete (`Transaction.markDeleted`).
  Future<void> delete(String id);
}
