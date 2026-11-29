// =============================================================================
// money.dart - PUL QIYMATI (value object)
// =============================================================================
// Pulni HECH QACHON `double` da saqlamaymiz:
//   0.1 + 0.2 == 0.30000000000000004   (JS'da ham, Dart'da ham)
// Buning o'rniga eng kichik birlikda (tiyin, cent) BUTUN son saqlanadi:
//   12 500,50 so'm  ->  1 250 050 tiyin
//
// Valyuta: ilova bitta valyutada ishlaydi (sozlamada tanlanadi, 14-dars),
// shuning uchun `Money` ichida valyuta kodi yo'q.
// =============================================================================

/// Pul summasi, eng kichik birlikda (1 so'm = 100 tiyin).
//
// `extension type` (Dart 3.3+) - mavjud tipga (bu yerda `int`) YANGI NOM va
// o'z metodlarini beradi, lekin runtime'da u oddiy `int` bo'lib qoladi:
// qo'shimcha obyekt yaratilmaydi, xotira va tezlik `int` bilan bir xil.
//
// TS'dagi "branded type" ga o'xshaydi:
//   type Money = number & { readonly __brand: 'Money' };
// Farqi: Dart'da `Money` o'rniga oddiy `int` berib bo'lmaydi, kompilyator
// ushlaydi. Shuning uchun "so'm"ni "tiyin" bilan adashtirish qiyinlashadi.
extension type const Money(int minorUnits) {
  /// So'mdan yaratish: `Money.fromMajor(12500)` -> 1 250 000 tiyin.
  //
  // Extension type'da ham named konstruktor yangi sintaksisda: `new fromMajor`.
  const new fromMajor(int major) : this(major * minorPerMajor);

  static const int minorPerMajor = 100;
  static const Money zero = Money(0);

  bool get isPositive => minorUnits > 0;
  bool get isNegative => minorUnits < 0;

  // Operatorlarni qayta yozish (operator overloading). TS'da bu imkoniyat
  // yo'q, u yerda `add(a, b)` funksiya yozilardi.
  Money operator +(Money other) => Money(minorUnits + other.minorUnits);
  Money operator -(Money other) => Money(minorUnits - other.minorUnits);
  Money operator -() => Money(-minorUnits);
  bool operator <(Money other) => minorUnits < other.minorUnits;
  bool operator >(Money other) => minorUnits > other.minorUnits;
}
