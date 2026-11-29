// =============================================================================
// money_format.dart - PULNI MATNGA AYLANTIRISH
// =============================================================================
// 1250050 tiyin  ->  "12 500,50 so'm"
// 425000000      ->  "4 250 000 so'm"   (tiyin 0 bo'lsa ko'rsatilmaydi)
//
// Nega `intl` paketi emas? Hozircha bitta til va bitta valyuta. 14-darsda
// til/valyuta sozlamalari qo'shilganda `intl`ning `NumberFormat`iga
// o'tamiz. Interfeys (funksiya nomlari) o'zgarmaydi, UI ham o'zgarmaydi.
// =============================================================================

import 'package:hamyon/core/domain/money.dart';

/// Raqamlar orasidagi bo'shliq: NO-BREAK SPACE (U+00A0).
//
// Oddiy bo'shliqda qator bo'linib ketishi mumkin ("4 250" / "000 so'm").
// No-break space'da summa doim bitta qatorda turadi.
const _groupSeparator = '\u00A0';

/// Haqiqiy minus belgisi (U+2212). Oddiy "-" (tire) qisqaroq bo'ladi va
/// raqamlar bilan bir xil kenglikda emas.
const _minus = '\u2212';

enum MoneySign {
  /// Faqat manfiy bo'lsa belgi: "−5 000 so'm".
  auto,

  /// Har doim belgi: "+5 000 so'm", "−5 000 so'm" (operatsiyalar ro'yxati).
  always,

  /// Belgisiz, mutlaq qiymat: "5 000 so'm".
  never,
}

/// Pulni "4 250 000 so'm" ko'rinishida formatlaydi.
String formatMoney(
  Money money, {
  MoneySign sign = MoneySign.auto,
  bool withCurrency = true,
}) {
  final minor = money.minorUnits;
  // `.abs()` - mutlaq qiymat. `~/` - butun bo'lish, `%` - qoldiq.
  final major = minor.abs() ~/ Money.minorPerMajor;
  final cents = minor.abs() % Money.minorPerMajor;

  final buffer = StringBuffer()
    // `switch` expression bilan belgi tanlash. `(MoneySign.auto, < 0)` -
    // RECORD pattern: ikki qiymatni bir vaqtda tekshiradi.
    ..write(switch ((sign, minor)) {
      (MoneySign.never, _) => '',
      (_, < 0) => _minus,
      (MoneySign.always, > 0) => '+',
      _ => '',
    })
    ..write(groupDigits(major));

  if (cents != 0) {
    // `padLeft(2, '0')` - 5 -> "05" (JS'dagi `padStart`).
    buffer.write(',${cents.toString().padLeft(2, '0')}');
  }
  if (withCurrency) {
    buffer.write("${_groupSeparator}so'm");
  }
  // `StringBuffer` - ko'p bo'lakdan satr yig'ish (JS'dagi `parts.join('')`).
  return buffer.toString();
}

/// 4250000 -> "4 250 000" (no-break space bilan). Summa kiritish maydoni ham
/// shuni ishlatadi: ekrandagi format hamma joyda bir xil.
String groupDigits(int value) {
  final digits = value.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    // O'ngdan hisoblaganda har 3 raqamdan oldin ajratuvchi qo'yamiz.
    final fromEnd = digits.length - i;
    if (i > 0 && fromEnd % 3 == 0) buffer.write(_groupSeparator);
    buffer.write(digits[i]);
  }
  return buffer.toString();
}
