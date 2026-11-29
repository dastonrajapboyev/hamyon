# 06-dars: State (Riverpod)

## 🎯 Maqsad
- Riverpod 3 + kod generatsiyasi (`@riverpod`)
- Bazani, repository'larni va "xizmatlar"ni (vaqt, ID) provider orqali ulash
- O'qish uchun provider'lar (query) va yozish uchun controller (mutation)
- `AsyncValue` va Dart 3 pattern matching
- Testlarda provider'larni almashtirish (override)
- Natija: Sozlamalar ekranida bazadan kelgan **jonli** ma'lumot

---

## 1. Fayllar

```
lib/core/
├── domain/clock.dart                    # Clock typedef, monthRangeOf
├── providers/core_providers.dart        # clockProvider, idGeneratorProvider
└── database/database_provider.dart      # appDatabaseProvider
lib/features/transactions/
├── domain/entities/transaction_summary.dart     # daromad/xarajat/balans
├── data/repository_providers.dart               # interfeys -> Drift
└── presentation/providers/
    ├── transaction_providers.dart               # o'qish: categories, currentMonth...
    └── transactions_controller.dart             # yozish: add, delete
lib/features/settings/presentation/widgets/
└── database_debug_section.dart                  # debug UI
test/helpers/pump_app.dart                       # ilovani test bazasi bilan chizish
```

## 2. Provider nima?

Provider - **"qiymatni qanday yaratishni biladigan retsept"**. Riverpod uni
birinchi so'ralganda yaratadi, keshlaydi va kerakli joyga beradi.

```dart
@Riverpod(keepAlive: true)
AppDatabase appDatabase(Ref ref) {
  final db = AppDatabase.defaults();
  ref.onDispose(db.close);
  return db;
}
// Generator `appDatabaseProvider`ni yaratadi.
```

