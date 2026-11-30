# 08-dars: Operatsiya qo'shish (forma, iOS sheet)

## 🎯 Maqsad
- iOS sheet (`showCupertinoSheet`): pastdan chiqadi, natija qaytaradi
- Forma holati UI'dan alohida: `TransactionDraft` + `TransactionForm` controller
- Summa maydoni: `TextInputFormatter` bilan jonli formatlash (`245 000`)
- Kategoriya tanlash to'ri, sana tanlagich, izoh
- Validatsiya: "Saqlash" faqat forma to'liq bo'lganda yoqiladi
- `ConsumerStatefulWidget` va `TextEditingController` hayot sikli
- Bonus: web versiya GitHub Pages'ga avtomatik deploy qilinadi

---

## 1. Fayllar

```
lib/core/formatting/amount_input.dart           # AmountInputFormatter, parseAmount
lib/features/transactions/presentation/add_transaction/
├── add_transaction_sheet.dart                  # sheet UI + showAddTransactionSheet()
├── category_picker.dart                        # ikonkalar to'ri
├── transaction_draft.dart                      # forma holati (freezed)
└── transaction_form_controller.dart            # forma qoidalari (@riverpod)
.github/workflows/deploy-web.yml                # GitHub Pages deploy
```

Kirish nuqtalari: bosh ekrandagi **"Daromad" / "Xarajat"** tugmalari va nav
bar'dagi **"+"** tugmasi.

## 2. Sheet: natija qaytaradigan modal

```dart
final id = await showAddTransactionSheet(context, type: TransactionType.expense);
// id == null -> bekor qilindi
```

```dart
showCupertinoSheet<String>(
  context: context,
  scrollableBuilder: (context, scrollController) => AddTransactionSheet(...),
);
// Sheet ichida:
Navigator.of(context).pop(id);   // natija bilan yopish
```

React'dagi "promise qaytaradigan modal" pattern'i:
`const result = await openModal(<AddForm />)`.

`scrollController` sheet ichidagi scroll va "pastga surib yopish" imo-ishorasini
kelishtiradi: ro'yxat tepasida bo'lsangiz, pastga surish sheet'ni yopadi.

**Natijani kutish shart emasmi?** Bosh ekran natijadan foydalanmaydi: saqlangan
operatsiya baza Stream'i orqali ro'yxatga **o'zi** tushadi. `id` keyinchalik
kerak bo'ladi (masalan, "Bekor qilish" snackbar'i yoki yangi qatorni ajratib
ko'rsatish uchun).

## 3. Draft ≠ Entity

