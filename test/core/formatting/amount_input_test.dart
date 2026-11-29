import 'package:flutter_test/flutter_test.dart';
import 'package:hamyon/core/domain/money.dart';
import 'package:hamyon/core/formatting/amount_input.dart';

// No-break space'ni (U+00A0) oddiy bo'shliqqa almashtirib solishtiramiz.
final _nbsp = String.fromCharCode(0xA0);
String _plain(String s) => s.replaceAll(_nbsp, ' ');

void main() {
  final formatter = AmountInputFormatter();

  // Foydalanuvchi maydonga `text` yozganini taqlid qiladi.
  TextEditingValue type(String text, {String old = ''}) =>
      formatter.formatEditUpdate(
        TextEditingValue(text: old),
        TextEditingValue(text: text),
      );

  group('AmountInputFormatter', () {
    test("minglarni guruhlaydi va kursorni oxiriga qo'yadi", () {
      final value = type('245000');
      expect(_plain(value.text), '245 000');
      expect(value.selection.baseOffset, value.text.length);
    });

    test("raqam bo'lmagan belgilarni va boshidagi nollarni olib tashlaydi", () {
      expect(_plain(type('1a2.3,4 5').text), '12 345');
      expect(type('007').text, '7');
    });

    test("hammasi o'chirilsa - bo'sh", () {
      expect(type('').text, isEmpty);
    });

    test("13 xonadan oshsa, o'zgarish qabul qilinmaydi", () {
      const old = '1000000000000'; // 13 xona
      expect(type('${old}0', old: old).text, old);
    });
  });

  group('parseAmount', () {
    test('formatlangan matndan summa', () {
      expect(parseAmount('245${_nbsp}000'), const Money.fromMajor(245000));
      expect(parseAmount(''), isNull);
      expect(parseAmount('abc'), isNull);
    });
  });
}
