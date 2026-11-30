# 02-dars: Design system

## 🎯 Maqsad
- Rang, tipografiya va spacing **tokenlarini** yaratish
- Light / Dark rejimni dinamik ranglar orqali qo'llash
- Qayta ishlatiladigan komponentlar: `AppCard`, `AppButton`, `AppSection`, `AppIconBadge`
- Komponentlarni widget testlari bilan tekshirish

---

## 1. Nega design system?

Widget ichida `Color(0xFF34C759)` yoki `padding: 13` yozilsa, bir oydan keyin
ilovada 20 xil yashil va 15 xil bo'shliq paydo bo'ladi. Design system bu
qiymatlarni **bitta joyga** yig'adi:

```
lib/core/design_system/
├── design_system.dart          # barrel (index.ts)
├── app_theme.dart              # CupertinoThemeData
├── tokens/
│   ├── app_colors.dart         # ranglar
│   ├── app_spacing.dart        # bo'shliq + radius
│   └── app_typography.dart     # matn uslublari
└── widgets/
    ├── app_button.dart
    ├── app_card.dart
    ├── app_icon_badge.dart
    └── app_section.dart
```

| React / Web | Flutter |
|---|---|
| `tailwind.config.js` theme | `tokens/*.dart` |
| `<ThemeProvider theme={...}>` | `CupertinoApp(theme: AppTheme.theme)` |
| `useTheme()` | `CupertinoTheme.of(context)` |
| `components/ui/button.tsx` (shadcn) | `widgets/app_button.dart` |
| `index.ts` re-export | `design_system.dart` (`export '...';`) |

## 2. Tokenlar: `abstract final class`

```dart
abstract final class AppSpacing {
  static const double sm = 8;
  static const double lg = 16;
}
```

- `abstract` - obyekt yaratib bo'lmaydi (`AppSpacing()` xato).
- `final` - meros olib bo'lmaydi.
- Natija: toza "namespace". TS'dagi `export const AppSpacing = {...} as const`.

## 3. Semantik nomlar

```dart
static const income = ...;   // ✅ "nima uchun"
static const green  = ...;   // ❌ "qanday"
```

Dizayner daromad rangini ko'kka o'zgartirsa, `green` nomi yolg'on bo'lib qoladi.
`income` esa har doim to'g'ri.

## 4. Dinamik ranglar va Dark mode

```dart
static const CupertinoDynamicColor income = CupertinoDynamicColor.withBrightness(
  color: Color(0xFF248A3D),      // light
  darkColor: Color(0xFF30D158),  // dark
);

// Ishlatish:
color: AppColors.income.resolveFrom(context)
```

`resolveFrom(context)` - widget daraxtidan hozirgi rejimni (light/dark) topib,
mos rangni tanlaydi. CSS'dagi `@media (prefers-color-scheme: dark)` vazifasini
bajaradi, lekin har bir rang ichida.

⚠️ `resolveFrom` siz rang dark rejimda **o'zgarmaydi**, bu eng ko'p uchraydigan xato.

Temada `brightness` berilmagan, shuning uchun ilova tizim sozlamasiga ergashadi.
**Chrome'da sinash:** DevTools → `⋮` → More tools → Rendering →
*Emulate CSS media feature prefers-color-scheme: dark*.

## 5. Tipografiyada rang yo'q

```dart
static const TextStyle body = TextStyle(fontSize: 17, letterSpacing: -0.41);
```

Rang `DefaultTextStyle`dan meros bo'lib keladi (CSS'dagi `color: inherit`).
Boshqa rang kerak bo'lsa `copyWith`:

```dart
AppTypography.subheadline.copyWith(color: AppColors.textSecondary.resolveFrom(context))
```

`copyWith` - React'dagi `{...style, color}` spread bilan bir xil: asl obyekt
o'zgarmaydi, yangi nusxa qaytadi (immutable).

Pul uchun `AppTypography.amount` da `FontFeature.tabularFigures()` bor: raqamlar
bir xil kenglikda, summa o'zgarganda matn "sakramaydi".

## 6. `AppButton`: enum + switch expression

