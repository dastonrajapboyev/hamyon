// =============================================================================
// id_generator.dart - ID YARATUVCHI
// =============================================================================
// Nega UUID v7 (v4 emas)?
//   v4: to'liq tasodifiy -> bazada indeks "sochilib" ketadi.
//   v7: boshi vaqt (millisekund), qolgani tasodifiy -> ID'lar yaratilish
//       tartibida saralanadi. SQLite/D1 indekslari uchun ancha qulay va
//       `ORDER BY id` deyarli `ORDER BY createdAt` bilan bir xil.
//
// Nega interfeys? Testlarda tasodifiy ID o'rniga oldindan ma'lum ID
// beradigan "soxta" generator ishlatamiz (6- va 15-darslar).
// =============================================================================

import 'package:uuid/uuid.dart';

abstract interface class IdGenerator {
  String newId();
}

final class UuidV7IdGenerator implements IdGenerator {
  const new();

  static const _uuid = Uuid();

  @override
  String newId() => _uuid.v7();
}
