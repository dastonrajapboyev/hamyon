// =============================================================================
// transaction.dart - OPERATSIYA (DAROMAD/XARAJAT) ENTITY
// =============================================================================
// Ilovaning asosiy obyekti: "12-noyabr, Oziq-ovqat, 245 000 so'm".
// =============================================================================

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hamyon/core/domain/money.dart';
import 'package:hamyon/core/domain/syncable.dart';
import 'package:hamyon/features/transactions/domain/entities/transaction_type.dart';

part 'transaction.freezed.dart';

@freezed
abstract class Transaction with _$Transaction implements Syncable {
  // `@Assert` - konstruktorda tekshiruv (faqat debug rejimda ishlaydi).
  // Noto'g'ri obyekt yaratilishi bilan xato beradi, keyinroq emas.
  // Summa doim MUSBAT: yo'nalishni `type` belgilaydi.
  // Diqqat: xabar ichida apostrof (') ishlatmang, freezed uni
  // bitta qo'shtirnoq ichiga generatsiya qiladi va kod buziladi.
  //
  // Nega `const` yo'q? `const` konstruktordagi assert faqat KOMPILYATSIYA
  // vaqtida hisoblanadigan ifodani qabul qiladi. `createdAt.isUtc` esa
  // runtime'da hisoblanadi, shuning uchun bu konstruktor `const` emas.
  @Assert('amount.minorUnits > 0', 'summa musbat emas')
  @Assert('createdAt.isUtc', 'createdAt UTC emas')
  @Assert('updatedAt.isUtc', 'updatedAt UTC emas')
  factory({
    required String id,
    required TransactionType type,
    required Money amount,
    required String categoryId,

    /// Operatsiya QACHON bo'lgani (foydalanuvchi tanlaydi).
    /// `createdAt` dan farqi: kechagi xarajatni bugun kiritish mumkin.
    required DateTime occurredAt,
    required DateTime createdAt,
    required DateTime updatedAt,
    String? note,
    DateTime? deletedAt,
  }) = _Transaction;

  // Yangi operatsiya yaratish uchun qulay "fabrika".
  // `id` va `now` TASHQARIDAN beriladi: domain tasodif va soatga bog'liq
  // emas, shuning uchun testda natija doim bir xil (deterministik).
  //
  // Dart 3.14: nomli factory - `factory create(...)` (nuqtasiz).
  factory create({
    required String id,
    required DateTime now,
    required TransactionType type,
    required Money amount,
    required String categoryId,
    DateTime? occurredAt,
    String? note,
  }) {
    final utcNow = now.toUtc();
    return Transaction(
      id: id,
      type: type,
      amount: amount,
      categoryId: categoryId,
      occurredAt: (occurredAt ?? now).toUtc(),
      createdAt: utcNow,
      updatedAt: utcNow,
      note: note,
    );
  }

  // Getter va metodlar qo'shish uchun freezed'ga private konstruktor kerak.
  const new _();

  /// Balansga ta'siri: daromad musbat, xarajat manfiy.
  Money get signedAmount => Money(amount.minorUnits * type.sign);

  /// Soft delete: yozuv o'chirilmaydi, belgi qo'yiladi.
  /// `updatedAt` ham yangilanadi, aks holda sync bu o'zgarishni ko'rmaydi.
  Transaction markDeleted(DateTime now) {
    final utcNow = now.toUtc();
    return copyWith(deletedAt: utcNow, updatedAt: utcNow);
  }

  /// O'chirishni bekor qilish ("Qaytarish"). `updatedAt` yana yangilanadi:
  /// sync'da qayta tiklash o'chirishdan KEYIN bo'lgani ko'rinsin
  /// (last-write-wins).
  Transaction restore(DateTime now) =>
      copyWith(deletedAt: null, updatedAt: now.toUtc());
}
