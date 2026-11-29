// =============================================================================
// category.dart - KATEGORIYA ENTITY
// =============================================================================
// "Oziq-ovqat", "Transport", "Maosh"... Har bir kategoriya faqat bitta
// turga (daromad yoki xarajat) tegishli.
// =============================================================================

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hamyon/core/domain/syncable.dart';
import 'package:hamyon/features/transactions/domain/entities/transaction_type.dart';

// `part` - generatsiya qilinadigan fayl shu faylning bir qismi bo'ladi.
// `dart run build_runner build` buyrug'i `category.freezed.dart` ni yaratadi.
part 'category.freezed.dart';

// `@freezed` - immutable class uchun kerakli hamma narsani generatsiya
// qiladi: `==`/`hashCode` (qiymat bo'yicha solishtirish), `copyWith`,
// `toString`. TS'da bularni qo'lda yozardik yoki `Readonly<T>` + spread
// bilan ishlardik.
@freezed
abstract class Category with _$Category implements Syncable {
  // Dart 3.14: nomsiz factory konstruktor `factory (...)` deb yoziladi.
  // Eskicha (internetda ko'p uchraydi): `factory Category({...})`.
  // `= _Category` - haqiqiy implementatsiya generatsiya qilingan class'da.
  // `const` emas: assert'lar runtime getter (`isUtc`) ishlatadi
  // (batafsil `transaction.dart` da).
  @Assert('createdAt.isUtc', 'createdAt UTC emas')
  @Assert('updatedAt.isUtc', 'updatedAt UTC emas')
  factory({
    required String id,
    required String name,
    required TransactionType type,

    /// Ikonka kaliti (masalan, `'cart'`). Domain Flutter'ni bilmaydi,
    /// shuning uchun `IconData` emas, string. UI qatlami kalitni
    /// ikonkaga aylantiradi (7-dars).
    required String iconKey,

    /// Rang ARGB butun son ko'rinishida (`0xFFFF9500`).
    required int colorArgb,
    required DateTime createdAt,
    required DateTime updatedAt,

    /// Ro'yxatdagi tartib (kichigi yuqorida).
    @Default(0) int sortOrder,
    DateTime? deletedAt,
  }) = _Category;
}