| React | Riverpod |
|---|---|
| `createContext` + `<Provider value>` | `@riverpod` funksiya (global e'lon) |
| `useContext(Ctx)` | `ref.watch(xProvider)` |
| `useQuery({queryKey, queryFn})` | `@riverpod Stream<T> x(Ref ref)` + `ref.watch` |
| `queryKey: ['categories', type]` | parametrli provider (family): `categoriesProvider(type: ...)` |
| `useMutation` | `@riverpod class XController` + metodlar |
| `useMemo(() => f(data), [data])` | derived provider: `ref.watch(a).whenData(f)` |
| `gcTime` | autoDispose (default) / `keepAlive: true` |
| `<QueryClientProvider>` | `ProviderScope` (`main.dart` da) |

**React Context'dan asosiy farqi:** provider'lar komponent daraxtiga bog'liq
emas. Ular global e'lon qilinadi, qiymatlar esa `ProviderScope` ichida yashaydi.
Testda istalgan provider'ni bitta qatorda almashtirish mumkin.

## 3. Qatlamlar provider orqali ulanadi

```
UI (ConsumerWidget)
  └─ ref.watch(currentMonthSummaryProvider)          presentation
       └─ ref.watch(currentMonthTransactionsProvider)
            └─ ref.watch(transactionRepositoryProvider)    data  -> TIP: domain interfeysi
                 └─ ref.watch(appDatabaseProvider)          core
                 └─ ref.watch(clockProvider)
```

```dart
@Riverpod(keepAlive: true)
TransactionRepository transactionRepository(Ref ref) =>   // tip - INTERFEYS
    DriftTransactionRepository(ref.watch(appDatabaseProvider), ...); // qiymat - Drift
```

UI qaysi implementatsiya kelayotganini bilmaydi. 12-darsda sync qo'shilganda
faqat shu fayl o'zgaradi. NestJS'dagi `{ provide: X, useClass: Y }` bilan bir xil.

## 4. `watch` va `read`

| | Qachon | React'dagi o'xshashi |
|---|---|---|
| `ref.watch(p)` | `build` ichida va provider ichida. O'zgarsa qayta chiziladi | `useContext`, `useQuery` |
| `ref.read(p)` | callback/metod ichida (`onTap`, `add()`). Bir martalik o'qish | `store.getState()` |
| `ref.read(p.notifier)` | controller metodini chaqirish | `mutation.mutate()` |
| `ref.listen(p, cb)` | qiymat o'zgarganda side-effect (dialog, navigatsiya) | `useEffect` |

⚠️ `build` ichida `ref.read` ishlatmang: qiymat o'zgarsa, widget yangilanmaydi.

## 5. `AsyncValue` va pattern matching

Stream/Future provider qiymati `AsyncValue<T>` bo'ladi. Bu sealed class, 3 holati bor:

```dart
Text(switch (categories) {
  AsyncData(:final value) => '${value.length}',
  AsyncError()            => 'xato',
  _                       => '…',          // AsyncLoading
})
```

TS'dagi discriminated union bilan bir xil:
```ts
switch (q.status) { case 'success': ...; case 'error': ...; default: ... }
```
`AsyncData(:final value)` - "agar `AsyncData` bo'lsa, `value` maydonini
o'zgaruvchiga ol" (destructuring pattern).

## 6. Controller: yozish amallari

```dart
@riverpod
class TransactionsController extends _$TransactionsController {
  @override
  FutureOr<void> build() {}                 // boshlang'ich state: tayyor

  Future<String> add({...}) async {
    final tx = Transaction.create(
      id: ref.read(idGeneratorProvider).newId(),
      now: ref.read(clockProvider)(),
      ...
    );
    await _run(() => ref.read(transactionRepositoryProvider).save(tx));
    return tx.id;
  }
}
```

- `state` - oxirgi amalning holati: `AsyncLoading` (spinner), `AsyncError`
  (xabar), `AsyncData` (tayyor). Bu `useMutation`dagi `isPending`/`isError`.
- `AsyncValue.guard(fn)` - try/catch o'rniga: natijani `AsyncData` yoki
  `AsyncError` qilib qaytaradi.
- Yozgandan keyin **hech narsani yangilash shart emas**: baza Stream'i yangi
  ro'yxat beradi va hamma tinglovchilar o'zi yangilanadi.

## 7. Oy oralig'i: lokal vaqt

```dart
DateRange monthRangeOf(DateTime moment) {
  final local = moment.toLocal();
  return (start: DateTime(local.year, local.month),
          end:   DateTime(local.year, local.month + 1));
}
```
"Noyabr" foydalanuvchining **lokal** vaqtida hisoblanadi. Toshkentda u
1-noyabr 00:00 (UTC+5) da boshlanadi, UTC bo'yicha esa bu 31-oktabr 19:00.
Repository bu chegaralarni UTC'ga aylantirib bazaga yuboradi.
`DateTime(2026, 13)` → `2027-01-01`: Dart oyni o'zi keyingi yilga o'tkazadi.

## 8. Testlar: override

### Widget'siz (`ProviderContainer`)
```dart
container = ProviderContainer.test(overrides: [
  appDatabaseProvider.overrideWithValue(AppDatabase(NativeDatabase.memory())),
  clockProvider.overrideWithValue(() => DateTime(2026, 11, 29, 12)),
  idGeneratorProvider.overrideWithValue(_SequentialIdGenerator()), // id-1, id-2...
]);
```
React'da `renderHook` + mock provider'lar. Vaqt va ID qat'iy bo'lgani uchun
natija **har safar bir xil**.

### Widget bilan (`pumpHamyonApp`)
```dart
await pumpHamyonApp(tester);   // HamyonApp + xotiradagi baza
```

### Bu darsda topilgan 2 ta tuzoq ⚠️

**1. autoDispose va `read(...future)`**
```dart
await container.read(categoriesProvider().future);  // ❌ ProviderDisposedException
```
`@riverpod` provider'lar default holatda **autoDispose**. Hech kim
tinglamasa, Riverpod provider'ni yuklanish paytidayoq yo'q qiladi. Yechim:
```dart
container.listen(provider, (_, _) {});              // tirik ushlab turish
final value = await container.read(provider.future); // ✅
```

**2. Widget testi abadiy osilib qoldi**

`testWidgets` **soxta vaqtda** (fake async) ishlaydi: `Timer`lar faqat
`tester.pump(...)` chaqirilganda "yuradi". Tozalash paytida:
1. widget daraxti olib tashlandi;
2. Riverpod provider'larni **timer orqali** dispose qiladi, lekin `pump`
   qilinmagani uchun timer ishlamadi va Stream obunalari ochiq qoldi;
3. `db.close()` ochiq so'rovlar tugashini kutdi va abadiy osilib qoldi.

Muammoni topish uchun qadam-baqadam `print` qiladigan diagnostika testi
yozdik. U aynan `db.close()` da to'xtashini ko'rsatdi. Yechim:
```dart
await tester.pumpWidget(const SizedBox.shrink());
await tester.pump(const Duration(milliseconds: 100));  // timer'lar ishlasin
await db.close();
```

**Saboq:** test osilib qolsa, `flutter test --timeout 30s` bilan ishga
tushiring. Shunda test abadiy kutmaydi va qaysi biri `did not complete`
bo'lgani ko'rinadi.

---

## ▶️ Ishga tushirish

`flutter run` ishlab turgan bo'lsa, terminalda **`R`** (hot restart) bosing:
yangi provider'lar qo'shilgani uchun `r` yetmaydi. Yoki qaytadan:
```bash
flutter run -d chrome --web-port=7206
```

**Sozlamalar** tabida pastga scroll qiling: **"Debug: baza"** bo'limi.
1. "Namuna xarajat qo'shish" ni bir necha marta bosing: sonlar o'zi yangilanadi.
2. Brauzerda sahifani yangilang (F5): ma'lumot **saqlanib qoladi**. Bu
   brauzer ichidagi haqiqiy SQLite (WASM).
3. Bu bo'lim release build'da ko'rinmaydi (`kDebugMode`).

## 📝 Topshiriq

1. Debug bo'limiga "Shu oy xarajati" qatorini qo'shing (`summary.expense`).
2. Debug bo'limiga "Oxirgisini o'chirish" tugmasini qo'shing:
   `currentMonthTransactionsProvider` dan birinchi elementni olib,
   `transactionsControllerProvider.notifier`ning `delete` metodini chaqiring.
   Ro'yxat bo'sh bo'lsa, tugma o'chirilgan (`onTap: null`) bo'lsin.
3. `transaction_providers_test.dart` ga test qo'shing: soat
   (`clockProvider`) 1-dekabrga o'zgartirilsa, noyabrdagi operatsiya joriy
   oy hisobiga kirmasligi kerak.
4. ⭐ Savol: `currentMonthTransactionsProvider` `clockProvider`dan vaqtni
   bir marta oladi. Ilova 30-noyabr 23:59 da ochiq qolsa, yarim tunda nima
   bo'ladi? Buni qanday hal qilish mumkin? (Kalit so'zlar: `Timer`,
   `ref.invalidateSelf`, `AppLifecycleListener`.)
