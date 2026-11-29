# 04-dars: Domain modellari

## 🎯 Maqsad
- Domain qatlamini **sof Dart**da yozish (Flutter importsiz)
- `freezed` bilan immutable modellar: `Transaction`, `Category`
- Pulni to'g'ri saqlash: `Money` extension type (double emas!)
- Modellarni boshidan **sync'ga tayyor** qilish: UUID v7, `updatedAt`, `deletedAt`
- Repository **interfeyslari** (implementatsiya 5-darsda)

---

## 1. Fayllar

```
lib/core/domain/                  # feature'larga bog'liq bo'lmagan domain
├── money.dart                    # Money extension type
├── syncable.dart                 # sync shartnomasi
└── id_generator.dart             # UUID v7
lib/features/transactions/domain/
├── entities/
│   ├── transaction_type.dart     # enum: income / expense
│   ├── category.dart             # @freezed
│   ├── category.freezed.dart     # ⚙️ generatsiya qilingan
│   ├── transaction.dart          # @freezed
│   └── transaction.freezed.dart  # ⚙️ generatsiya qilingan
└── repositories/
    ├── transaction_repository.dart
    └── category_repository.dart
```

**Qoida:** `domain/` ichida `package:flutter` yoki `cupertino_ui` importi
**bo'lmaydi**. Shuning uchun `Category`da `IconData` emas `iconKey` (string),
`Color` emas `colorArgb` (int) saqlanadi. UI qatlami ularni ikonka va rangga
aylantiradi. Tekshirish:

```bash
grep -rn "package:flutter\|cupertino" lib/core/domain lib/features/*/domain
```

## 2. Pul: hech qachon `double`

```dart
0.1 + 0.2  // 0.30000000000000004  (JS'da ham, Dart'da ham)
```

Pul eng kichik birlikda **butun son** bo'lib saqlanadi: `12 500,50 so'm = 1 250 050 tiyin`.

```dart
extension type const Money(int minorUnits) {
  const new fromMajor(int major) : this(major * minorPerMajor);
  Money operator +(Money other) => Money(minorUnits + other.minorUnits);
}
```

### `extension type` nima?
Mavjud tipga (`int`) **yangi nom va metodlar** beradi. Runtime'da u oddiy
`int` bo'lib qoladi, shuning uchun qo'shimcha obyekt yaratilmaydi va tezlik
`int` bilan bir xil.

| TypeScript | Dart |
|---|---|
| `type Money = number & { __brand: 'Money' }` | `extension type Money(int minorUnits)` |
| `add(a, b)` funksiya | `a + b` (operator overloading) |
| brand'ni `as` bilan aylanib o'tish oson | `int` ni `Money` o'rniga berib bo'lmaydi |

## 3. `freezed`: immutable modellar

```dart
@freezed
abstract class Transaction with _$Transaction implements Syncable {
  factory({
    required String id,
    required Money amount,
    String? note,
    ...
  }) = _Transaction;
}
```

Generator nimalar yaratadi:

| Nima | TS/JS'da qanday bo'lardi |
|---|---|
| `==` / `hashCode` (qiymat bo'yicha) | `lodash.isEqual(a, b)` |
| `copyWith(note: 'x')` | `{ ...tx, note: 'x' }` |
| `toString()` | `JSON.stringify` (debug uchun) |
| hamma maydon `final` | `Readonly<Transaction>` |

```dart
buildExpense() == buildExpense()   // true  (JS'da {a:1} === {a:1} false)
```

### Kod generatsiyasi
```bash
dart run build_runner build            # bir marta
dart run build_runner watch            # fayl o'zgarganda avtomatik (Vite kabi)
```
`part 'transaction.freezed.dart';` - generatsiya qilingan fayl shu faylning
bir qismi bo'ladi. `*.freezed.dart` fayllarni **qo'lda o'zgartirmang**.
Ular git'ga commit qilinadi: repo klon qilingandan keyin ham darhol ishlaydi.

### ⚠️ Dart 3.14 + freezed: sintaksis
```dart
const factory Transaction({...}) = _Transaction;  // eskicha (internetda ko'p)
factory({...}) = _Transaction;                    // yangicha: nomsiz factory
factory create({...}) { ... }                     // nomli factory (nuqtasiz)
const new _();                                    // private konstruktor
```
`factory new(...)` deb yozib **bo'lmaydi**, kompilyator xato beradi. Nomsiz
factory shunchaki `factory(...)` ko'rinishida yoziladi.

### Getter va metod qo'shish
freezed class'ga o'z metodingizni qo'shish uchun **private konstruktor** kerak:
```dart
const new _();
Money get signedAmount => Money(amount.minorUnits * type.sign);
```

## 4. `@Assert`: noto'g'ri obyekt yaratilmasin

```dart
@Assert('amount.minorUnits > 0', 'summa musbat emas')
@Assert('createdAt.isUtc', 'createdAt UTC emas')
factory({...}) = _Transaction;
```

Bu darsda topilgan ikkita "tuzoq":
1. **`const` + assert:** `const` konstruktordagi assert faqat kompilyatsiya
   vaqtida hisoblanadigan ifodani qabul qiladi. `createdAt.isUtc` esa
   runtime'da hisoblanadi, shuning uchun factory `const` emas.
2. **Xabar ichida apostrof:** freezed xabarni `'...'` ichiga generatsiya
   qiladi. `"bo'lishi kerak"` deb yozilsa, generatsiya qilingan kod buziladi.

Assert'lar faqat **debug**da ishlaydi (release'da o'chiriladi). Ular
dasturchi xatosini ushlaydi. Foydalanuvchi kiritgan ma'lumotni tekshirish
esa forma validatsiyasining vazifasi (8-dars).

## 5. Sync'ga tayyor modellar (eng muhim qism)

```dart
abstract interface class Syncable {
  String get id;           // UUID v7, telefonda yaratiladi
  DateTime get createdAt;  // UTC
  DateTime get updatedAt;  // UTC, har o'zgarishda yangilanadi
  DateTime? get deletedAt; // soft delete
}
```

| Qaror | Nega |
|---|---|
| ID telefonda yaratiladi | Internetsiz ham yangi yozuv yaratish mumkin. Server autoincrement ID'si offline'da ishlamaydi |
| **UUID v7**, v4 emas | Boshi vaqt (ms), shuning uchun ID'lar yaratilish tartibida saralanadi. SQLite/D1 indeksi uchun qulay |
| Hamma vaqt **UTC** | Toshkent va Moskvadagi qurilmalar bir-birini to'g'ri tushunadi. Ekranda lokal vaqtga aylantiriladi |
| `updatedAt` | `GET /sync/pull?since=...` va konfliktda "oxirgi yozgan yutadi" |
| **Soft delete** (`deletedAt`) | Yozuv bazadan butunlay o'chirilsa, boshqa qurilma uning o'chirilganini bilolmaydi |

```dart
Transaction markDeleted(DateTime now) =>
    copyWith(deletedAt: now.toUtc(), updatedAt: now.toUtc());