```dart
enum AppButtonVariant { primary, secondary, destructive }

final Widget button = switch (variant) {
  AppButtonVariant.primary     => CupertinoButton.filled(...),
  AppButtonVariant.secondary   => CupertinoButton.tinted(...),
  AppButtonVariant.destructive => CupertinoButton.tinted(color: AppColors.expense, ...),
};
```

| TypeScript | Dart |
|---|---|
| `variant: 'primary' \| 'secondary'` | `enum AppButtonVariant` |
| `const map = {primary: ..., secondary: ...}[variant]` | `switch (variant) { ... => ... }` |
| `disabled={true}` | `onPressed: null` |
| `onClick: () => void` | `VoidCallback` |

Enum'ga yangi qiymat qo'shsangiz va `switch`ga qo'shishni unutsangiz,
**kompilyator xato beradi** (exhaustiveness). TS'da buni `never` tricki bilan qilardik.

### Dart 3.14: named konstruktor
```dart
const AppButton.primary({...});   // eskicha
const new primary({...});         // yangicha (nuqtasiz!)
```
Bu darsda named konstruktor o'rniga `variant` parametri tanladik: React'dagi
`<Button variant="..." />` ga yaqinroq va bitta joyda boshqariladi.

## 7. Private: `_` prefiks

```dart
Widget _buildContent() {...}
class _BalanceCard extends StatelessWidget {...}
```

Dart'da `private` kalit so'zi yo'q. `_` bilan boshlangan nom faqat **shu fayl**
ichida ko'rinadi (TS'dagi export qilinmagan funksiya).

**Metod yoki widget class?** Kichik bo'lak uchun `_buildX()` metodi yetarli.
Kattaroq yoki mustaqil qism (`_BalanceCard`) alohida class bo'lsin: Flutter uni
alohida qayta chiza oladi va `const` qilish mumkin.

## 8. Type promotion: nega `final icon = this.icon;`?

```dart
final icon = this.icon;    // IconData?
if (icon == null) return Text(label);
Icon(icon)                 // bu yerda icon - IconData (null emas)
```