| | `Transaction` (domain) | `TransactionDraft` (forma) |
|---|---|---|
| Summa | `Money` (musbat, majburiy) | `Money?` (hali yozilmagan bo'lishi mumkin) |
| Kategoriya | `String` (majburiy) | `String?` (hali tanlanmagan) |
| Maqsad | to'g'ri ma'lumot | foydalanuvchi yozayotgan ma'lumot |

React Hook Form'dagi "form values" va backend'ga ketadigan DTO farqi.
Ikkalasini bitta class qilsak, domain'dagi kafolatlar (`@Assert`) buziladi.

```dart
String? get amountError { ... }   // UI qizil matn bilan ko'rsatadi
bool get canSubmit => amount != null && amountError == null && categoryId != null ...;
```

Bo'sh summa **xato emas**: foydalanuvchi hali yozmagan. Faqat "Saqlash" o'chiq turadi.

## 4. Forma controller: qoidalar bitta joyda

```dart
@riverpod
class TransactionForm extends _$TransactionForm {
  @override
  TransactionDraft build({required TransactionType initialType}) => ...;

  void setType(TransactionType type) =>
      state = state.copyWith(type: type, categoryId: null);  // kategoriya tozalanadi
  void setDate(DateTime day) { ... }    // tanlangan kun + hozirgi soat
  Future<String> submit() { ... }       // bo'sh izoh -> null
}
```

| Qoida | Nega |
|---|---|
| Tur o'zgarsa kategoriya tozalanadi | "Oziq-ovqat" daromad bo'lib saqlanmasin |
| Sana: tanlangan kun + **hozirgi soat** | Kechagi 2 ta xarajat kiritilgan tartibda tursin |
| Kelajakdagi sana → hozir | Picker cheklaydi, controller ham himoya qiladi (ikki qavat) |
| Bo'sh izoh → `null` | Bazada `''` va `NULL` aralashmasin |

**autoDispose:** sheet yopilishi bilan forma holati o'chadi, keyingi safar
forma toza ochiladi. Family parametri (`initialType`) har bir tur uchun alohida holat beradi.

React bilan solishtirish: forma mantiqini `useTransactionForm()` custom hook'iga
chiqarish. Farqi shundaki, bu yerda uni **widget'siz** test qilish mumkin
(`transaction_form_test.dart`).

## 5. Summa maydoni: `TextInputFormatter`

```dart
CupertinoTextField(
  keyboardType: TextInputType.number,
  inputFormatters: [AmountInputFormatter()],   // "245000" -> "245 000"
  onChanged: (text) => form.setAmount(parseAmount(text)),
)
```

`formatEditUpdate(oldValue, newValue)` har bir o'zgarishda chaqiriladi va
ekranga chiqadigan qiymatni qaytaradi. React'da buni `onChange` ichida
`setValue(format(e.target.value))` bilan qilardik, lekin u yerda kursor sakrab
ketadi. Flutter'da kursor (`selection`) ham formatter'ning o'zida boshqariladi.

- Faqat raqamlar qoladi, boshidagi nollar olib tashlanadi.
- 13 xonadan oshsa (1 trillion), o'zgarish **qabul qilinmaydi** (`return oldValue`).
- Guruhlash `groupDigits` orqali, `formatMoney` bilan bir xil funksiya.

## 6. `ConsumerStatefulWidget` va controller'lar

```dart
class _AddTransactionSheetState extends ConsumerState<AddTransactionSheet> {
  final _amountController = TextEditingController();

  @override
  void dispose() {
    _amountController.dispose();   // majburiy! aks holda memory leak
    super.dispose();
  }
}
```

| React | Flutter |
|---|---|
| `useRef(new Controller())` | `State` ichidagi `final` field |
| `useEffect(() => () => c.dispose(), [])` | `dispose()` metodi |
| `props.initialType` | `widget.initialType` |
| `isMounted` tekshiruvi | `if (!mounted) return;` (`await`dan keyin) |

**Qoida:** `ref.watch` `build` ichida, `ref.read` callback'larda
(`onChanged`, `onPressed`, `_submit`).

## 7. Kategoriya to'ri

```dart
Wrap(spacing: 8, runSpacing: 12, children: [for (final c in categories) _CategoryChip(...)])
```
- `Wrap` - CSS'dagi `flex-wrap: wrap` + `gap`.
- `AnimatedContainer` - tanlanganda halqa silliq paydo bo'ladi (`transition`).
- `Semantics(button: true, selected: ...)` - VoiceOver/TalkBack uchun
  (`role="button" aria-pressed`).

## 8. Widget testi topgan haqiqiy xato 🐞

Test "Daromad" segmentini bosdi, lekin hech narsa o'zgarmadi. Diagnostika
koordinatalarni o'lchadi:

```
navbar rect:  (0, 48) - (800, 92)
seg rect:     (16, 64) - (784, 96)      <- segment nav bar OSTIDA!
mq padding in listview: top 44
```

Segment ekranda xira nav bar **ortida yashirinib** turgan edi. Foydalanuvchi uni
qisman ko'rardi, lekin bosa olmasdi.

**Sabab:** `CupertinoPageScaffold` kontent xira nav bar ostidan o'tishi uchun
yuqori joyni `MediaQuery.padding.top` orqali bildiradi. `ListView` uni faqat
`padding` **berilmaganda** o'zi qo'shadi. Biz `padding: EdgeInsets.only(bottom: 32)`
yozib, uni bekor qilib qo'ygan edik.

**Birinchi urinish ham ishlamadi:** `MediaQuery.paddingOf(context)` 0 qaytardi,
chunki `build` dagi `context` scaffold'dan **yuqorida** turadi, 44 esa
scaffold'dan **pastda** qo'shiladi.

**Yechim:** `padding`ni umuman bermaslik, pastki bo'shliqni esa oxirgi
element (`SizedBox`) sifatida qo'shish.

**Saboq:** widget testlari faqat mantiqni emas, **layout**ni ham tekshiradi.
`tester.tap` widget boshqa narsa ostida qolgan bo'lsa ogohlantiradi:
`derived an Offset that would not hit test on the specified widget`.

## 9. Bonus: GitHub Pages deploy

`.github/workflows/deploy-web.yml` har `main`ga push'da quyidagilarni bajaradi:
```
flutter analyze -> flutter test -> flutter build web --base-href /hamyon/ -> deploy
```
- Testlar yiqilsa, deploy **bo'lmaydi**.
- `--base-href /hamyon/` - sayt `username.github.io/hamyon/` da ochiladi.
- `404.html` = `index.html` - SPA fallback (16-darsda `#`siz URL'ga o'tganda kerak).
- Pages'da COOP/COEP header'lari yo'q, shuning uchun drift IndexedDB'da saqlaydi.

⚠️ Windows Git Bash'da `--base-href /hamyon/` argumenti `C:/Program Files/Git/hamyon/`
ga aylanib ketadi (MSYS yo'l konvertatsiyasi). Lokal build:
```bash
MSYS_NO_PATHCONV=1 flutter build web --release --base-href /hamyon/
```

---

## ▶️ Ishga tushirish

`flutter run` terminalida **`R`** bosing, so'ng:
1. Bosh ekran → **Xarajat** → summa yozing (`245000` → `245 000`).
2. Kategoriya tanlang: "Saqlash" yoqiladi.
3. Sana va izohni o'zgartiring → **Saqlash** → operatsiya ro'yxatda.
4. **Daromad**ga o'ting: kategoriyalar almashadi, tanlov tozalanadi.
5. Sheet'ni pastga surib yoping: hech narsa saqlanmaydi.

## 🔄 Yangilanish: tahrirlash, o'chirish, adaptiv sheet

UI/UX yaxshilash bosqichida quyidagilar qo'shildi.

### Sheet ortidagi qora fon
Avval `AppFrame` butun Navigator'ni 600px ustunga solib, ostiga qora fon
qo'yardi. Desktop'da sheet ochilsa, orqadagi sahifa kichrayib, kulrang ekran
o'rtasida **qora to'rtburchak** paydo bo'lardi.

| Avval | Endi |
|---|---|
| `AppFrame` = 600px + qora fon | `AppFrame` = faqat fon; 600px `AppShell` ichida (`AppMaxWidth`) |
| Hamma joyda iOS sheet | `showAppSheet`: < 700px - iOS sheet, >= 700px - markazdagi oyna |
| Fon har doim qora | `AppColors.backdrop` dinamik: dark'da qora, light'da kulrang-ko'k |

Keng ekranda iPad'dagi "form sheet" uslubi: ortidagi ekran kichraymaydi,
faqat xiralashadi. Fonni bosish yoki `Esc` oynani yopadi. React'dagi
responsive `<Dialog>` / `<Drawer>` almashinuviga o'xshaydi.

### Tahrirlash va o'chirish
- Bosh ekrandagi qator bosilsa, o'sha forma **tahrirlash** rejimida ochiladi:
  `showEditTransactionSheet(context, transaction)`.
- `TransactionForm` family'siga `Transaction? editing` parametri qo'shildi.
  Freezed `==` ni yozib bergani uchun obyektni ham family kaliti qilsa bo'ladi.
- `TransactionsController.edit`: `copyWith(..., updatedAt: now)` + `save`
  (upsert). `id` va `createdAt` o'zgarmaydi: sync'da (11-12-darslar) yozuv
  ID bo'yicha topiladi, konflikt `updatedAt` bo'yicha hal qilinadi.
- Kun o'zgartirilsa, operatsiyaning **soati saqlanadi**.
- "O'chirish" - formaning pastida, `CupertinoActionSheet` bilan tasdiq.

### Mayda, lekin sezilarli UX
- **Enter / klaviaturadagi "Tayyor"**: forma to'liq bo'lsa, saqlaydi.
- **Haptic** (telefon tebranishi): saqlash va o'chirishda. Natija
  `unawaited`: testda platforma javob bermaydi, `await` qilinsa forma
  osilib qolardi (testlar aynan shuni ushladi).
- Sana tanlagichda **"Tayyor"** tugmasi. Desktop'da pastki panellar
  butun oyna bo'ylab cho'zilmaydi.

### Surib o'chirish va "Qaytarish"
- Qatorni **chapga surish** - o'chirish (`Dismissible`). Tasdiq so'ralmaydi:
  buning o'rniga pastda 4 soniyalik **"Operatsiya o'chirildi · Qaytarish"**
  xabari (`showAppToast`). Gmail/iOS Mail uslubi: kamroq bosish, xatoni
  tuzatish mumkin. Tahrirlash oynasidagi "O'chirish" ham xuddi shunday.
- "Qaytarish" ishlashining sababi - **soft delete** (5-dars): yozuv bazada
  turibdi, `Transaction.restore` faqat `deletedAt`ni tozalaydi va
  `updatedAt`ni yangilaydi.
- `Dismissible` surilgan qator darhol daraxtdan chiqishini talab qiladi,
  baza esa asinxron. Shuning uchun bosh ekran qatorni baza yangilanguncha
  o'zi yashiradi (`_pendingDeletes`, "optimistic update").
- Toast `Overlay` orqali chiziladi (React'dagi `createPortal`). U ilova
  darajasida turadi, shuning uchun sheet yopilsa ham ko'rinadi.

| React | Flutter |
|---|---|
| `createPortal(<Toast/>, document.body)` | `Overlay.of(context, rootOverlay: true).insert(entry)` |
| `setTimeout` + cleanup | `Timer` + `dispose()`da `cancel()` |
| React Query `onMutate` (optimistic) | `_pendingDeletes` + `setState` |

### Oylar orasida o'tish
- Balans kartochkasida **‹ ›** tugmalari. Tanlangan oy - `SelectedMonth`
  (`@riverpod class`). Provider'lar nomi `currentMonth*` dan
  `selectedMonth*` ga o'zgardi: endi ular har doim ham joriy oy emas.
- Kelajakdagi oyga o'tib bo'lmaydi (tugma xiralashadi). Boshqa yil bo'lsa,
  yil ham yoziladi: "Dekabr 2025 balansi". Sarlavhani bosish joriy oyga
  qaytaradi.

## 📝 Topshiriq

1. ~~**Tahrirlash**~~ va 2. ~~**O'chirish**~~: kodda bajarildi (yuqoridagi
   bo'lim). Namuna yechim sifatida `transaction_form_controller.dart` va
   `add_transaction_sheet.dart`ni o'qib chiqing. Savol: nega `edit`
   `createdAt`ga tegmaydi?
3. Saqlangandan keyin bosh ekranda yangi qator 1 soniya ajratib (highlight)
   ko'rsatilsin. `showAddTransactionSheet` qaytargan `id`dan foydalaning.
4. ⭐ Forma o'zgartirilgan bo'lsa, sheet'ni pastga surib yopishda "O'zgarishlar
   saqlanmaydi. Chiqasizmi?" deb so'rasin. (Kalit so'zlar: `PopScope`,
   `canPop`, `onPopInvokedWithResult`.)