```
O'chirish ham **o'zgarish**, shuning uchun `updatedAt` ham yangilanadi.

### `occurredAt` va `createdAt` farqi
- `occurredAt` - xarajat **qachon bo'lgani** (foydalanuvchi tanlaydi: "kecha").
- `createdAt` - ilovaga **qachon kiritilgani** (tizim belgilaydi).

### Vaqt va ID tashqaridan beriladi
```dart
Transaction.create(id: idGenerator.newId(), now: DateTime.now(), ...)
```
Domain `DateTime.now()` yoki tasodifiy ID'ni o'zi chaqirmaydi. Shunda testda
natija **har safar bir xil** bo'ladi (deterministik).

## 6. Repository interfeysi

```dart
abstract interface class TransactionRepository {
  Stream<List<Transaction>> watchAll({DateTime? from, DateTime? to});
  Future<Transaction?> getById(String id);
  Future<void> save(Transaction transaction);   // upsert
  Future<void> delete(String id);               // soft delete
}
```

| TS / JS | Dart |
|---|---|
| `Promise<T>` | `Future<T>` |
| `Observable<T>` (RxJS) | `Stream<T>` |
| `T \| null` | `T?` |
| `interface X {}` | `abstract interface class X {}` |

**Nega `Stream`?** Drift (5-dars) bazadagi o'zgarishni kuzatadi. Yangi xarajat
qo'shilsa, bosh ekran ro'yxati **o'zi** yangilanadi, qo'lda `refetch`
qilish shart emas.

## 7. Dart class modifikatorlari (qisqa)

| Modifikator | Ma'nosi | Biz qayerda ishlatdik |
|---|---|---|
| `abstract final class` | namespace, obyekt ham, meros ham yo'q | `AppColors` |
| `abstract interface class` | faqat `implements` | `Syncable`, repository'lar |
| `final class` | meros olib bo'lmaydi | `UuidV7IdGenerator` |
| `abstract class ... with _$X` | freezed modeli | `Transaction` |

---

## ✅ Testlar

```bash
flutter test test/core test/features
```
- `money_test.dart` - arifmetika, `fromMajor`, 0.1 + 0.2 muammosi yo'qligi
- `id_generator_test.dart` - UUID v7 formati, takrorlanmaslik, vaqt bo'yicha tartib
- `transaction_test.dart` - `create`, UTC, assert, `==`, `copyWith`, `signedAmount`, `markDeleted`

## 📝 Topshiriq

1. `Category`ga ham `markDeleted(DateTime now)` metodini qo'shing
   (private konstruktor kerak bo'ladi). `build_runner`ni ishga tushiring va test yozing.
2. `Money`ga `int get major` getter'ini qo'shing (`1 250 050` → `12 500`).
   Manfiy summa uchun natija qanday bo'lishi kerak? Test bilan belgilang.
3. `Transaction.create`ni shunday chaqirib ko'ring: `amount: 245000` (`Money` emas, `int`).
   Kompilyator nima deydi? `extension type`ning foydasi shu.
4. ⭐ Savol: nega `Transaction`da `Category` obyektining o'zi emas,
   faqat `categoryId` saqlanadi? Kategoriya nomi o'zgarsa nima bo'lardi?
