// Domain testlari - Flutter'siz, oddiy `test` (widget chizilmaydi).
// Jest'dagi oddiy unit test: `test('...', () => expect(...))`.
import 'package:flutter_test/flutter_test.dart';
import 'package:hamyon/core/domain/money.dart';

void main() {
  group('Money', () {
    test("fromMajor so'mni tiyinga aylantiradi", () {
      expect(const Money.fromMajor(12500).minorUnits, 1250000);
    });

    test('arifmetika va solishtirish', () {
      const a = Money(1000);
      const b = Money(250);

      expect(a + b, const Money(1250));
      expect(a - b, const Money(750));
      expect(-a, const Money(-1000));
      expect(a > b, isTrue);
      expect(b < a, isTrue);
      expect((b - a).isNegative, isTrue);
      expect(Money.zero.isPositive, isFalse);
    });

    test("double xatosi yo'q: 0.1 + 0.2 muammosi", () {
      // double: 0.1 + 0.2 = 0.30000000000000004
      // Money (tiyin): 10 + 20 = 30, aniq.
      expect(const Money(10) + const Money(20), const Money(30));
    });
  });
}
