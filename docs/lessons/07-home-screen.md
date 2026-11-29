# 07-dars: Bosh ekran

## 🎯 Maqsad
- Bosh ekranni bazadagi **haqiqiy** ma'lumotga ulash
- Oy balansi kartochkasi: balans, daromad, xarajat
- Operatsiyalar ro'yxati kun bo'yicha guruhlangan ("Bugun", "Kecha", "27-noyabr")
- Pul va sanani formatlash
- Holatlar: yuklanmoqda, bo'sh, xato, ma'lumot
- Domain kalitlarini (`iconKey`, `colorArgb`) UI'ga aylantirish

---

## 1. Fayllar

```
lib/core/formatting/
├── money_format.dart          # 4 250 000 so'm
└── date_format.dart           # Bugun / Kecha / 27-noyabr
lib/features/transactions/presentation/
└── category_visuals.dart      # iconKey -> IconData, colorArgb -> Color
lib/features/home/presentation/
├── home_screen.dart
├── models/day_group.dart      # kun bo'yicha guruhlash (sof funksiya)
├── providers/home_feed_provider.dart
└── widgets/
    ├── month_summary_card.dart
    └── transaction_tile.dart
```

## 2. Ma'lumot oqimi

```
Baza (Stream) ─► currentMonthTransactionsProvider ─┐
Baza (Stream) ─► categoriesProvider ───────────────┴─► homeFeedProvider ─► HomeScreen
                                                      (JOIN + groupByDay)
Baza (Stream) ─► currentMonthTransactionsProvider ─► currentMonthSummaryProvider ─► MonthSummaryCard
```

Sozlamalardagi debug bo'limida operatsiya qo'shsangiz, bosh ekran **o'zi**
yangilanadi: ikkala ekran ham bir xil provider'larni tinglaydi.

## 3. Ikki `AsyncValue`ni birlashtirish

```dart
return switch ((transactions, categories)) {
  (AsyncData(value: final txs), AsyncData(value: final cats)) =>
      AsyncData(groupByDay(txs, {for (final c in cats) c.id: c})),
  (AsyncError(:final error, :final stackTrace), _) ||
  (_, AsyncError(:final error, :final stackTrace)) =>
      AsyncError(error, stackTrace),
  _ => const AsyncLoading(),
};
```

| Dart 3 pattern | Ma'nosi | TS'dagi o'xshashi |
|---|---|---|
| `(a, b)` record'ni `switch` qilish | ikki qiymatni bir vaqtda tekshirish | `if (a.ok && b.ok)` |
| `AsyncData(value: final txs)` | turini tekshirish + maydonni olish | `if (q.status === 'success') { const txs = q.data }` |
| `p1 \|\| p2` (or-pattern) | birortasi mos kelsa | `case 'a': case 'b':` |
| `when groups.isEmpty` (guard) | qo'shimcha shart | `case x if (...)` (TS'da yo'q) |

`{for (final c in cats) c.id: c}` - **map comprehension**. JS'dagi
`Object.fromEntries(cats.map(c => [c.id, c]))`.

## 4. Kun bo'yicha guruhlash

```dart
List<DayGroup> groupByDay(Iterable<Transaction> txs, Map<String, Category> cats)
```

- Ro'yxat allaqachon saralangan (repository `ORDER BY occurred_at DESC`),
  shuning uchun faqat **oxirgi** guruhni tekshirish yetarli. Murakkablik O(n).
