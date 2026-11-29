# 05-dars: Database (Drift) va repository

## 🎯 Maqsad
- Drift bilan lokal SQLite bazasi (Android, iOS, desktop **va web**)
- Jadvallar, indekslar, `FOREIGN KEY`, `CHECK` cheklovlari
- `TypeConverter`: `DateTime` va `Money` ni SQLite tiplariga aylantirish
- Domain'dagi repository interfeyslarini Drift bilan amalga oshirish
- Default kategoriyalar (seed) va migratsiya strategiyasi
- Repository'larni haqiqiy (xotiradagi) SQLite bilan test qilish

---

## 1. Fayllar

```
lib/core/database/
├── app_database.dart            # @DriftDatabase, migratsiya, seed
├── app_database.g.dart          # ⚙️ generatsiya
└── converters.dart              # DateTime <-> int ms, Money <-> int
lib/features/transactions/data/
├── tables/
│   ├── categories_table.dart
│   └── transactions_table.dart
├── mappers/row_mappers.dart     # CategoryRow <-> Category
├── seed/default_categories.dart
└── repositories/
    ├── drift_category_repository.dart
    └── drift_transaction_repository.dart
web/
├── sqlite3.wasm                 # SQLite WebAssembly (sqlite3 3.9.2)
└── drift_worker.js              # drift 2.35.4 paketidan
drift_schemas/drift_schema_v1.json   # sxema tarixi (migratsiyalar uchun)
```

## 2. Drift = Drizzle / Prisma (Dart uchun)

