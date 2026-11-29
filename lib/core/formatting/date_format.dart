// =============================================================================
// date_format.dart - SANALARNI MATNGA AYLANTIRISH (o'zbekcha)
// =============================================================================
// 14-darsda (tarjimalar) bu `intl`ning `DateFormat`i va ARB fayllari
// bilan almashtiriladi. Hozircha oy nomlari qo'lda yozilgan.
// =============================================================================

const _months = [
  'yanvar',
  'fevral',
  'mart',
  'aprel',
  'may',
  'iyun',
  'iyul',
  'avgust',
  'sentabr',
  'oktabr',
  'noyabr',
  'dekabr',
];

/// "Noyabr" - oy nomi bosh harf bilan.
String formatMonthName(DateTime date) {
  final name = _months[date.month - 1];
  return '${name[0].toUpperCase()}${name.substring(1)}';
}

/// Kun sarlavhasi: "Bugun", "Kecha", "27-noyabr", "31-dekabr, 2025".
//
// `day` va `today` LOKAL vaqtda bo'lishi kerak (UI ko'rsatadigan vaqt).
// `today` parametr: test uchun "bugun"ni tashqaridan beramiz.
String formatDayLabel(DateTime day, {required DateTime today}) {
  final d = DateTime(day.year, day.month, day.day);
  final t = DateTime(today.year, today.month, today.day);
  // Soatlarni olib tashlab, faqat KALENDAR sanalarini solishtiramiz.
  // `today.difference(day).inDays == 1` ishonchsiz: 23:00 va ertasi kuni
  // 01:00 orasida atigi 2 soat bor, `inDays` esa 0. Yozgi vaqtga o'tish
  // (DST) bo'lgan mamlakatlarda bir kun 23 yoki 25 soat ham bo'ladi.
  // `t.day - 1` 1-sanada 0 bo'lsa, Dart o'zi oldingi oyning oxiriga o'tadi.
  if (d == t) return 'Bugun';
  if (d == DateTime(t.year, t.month, t.day - 1)) return 'Kecha';

  final base = '${d.day}-${_months[d.month - 1]}';
  return d.year == t.year ? base : '$base, ${d.year}';
}