- Bazada vaqt UTC, foydalanuvchi esa **o'z kunini** ko'radi: guruhlashdan oldin `.toLocal()`.
- Sof funksiya (Flutter'siz), shuning uchun oddiy unit test bilan tekshiriladi.

`DayGroup.total` - `fold` (JS'dagi `reduce`):
```dart
Money get total => items.fold(Money.zero, (sum, i) => sum + i.transaction.signedAmount);
```

## 5. Pulni formatlash

```dart
formatMoney(Money.fromMajor(4250000))                   // 4 250 000 so'm
formatMoney(tx.signedAmount, sign: MoneySign.always)    // +5 000 so'm / −245 000 so'm
formatMoney(Money(1250050))                             // 12 500,50 so'm
```

| Tafsilot | Nega |
|---|---|
| No-break space (`\u00A0`) | Summa qatorga bo'linib ketmaydi ("4 250" / "000 so'm") |
| Haqiqiy minus (`\u2212`) | Tire (`-`) qisqaroq, raqamlar bilan tekis turmaydi |
| `tabularFigures` | Raqamlar bir xil kenglikda, ustunlarda tekis turadi |
| `intl` hali yo'q | 14-darsda `NumberFormat`ga o'tamiz, funksiya nomlari o'zgarmaydi |

### ⚠️ Ko'rinmas belgilar: har doim escape
```dart
const _groupSeparator = '\u00A0';   // ✅ nima ekanligi ko'rinib turadi
const _groupSeparator = ' ';        // ❌ bo'shliqmi, NBSP'mi? Ko'z bilan ajratib bo'lmaydi
```
Bu darsda fayllarga escape o'rniga ko'rinmas belgining **o'zi** yozilib qoldi.
Testlar o'tdi, lekin kodni o'qib bo'lmasdi. Ko'rinmas va o'xshash belgilar
(NBSP, minus, turli apostroflar) doim `\uXXXX` ko'rinishida yoziladi.

## 6. Sanani formatlash

```dart
formatDayLabel(day, today: now)   // "Bugun", "Kecha", "27-noyabr", "31-dekabr, 2025"
```

"Kecha"ni `difference().inDays == 1` bilan tekshirish **noto'g'ri**:
23:00 bilan ertasi kun 01:00 orasida atigi 2 soat bor, `inDays` esa 0 bo'ladi.
To'g'ri usul - soatlarni olib tashlab, kalendar sanalarini solishtirish:
```dart
final d = DateTime(day.year, day.month, day.day);
if (d == DateTime(t.year, t.month, t.day - 1)) return 'Kecha';  // 1-sanada ham ishlaydi
```

`today` parametr sifatida beriladi (`clockProvider`dan). Testda "bugun" qat'iy bo'ladi.

## 7. Domain → UI: `extension`

```dart
extension CategoryVisuals on Category {
  IconData get icon => _icons[iconKey] ?? CupertinoIcons.tag_fill;
  Color get color => Color(colorArgb);
}
```
Domain Flutter'ni bilmaydi, UI esa `category.icon` deb yozadi. Noma'lum kalit
kelsa (masalan, yangi versiyadagi ikonka), ilova yiqilmaydi, umumiy ikonka chiqadi.

## 8. UI tafsilotlari

| Widget | Vazifasi | Web/RN'dagi o'xshashi |
|---|---|---|
| `SliverList.builder` | faqat ko'rinadigan elementlarni chizadi (lazy) | `FlatList`, react-window |
| `ValueKey(tx.id)` | ro'yxat elementini aniqlash | `key={tx.id}` |
| `FittedBox(fit: scaleDown)` | sig'masa kichraytiradi | `font-size: clamp(...)` |
| `Expanded` + `TextOverflow.ellipsis` | uzun matn kesiladi | `flex: 1; text-overflow: ellipsis` |
| `final (:transaction, :category) = item` | record destructuring | `const { transaction, category } = item` |

**Rang qoidasi:** daromad **yashil**, xarajat esa **oddiy matn rangida**.
Hamma xarajat qizil bo'lsa, ro'yxat "xavotirli" ko'rinadi. Qizil rang
ogohlantirish uchun saqlanadi (masalan, byudjet oshganda). Apple Wallet va
ko'pchilik bank ilovalari ham shunday qiladi.

**Kartochka "sakramaydi":** yuklanayotganda `TransactionSummary.empty`
ko'rsatiladi, shuning uchun kartochka o'lchami o'zgarmaydi, faqat raqamlar
almashadi. Spinner faqat ro'yxat o'rnida chiqadi.

## 9. Testlar

| Fayl | Nima |
|---|---|
| `formatting_test.dart` | minglar, tiyin, belgilar, NBSP; bugun/kecha/oy chegarasi/yil |
| `day_group_test.dart` | guruhlash, tartib, kunlik jami, kategoriyasiz |
| `home_screen_test.dart` | bo'sh holat; haqiqiy ma'lumot: balans, sarlavhalar, summalar, o'tgan oy ko'rinmasligi |

`pumpHamyonApp`ga `overrides` parametri qo'shildi:
```dart
await pumpHamyonApp(tester, database: db, overrides: [
  clockProvider.overrideWithValue(() => DateTime(2026, 11, 29, 12)),
]);
```
Vaqt qat'iy bo'lgani uchun test oyning 1-kunida ishga tushirilsa ham
("kecha" o'tgan oyga tushib qoladi) natija bir xil.

---

## ▶️ Ishga tushirish

`flutter run` terminalida **`R`** bosing. Bosh ekranda debug bo'limidan
qo'shilgan namuna xarajatlar ko'rinadi. Bo'sh bo'lsa: Sozlamalar → "Namuna
xarajat qo'shish" → Bosh tab.

## 📝 Topshiriq

1. Kun sarlavhasidagi kunlik jami ba'zan keraksiz: kunda bitta operatsiya
   bo'lsa, jami summani ko'rsatmang. Test bilan tekshiring.
2. `formatMoney`ga `compact` rejimini qo'shing: `1 250 000` → `1,25 mln`,
   `45 000` → `45 ming`. Statistika (13-dars) va tor ekranlar uchun kerak bo'ladi.
3. `MonthSummaryCard`da balans manfiy bo'lsa, rangini `AppColors.expense`
   qiling. Shu yerda qizil rang o'rinli. Nega?
4. ⭐ `homeFeedProvider` hozir joriy oyni ko'rsatadi. Bo'sh oyning 1-kunida
   foydalanuvchi o'tgan oydagi operatsiyalarini umuman ko'rmaydi. Bu UX
   muammosimi? Qanday hal qilasiz (oxirgi 30 kun? oylar orasida almashtirish?)