| Drizzle ORM (TS) | Drift (Dart) |
|---|---|
| `sqliteTable('categories', {...})` | `class Categories extends Table` |
| `text('id').primaryKey()` | `TextColumn get id => text()();` + `primaryKey` |
| `integer('x').references(() => t.id)` | `integer().references(Categories, #id)()` |
| `db.select().from(t).where(eq(t.id, x))` | `db.select(t)..where((t) => t.id.equals(x))` |
| `db.insert(t).values(v).onConflictDoUpdate(...)` | `db.into(t).insertOnConflictUpdate(v)` |
| `drizzle-kit generate` | `schemaVersion` + `onUpgrade` |
| — | `.watch()` → **Stream** (jonli so'rov) |

9-darsda serverda Drizzle bilan **aynan shu jadvallarni** yozamiz. Ikkala tomon
ham SQLite (telefonda Drift, Cloudflare'da D1), shuning uchun tuzilma deyarli
bir xil bo'ladi.

### `text()()` - nega ikkita qavs?
```dart
TextColumn get name => text().withLength(min: 1, max: 50)();
```
`text()` "builder"ni boshlaydi, `.withLength(...)` sozlaydi, oxirgi `()` esa
ta'rifni "yopadi". Drift generatori shu getter'larni o'qib SQL yozadi.

## 3. Jadvallar: muhim qarorlar

| Qaror | Nega |
|---|---|
| `@DataClassName('CategoryRow')` | Generatsiya qilingan `Category` domain'dagi `Category` bilan to'qnashmasin |
| `textEnum<TransactionType>()` | Enum **nomi** saqlanadi (`'expense'`). `intEnum` (0, 1) xavfli: enum tartibi o'zgarsa, eski ma'lumot boshqa qiymatni bildirib qoladi |
| `check(amount.isBiggerThanValue(0))` | Domain `@Assert`i faqat debug'da ishlaydi. Baza esa **har doim** tekshiradi |
| `references(Categories, #id)` | Mavjud bo'lmagan kategoriyaga operatsiya yozib bo'lmaydi |
| `@TableIndex(... #occurredAt)` | "Shu oy" so'rovlari (bosh ekran, statistika) tez ishlasin |
| `@TableIndex(... #updatedAt)` | Sync `since` so'rovi uchun (11-dars) |

⚠️ SQLite'da `FOREIGN KEY` **default holatda o'chiq**! Shuning uchun:
```dart
beforeOpen: (details) async {
  await customStatement('PRAGMA foreign_keys = ON');
},
```

## 4. `TypeConverter`: vaqt va pul

```dart
IntColumn get createdAt => integer().map(const UtcDateTimeConverter())();
IntColumn get amount    => integer().map(const MoneyConverter())();
```

SQL'da ustun `INTEGER`, Dart'da esa `DateTime` / `Money`.

**Nega drift'ning tayyor `dateTime()` ustuni emas?** U default holatda
**soniya** saqlaydi va millisekundlar yo'qoladi. Biz UTC **millisekund**
saqlaymiz, chunki:
- JS'dagi `Date.now()` va D1 bilan bir xil format: sync'da aylantirish yo'q;
- son bo'yicha saralash va solishtirish tez va aniq.

⚠️ Filtrlarda (`isBiggerOrEqualValue`) converter **ishlamaydi**, SQL tipi
(int) kutiladi. Shuning uchun repository'da `_ms(from)` yordamchisi bor.

## 5. Mapper: baza qatori ≠ domain entity

```dart
extension CategoryRowMapper on CategoryRow {
  Category toEntity() => Category(id: id, name: name, ...);
}
extension CategoryEntityMapper on Category {
  CategoriesCompanion toCompanion() => CategoriesCompanion(id: Value(id), ...);
}
```

`CategoryRow` faqat `data/` ichida yashaydi, tashqariga doim domain entity
chiqadi. Baza tuzilmasi o'zgarsa, faqat mapper o'zgaradi.

**`Companion` va `Value`:** insert/update uchun qiymatlar to'plami.
`Value(x)` - "x ni yoz", `Value.absent()` - "bu ustunga tegma". TS'dagi
`Partial<Row>` dan farqi: "null yoz" va "umuman yozma" ajratiladi.

## 6. Repository: interfeysni amalga oshirish

```dart
final class DriftTransactionRepository implements TransactionRepository {
  new(this._db, {this._clock = DateTime.now});
  ...
  @override
  Stream<List<Transaction>> watchAll({DateTime? from, DateTime? to}) {
    final query = _db.select(_table)
      ..where((t) => t.deletedAt.isNull() & ...)
      ..orderBy([(t) => OrderingTerm.desc(t.occurredAt)]);
    return query.watch().map((rows) => [for (final r in rows) r.toEntity()]);
  }
}
```

### Yangi Dart sintaksisi: private named parameter (3.14)
```dart
new(this._db, {this._clock = DateTime.now});   // field: _clock
DriftTransactionRepository(db, clock: () => fixedTime);   // chaqiruv: clock:
```
Ilgari `{DateTime Function() clock = DateTime.now} : _clock = clock` deb
yozilardi. Endi field private, parametr nomi esa `_`siz bo'ladi.

### Cascade `..`
```dart
final query = _db.select(_table)
  ..where(...)      // query.where(...)
  ..orderBy(...);   // query.orderBy(...)
```
`..` metodni chaqiradi, lekin metod natijasini emas, **obyektning o'zini**
qaytaradi. Shuning uchun natija qaytarmaydigan metodlardan zanjir yasash mumkin.

### `.watch()` - jonli so'rov
Jadvalga yozuv qo'shilsa yoki o'zgarsa, drift so'rovni qayta bajaradi va
Stream'ga yangi ro'yxat yuboradi. React Query'dagi `invalidateQueries`ni qo'lda
chaqirish shart emas. 7-darsda bosh ekran shu Stream'ga ulanadi.

## 7. Seed: default kategoriyalar

```dart
onCreate: (m) async {
  await m.createAll();
  await _seedDefaultCategories();
},
```

**Default kategoriyalar ID'si qat'iy (`'default-food'`), UUID emas.** Telefon
ham, web ham bazani yaratganda default kategoriyalarni qo'shadi. ID'lar
tasodifiy bo'lsa, sync'dan keyin har bir kategoriya ikkitadan bo'lib qolardi.

### Dart 3 record'lari
```dart
typedef _Seed = ({String id, String name, String iconKey, int colorArgb});
for (final (i, seed) in seeds.indexed) ...   // destructuring
```
Record - nomsiz, immutable kortej (TS'dagi tuple yoki inline obyekt tipi).
Kichik ma'lumot to'plamlari uchun alohida class yozish shart emas.

## 8. Migratsiyalar (keyingi darslar uchun)

```dart
@override
int get schemaVersion => 1;
```

Jadval tuzilmasi o'zgarganda:
1. `schemaVersion` ni oshiring (2).
2. `onUpgrade` da o'zgarishni yozing (`m.addColumn(...)`).
3. `dart run drift_dev schema dump lib/core/database/app_database.dart drift_schemas/`

Foydalanuvchi telefonidagi baza **o'chirib yuborilmaydi**, yangi tuzilmaga
ko'chiriladi. `drift_schemas/` har bir versiyaning nusxasini saqlaydi. Ular
yordamida migratsiya testlari yoziladi (15-dars).

## 9. Web: SQLite brauzerda

Web'da SQLite **WebAssembly**'da ishlaydi, ma'lumot esa brauzer xotirasida
(OPFS yoki IndexedDB) saqlanadi. Buning uchun `web/` papkasida 2 ta fayl turadi:

| Fayl | Manba |
|---|---|
| `sqlite3.wasm` | [sqlite3.dart releases](https://github.com/simolus3/sqlite3.dart/releases) → `sqlite3-<versiya>` |
| `drift_worker.js` | drift paketining o'zida (`<pub-cache>/drift-<versiya>/drift_worker.js`) |

⚠️ Versiyalar `pubspec.lock` dagi `sqlite3` va `drift` versiyalariga **mos**
bo'lishi kerak. Paketlar yangilansa, bu fayllar ham yangilanadi.

## 10. Testlar: mock emas, haqiqiy SQLite

```dart
setUp(() => db = AppDatabase(NativeDatabase.memory()));
tearDown(() => db.close());
```

Xotiradagi baza juda tez ishlaydi va har bir test toza bazadan boshlanadi.
SQL so'rovlarining **o'zi** ham tekshiriladi (mock bilan buni qilib bo'lmaydi).

| Jest | flutter_test |
|---|---|
| `beforeEach` / `afterEach` | `setUp` / `tearDown` |
| `await firstValueFrom(obs$)` | `await stream.first` |
| `expect(promise).rejects.toThrow(X)` | `expect(future, throwsA(isA<X>()))` |

### Stream'ni test qilish: poyga holati
Birinchi urinishda test **yiqildi**: drift birinchi so'rovni bajarguncha
`save` tugab ulgurdi va bo'sh ro'yxat umuman kelmadi. Yechim `StreamIterator`:
```dart
final ids = StreamIterator(repo.watchAll().map(...));
await ids.moveNext();  expect(ids.current, isEmpty);
await repo.save(a);
await ids.moveNext();  expect(ids.current, ['a']);
```
Har bir yozuvdan oldin oldingi natija kelganini kutamiz.

---

## ▶️ Tekshirish

```bash
dart run build_runner build
flutter test test/features/transactions/data
```

Ekranda hali o'zgarish yo'q. Baza 6-darsda Riverpod orqali ulanadi,
7-darsda esa bosh ekran ma'lumotni bazadan oladi.

## 📝 Topshiriq

1. `DriftCategoryRepository.watchAll` uchun test yozing: yangi kategoriya
   `sortOrder: -1` bilan qo'shilsa, ro'yxatda birinchi chiqishi kerak.
2. `TransactionRepository`ga `Stream<Money> watchBalance()` metodini qo'shing
   (interfeys + Drift implementatsiya). Maslahat: SQL `SUM(CASE WHEN type =
   'income' THEN amount ELSE -amount END)`, drift'da `customSelect` yoki
   `selectOnly` + `.sum()`. O'chirilganlar hisoblanmasin. Test yozing.
3. Kategoriya o'chirilsa (soft delete), unga tegishli operatsiyalar bilan
   nima bo'lishi kerak? Variantlarni yozing (ular ham o'chsinmi, "Boshqa"ga
   o'tsinmi?) va qaysi biri to'g'riligini asoslang.
4. ⭐ `note` ustuniga `withLength(max: 200)` qo'shing. Bu **sxema o'zgarishi**mi?
   `schemaVersion` ni oshirish kerakmi? (Maslahat: `withLength` SQL'da qanday
   ifodalanadi? `app_database.g.dart` ga qarang.)
