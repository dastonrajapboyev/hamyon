import 'package:flutter_test/flutter_test.dart';
import 'package:hamyon/core/domain/id_generator.dart';

void main() {
  group('UuidV7IdGenerator', () {
    const generator = UuidV7IdGenerator();

    test('UUID v7 formatida ID beradi', () {
      final id = generator.newId();

      // xxxxxxxx-xxxx-7xxx-[89ab]xxx-xxxxxxxxxxxx
      // `r'...'` - "raw string": `\` belgisi escape qilinmaydi
      // (JS'dagi `/.../` regex literal o'rnida).
      final uuidV7 = RegExp(
        '^[0-9a-f]{8}-[0-9a-f]{4}-7[0-9a-f]{3}-'
        r'[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
      );
      expect(id, matches(uuidV7));
    });

    test('ID lar takrorlanmaydi', () {
      // `List.generate` - JS'dagi `Array.from({length: 1000}, () => ...)`.
      final ids = List.generate(1000, (_) => generator.newId());

      // `toSet()` - takrorlarni olib tashlaydi (JS'dagi `new Set(ids)`).
      expect(ids.toSet(), hasLength(ids.length));
    });

    test('vaqt qismi yaratilish tartibida saralanadi', () async {
      // UUID v7'ning birinchi 48 biti (12 hex belgi) - millisekundlardagi
      // vaqt. Bitta millisekund ichidagi ID'larning qolgan (tasodifiy)
      // qismi tartibsiz, shuning uchun vaqt qismini tekshiramiz.
      String timePart(String id) => id.replaceAll('-', '').substring(0, 12);

      final first = generator.newId();
      // JS'dagi `await new Promise(r => setTimeout(r, 2))`.
      await Future<void>.delayed(const Duration(milliseconds: 2));
      final second = generator.newId();

      // `compareTo` < 0 -> birinchisi alifbo bo'yicha oldin.
      expect(timePart(first).compareTo(timePart(second)), lessThan(0));
    });
  });
}
