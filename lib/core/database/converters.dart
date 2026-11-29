// =============================================================================
// converters.dart - DART TIPI <-> SQLITE USTUNI
// =============================================================================
// SQLite'da faqat bir nechta tip bor: INTEGER, REAL, TEXT, BLOB.
// TypeConverter Dart tipini (DateTime, Money) shu tiplardan biriga va
// orqaga aylantiradi. Prisma'dagi custom scalar yoki TypeORM'dagi
// `transformer: { to, from }` bilan bir xil g'oya.
// =============================================================================

import 'package:drift/drift.dart';
import 'package:hamyon/core/domain/money.dart';

/// `DateTime` <-> UTC millisekund (INTEGER).
//
// Nega drift'ning tayyor `dateTime()` ustuni emas?
//   - Default rejimda u SONIYA saqlaydi: millisekundlar yo'qoladi va bir
//     soniya ichidagi ikki o'zgarishni sync farqlay olmaydi.
//   - Int ms Cloudflare D1'da ham, JS'da ham (`Date.now()`) bir xil:
//     sync paytida hech qanday format aylantirish kerak emas.
//   - Son bo'yicha saralash va `>=` solishtirish tez va aniq.
// Kamchiligi: mikrosekundlar saqlanmaydi (bizga kerak emas).
final class UtcDateTimeConverter extends TypeConverter<DateTime, int> {
  const new();

  @override
  DateTime fromSql(int fromDb) =>
      DateTime.fromMillisecondsSinceEpoch(fromDb, isUtc: true);

  @override
  int toSql(DateTime value) => value.toUtc().millisecondsSinceEpoch;
}

/// `Money` <-> tiyin (INTEGER).
final class MoneyConverter extends TypeConverter<Money, int> {
  const new();

  @override
  Money fromSql(int fromDb) => Money(fromDb);

  @override
  int toSql(Money value) => value.minorUnits;
}