Dart **field**lar uchun null tekshiruvidan keyin ham tipni toraytirmaydi
(field getter bo'lishi mumkin). Lokal o'zgaruvchi uchun esa toraytiradi.
TS'dagi narrowing bilan bir xil, faqat qoidasi qattiqroq.

## 9. Layout: yangi tushunchalar

| CSS | Flutter |
|---|---|
| `gap: 12px` | `Row(spacing: 12, ...)` |
| `flex: 1` | `Expanded(child: ...)` |
| `width: 100%` | `SizedBox(width: double.infinity)` |
| `align-items: flex-start` | `crossAxisAlignment: CrossAxisAlignment.start` |
| `background` + `border-radius` | `DecoratedBox(decoration: BoxDecoration(...))` |
| `text-overflow: ellipsis` | `Text(..., overflow: TextOverflow.ellipsis)` |

`CustomScrollView` ichiga oddiy widget qo'yib bo'lmaydi, faqat sliver.
Oddiy widget'ni `SliverToBoxAdapter` bilan o'raymiz.

## 10. Testlar

`test/core/design_system/app_button_test.dart`:
- bosilganda `onPressed` chaqiriladi
- loading holatida spinner chiqadi va bosilmaydi
- har bir variant xatosiz chiziladi
- dark rejimda `AppColors.income` dark qiymatini oladi

| Jest / RTL | flutter_test |
|---|---|
| `describe` | `group` |
| `render(<X />)` | `tester.pumpWidget(...)` |
| `userEvent.click(el)` | `tester.tap(finder)` |
| `screen.getByText('...')` | `find.text('...')` |
| `queryByText` → `null` | `findsNothing` |

---

## ▶️ Ishga tushirish

```bash
flutter run -d chrome
flutter test
```

## 📝 Topshiriq

1. `AppButton`ga `AppButtonVariant.plain` qo'shing (fonsiz, oddiy `CupertinoButton`).
   `switch`ni yangilamasdan `flutter analyze` ishga tushiring. Qanday xato chiqadi?
2. `AppColors`ga `warning` rangini qo'shing (light: `0xFFC93400`, dark: `0xFFFF9F0A`).
3. Bosh ekrandagi "Oxirgi xarajatlar" ro'yxatiga 4-qator qo'shing: `Kommunal`,
   ikonka `CupertinoIcons.house_fill`, rang `CupertinoColors.systemTeal`.
4. Chrome DevTools orqali dark rejimni yoqing va ekran to'g'ri ko'rinishini tekshiring.
5. ⭐ `AppCard`ga ixtiyoriy `onTap` parametri qo'shing (`GestureDetector` bilan).
   Unga test yozing.

---

## 🔄 Yangilanish: dizaynni qayta ko'rib chiqish (8-darsdan keyin)

Ilova haqiqiy ma'lumot bilan ishlay boshlaganda kamchiliklar ko'rindi.
Design system aynan shu uchun kerak: o'zgarishlar asosan **tokenlar** va
**bir nechta widget**da qilindi, ekranlar deyarli o'zgarmadi.

| Muammo | Sabab | Yechim |
|---|---|---|
| Dark rejimda sheet ochilganda **oq fon** | Sheet orqadagi ekranni kichraytiradi, uning ortida hech narsa chizilmagan, web'da esa HTML sahifaning standart oq foni ko'rinadi | `AppFrame`: Navigator ortiga qora fon (`AppColors.backdrop`) + `index.html`da dark/light `background` |
| Windows/Android'da "Android" ko'rinish | iOS'dagi SF shrifti boshqa platformalarda yo'q, Flutter Roboto'ga tushadi | **Inter** shrifti ilovaga qo'shildi (`assets/fonts/inter`, SIL OFL litsenziya) |
| "Shablon" ko'rinish | Tizim ranglari (`systemBlue`, `systemGroupedBackground`) | O'z palitramiz: brend ko'k, iliq kulrang fon, dark'da `#0B0B10` |
| Keng ekranda cho'zilish | Desktop brauzerda ro'yxat 1920px ga yoyilgan | `AppFrame`: `maxWidth: 600`, markazda |
| Ko'p yorqin kvadratlar ko'zni charchatadi | Hamma ikonkalar "filled" | `AppIconBadgeStyle.tinted`: och fon + rangli ikonka |
| Balans kartochkasi ro'yxatdan ajralmaydi | Oddiy oq kartochka | Gradientli "hero" kartochka, tugmalar uning ostida |

### Shriftni butun tema bo'ylab almashtirish

```dart
static CupertinoTextThemeData _textTheme() {
  const base = CupertinoTextThemeData(primaryColor: AppColors.primary);
  TextStyle withFont(TextStyle s) => s.copyWith(fontFamily: 'Inter');
  return CupertinoTextThemeData(
    textStyle: withFont(base.textStyle),
    navLargeTitleTextStyle: withFont(base.navLargeTitleTextStyle),
    tabLabelTextStyle: withFont(base.tabLabelTextStyle),
    // ... har bir uslub
  );
}
```
Faqat `textStyle` o'zgartirilsa, nav bar, tab bar va picker **eski shriftda**
qoladi: har birining o'z uslubi bor. Standart uslublarni olib, faqat
shrift va rangni almashtiramiz. O'lcham va harf oralig'i iOS'dagidek qoladi.
`app_theme_test.dart` hamma uslub Inter'da ekanini tekshiradi.

### `CupertinoApp.builder` - ilova "layout"i

```dart
CupertinoApp.router(
  builder: (context, child) => AppFrame(child: child!),
)
```
`builder` butun Navigator'ni (hamma sahifa va sheet'larni) o'rab oladi.
React'dagi `<Layout>{children}</Layout>` ga o'xshaydi.

### Gradient va shaffoflik

| CSS | Flutter |
|---|---|
| `linear-gradient(135deg, a, b)` | `LinearGradient(begin: topLeft, end: bottomRight, colors: [a, b])` |
| `rgb(255 255 255 / 0.15)` | `Colors.white.withValues(alpha: 0.15)` |
| `box-shadow: 0 10px 24px ...` | `BoxShadow(offset: Offset(0, 10), blurRadius: 24)` |

### Ajratuvchi chiziq
Katta ikonkali qatorlarda (`TransactionTile`, 38px) iOS'ning standart
chizig'i matndan oldin boshlanib qoladi. `AppSection(dividerIndent: ...)`
chiziqni aniq matn boshidan boshlaydi. Qiymatni qatorning o'zi e'lon qiladi
(`TransactionTile.dividerIndent`), shunda o'lcham bitta joyda turadi.
