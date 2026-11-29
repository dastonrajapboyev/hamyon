// =============================================================================
// amount_input.dart - SUMMA KIRITISH: FORMATLASH VA O'QISH
// =============================================================================
// Foydalanuvchi "245000" yozadi, maydonda "245 000" ko'rinadi.
// Saqlashda "245 000" -> Money.fromMajor(245000).
//
// React'da buni `onChange` ichida `value`ni qayta formatlab qilardik.
// Flutter'da maxsus `TextInputFormatter` bor: har bir o'zgarishda
// eski va yangi qiymatni oladi va ekranga chiqadigan qiymatni qaytaradi.
// =============================================================================

import 'package:flutter/services.dart';
import 'package:hamyon/core/domain/money.dart';
import 'package:hamyon/core/formatting/money_format.dart';

/// Kiritish mumkin bo'lgan eng katta summa: 1 trillion so'm.
/// Undan kattasi deyarli albatta xato (ortiqcha nol) va JS'da (web)
/// butun sonlar 2^53 gacha aniq: 10^12 so'm * 100 tiyin = 10^14, xavfsiz.
const maxAmountMajor = 1000000000000;

/// Faqat raqamlarni qoldiradi va minglarni guruhlaydi: "245000" -> "245 000".
final class AmountInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // `RegExp(r'\D')` - raqam bo'lmagan hamma narsa (bo'shliq, harf, nuqta).
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return TextEditingValue.empty;

    // 13 xonadan oshsa (1 trillion = 13 xona), o'zgarishni qabul qilmaymiz.
    if (digits.length > maxAmountMajor.toString().length) return oldValue;

    // `int.parse` boshidagi nollarni o'zi olib tashlaydi: "007" -> 7.
    final text = groupDigits(int.parse(digits));

    // Kursorni oxiriga qo'yamiz. Summa odatda oxiridan yoziladi, va
    // formatlashdan keyin eski kursor pozitsiyasi ma'nosini yo'qotadi.
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

/// Maydondagi matndan summa: "245 000" -> 245 000 so'm. Bo'sh -> `null`.
Money? parseAmount(String text) {
  final digits = text.replaceAll(RegExp(r'\D'), '');
  if (digits.isEmpty) return null;
  // `tryParse` - xato bo'lsa exception emas, `null` (JS'dagi `Number()` NaN).
  final major = int.tryParse(digits);
  return major == null ? null : Money.fromMajor(major);
}
