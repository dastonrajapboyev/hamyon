// =============================================================================
// day_group.dart - OPERATSIYALARNI KUN BO'YICHA GURUHLASH
// =============================================================================
// Bosh ekran ro'yxati:
//   Bugun        [Oziq-ovqat −245 000] [Transport −32 000]
//   Kecha        [Maosh +5 000 000]
//   27-noyabr    ...
// Sof funksiya (Flutter'siz): oson test qilinadi.
// =============================================================================

import 'package:hamyon/core/domain/money.dart';
import 'package:hamyon/features/transactions/domain/entities/category.dart';
import 'package:hamyon/features/transactions/domain/entities/transaction.dart';

/// Ro'yxatdagi bitta qator: operatsiya va uning kategoriyasi.
/// Kategoriya o'chirilgan bo'lsa - `null`.
typedef TransactionItem = ({Transaction transaction, Category? category});

/// Bitta kun va shu kundagi operatsiyalar.
final class DayGroup {
  const new({required this.day, required this.items});

  /// Kun boshi, LOKAL vaqtda (00:00).
  final DateTime day;
  final List<TransactionItem> items;

  /// Kunlik natija: daromadlar minus xarajatlar.
  //
  // `fold` - JS'dagi `reduce(fn, initial)`.
  Money get total => items.fold(
    Money.zero,
    (sum, item) => sum + item.transaction.signedAmount,
  );
}

/// `transactions` allaqachon `occurredAt` bo'yicha kamayish tartibida
/// (repository shunday beradi). Tartib saqlanadi.
List<DayGroup> groupByDay(
  Iterable<Transaction> transactions,
  Map<String, Category> categoriesById,
) {
  final groups = <DayGroup>[];

  for (final tx in transactions) {
    // Bazada UTC, foydalanuvchi esa o'z kunini ko'radi: avval lokalga.
    final local = tx.occurredAt.toLocal();
    final day = DateTime(local.year, local.month, local.day);
    final item = (transaction: tx, category: categoriesById[tx.categoryId]);

    // Ro'yxat saralangan, shuning uchun faqat OXIRGI guruhni tekshirish
    // yetarli: O(n), har safar butun ro'yxatni qidirish shart emas.
    if (groups.isNotEmpty && groups.last.day == day) {
      groups.last.items.add(item);
    } else {
      groups.add(DayGroup(day: day, items: [item]));
    }
  }

  return groups;
}
