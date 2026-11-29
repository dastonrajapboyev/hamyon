import 'package:flutter_test/flutter_test.dart';
import 'package:hamyon/core/domain/money.dart';
import 'package:hamyon/core/formatting/date_format.dart';
import 'package:hamyon/core/formatting/money_format.dart';

// Testda o'qish oson bo'lsin: no-break space'ni oddiy bo'shliqqa,
// haqiqiy minusni "-" ga almashtiramiz.
String _plain(String s) =>
    s.replaceAll('\u00A0', ' ').replaceAll('\u2212', '-');

void main() {
  group('formatMoney', () {
    test("minglarni ajratadi va so'm qo'shadi", () {
      expect(
        _plain(formatMoney(const Money.fromMajor(4250000))),
        "4 250 000 so'm",
      );
      expect(_plain(formatMoney(const Money.fromMajor(999))), "999 so'm");
      expect(_plain(formatMoney(const Money.fromMajor(1000))), "1 000 so'm");
      expect(_plain(formatMoney(Money.zero)), "0 so'm");
    });

    test("tiyin faqat 0 bo'lmasa ko'rsatiladi", () {
      expect(_plain(formatMoney(const Money(1250050))), "12 500,50 so'm");
      expect(_plain(formatMoney(const Money(1250005))), "12 500,05 so'm");
    });

    test('belgi rejimlari', () {
      const plus = Money.fromMajor(5000);
      const minus = Money.fromMajor(-5000);

      expect(_plain(formatMoney(minus)), "-5 000 so'm");
      expect(_plain(formatMoney(plus)), "5 000 so'm");
      expect(_plain(formatMoney(plus, sign: MoneySign.always)), "+5 000 so'm");
      expect(_plain(formatMoney(minus, sign: MoneySign.never)), "5 000 so'm");
      // Nolga belgi qo'yilmaydi.
      expect(_plain(formatMoney(Money.zero, sign: MoneySign.always)), "0 so'm");
    });

    test("valyutasiz va bo'linmaydigan bo'shliq", () {
      final text = formatMoney(
        const Money.fromMajor(1000000),
        withCurrency: false,
      );
      expect(text, '1\u00A0000\u00A0000');
    });
  });

  group('formatDayLabel', () {
    final today = DateTime(2026, 11, 29, 9);

    test('bugun va kecha', () {
      expect(
        formatDayLabel(DateTime(2026, 11, 29, 23, 59), today: today),
        'Bugun',
      );
      expect(formatDayLabel(DateTime(2026, 11, 28), today: today), 'Kecha');
    });

    test('oy boshida "kecha" oldingi oyning oxiri', () {
      expect(
        formatDayLabel(DateTime(2026, 11, 30, 22), today: DateTime(2026, 12)),
        'Kecha',
      );
    });

    test('boshqa kunlar sana bilan, boshqa yil - yil bilan', () {
      expect(formatDayLabel(DateTime(2026, 11, 3), today: today), '3-noyabr');
      expect(
        formatDayLabel(DateTime(2025, 12, 31), today: today),
        '31-dekabr, 2025',
      );
    });

    test('formatMonthName', () {
      expect(formatMonthName(DateTime(2026, 11)), 'Noyabr');
      expect(formatMonthName(DateTime(2026)), 'Yanvar');
    });
  });
}
