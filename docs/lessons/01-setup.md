# 01-dars: Loyiha sozlamalari

## 🎯 Maqsad
- Flutter loyihasini 6 ta platforma uchun yaratish
- Professional papka tuzilmasini tushunish
- Qat'iy lint qoidalarini yoqish
- Birinchi ekranni ishga tushirish

---

## 1. Loyiha yaratish

```bash
flutter create --org com.dastonrajapboyev --project-name hamyon \
  --platforms android,ios,web,windows,macos,linux hamyon
```

- `--org` - paket identifikatori (`com.dastonrajapboyev.hamyon`). Play Store va
  App Store ilovani shu ID orqali taniydi. **Ilova chiqqandan keyin uni o'zgartirib bo'lmaydi.**
- `--platforms` - qaysi platformalar uchun papka yaratilishi.

Har bir platformaning o'z papkasi bor (`android/`, `ios/`, `web/`...). Ularda
faqat platformaga xos sozlamalar (ikonka, ruxsatlar) turadi. **Asosiy kodimiz
hammasi `lib/` ichida va hamma platforma uchun umumiy.**

## 2. Flutter 3.47+ dagi muhim o'zgarish ⚠️

Eski darsliklarda shunday yozilgan bo'ladi:
```dart
import 'package:flutter/material.dart';   // ❌ deprecated
import 'package:flutter/cupertino.dart';  // ❌ deprecated
```

Yangi versiyalarda Material va Cupertino **alohida paketlarga** ajratilgan:
```dart
import 'package:material_ui/material_ui.dart';   // ✅
import 'package:cupertino_ui/cupertino_ui.dart'; // ✅
```

Biz faqat `cupertino_ui` ni ishlatamiz, chunki dizaynimiz to'liq iOS uslubida.

## 3. `pubspec.yaml` = `package.json`

| npm | Flutter |
|---|---|
| `package.json` | `pubspec.yaml` |
| `npm install` | `flutter pub get` |
| `npm install axios` | `flutter pub add dio` |
| `npm install -D eslint` | `flutter pub add dev:very_good_analysis` |
| `package-lock.json` | `pubspec.lock` |
| `node_modules/` | `.dart_tool/` (+ global cache) |

`version: 1.0.0+1` → `1.0.0` foydalanuvchiga ko'rinadigan versiya,
`+1` esa build raqami. Store'ga har yuklashda build raqami oshishi shart.

## 4. Papka tuzilmasi

```
lib/
├── main.dart                         # index.tsx
├── app/app.dart                      # <App />
└── features/home/presentation/
    └── home_screen.dart              # birinchi ekran
```

**Nega feature-first?** Ilova kattalashganda `screens/`, `components/`,
`hooks/` kabi texnik papkalarda fayllar aralashib ketadi. Feature-first'da
har bir funksiyaning hamma narsasi bir joyda turadi, uni o'chirish yoki
boshqa jamoaga berish oson.

## 5. Widget = Component

```dart
class HomeScreen extends StatelessWidget {   // function component
  const new({super.key});                    // props (konstruktor)

  @override
  Widget build(BuildContext context) {       // return (<JSX/>)
    return Text('Salom');
  }
}
```

| React | Flutter |
|---|---|
| `<div style={{display:'flex', flexDirection:'column'}}>` | `Column(children: [...])` |
| `<div style={{display:'flex'}}>` | `Row(children: [...])` |
| `<div style={{marginTop: 16}} />` | `SizedBox(height: 16)` |
| `useTheme()` | `CupertinoTheme.of(context)` |

### Dart 3.14: yangi konstruktor sintaksisi
```dart
const HomeScreen({super.key});   // eskicha (internetda ko'p uchraydi)
const new({super.key});          // yangicha (Dart 3.14+)
```
Ikkalasi bir xil ishlaydi. Linter bizdan yangi ko'rinishni talab qiladi.

## 6. `const` - bepul performance

```dart
const SizedBox(height: 16)
```
`const` widget faqat bir marta yaratiladi, qayta render'da Flutter uni
tekshirmay o'tkazib yuboradi. Bu React'dagi `React.memo` ga o'xshaydi,
lekin avtomatik va bepul. Linter `const` qo'yish mumkin bo'lgan joylarni o'zi eslatadi.

## 7. Dinamik ranglar

```dart
CupertinoColors.secondaryLabel.resolveFrom(context)
```
iOS ranglari light va dark rejim uchun ikki xil qiymatga ega.
`resolveFrom(context)` hozirgi rejimga mosini tanlaydi.

---

## ▶️ Ishga tushirish

```bash
flutter run -d chrome
```
Ilova ishlab turganda kodni o'zgartirib `r` bosing (**Hot Reload**),
natija darhol ko'rinadi. To'liq qayta ishga tushirish uchun `R` bosing.

## 📝 Topshiriq

1. `home_screen.dart` dagi ikonkani `CupertinoIcons.creditcard_fill` ga,
   rangini `CupertinoColors.systemGreen` ga almashtiring. Hot reload bilan natijani ko'ring.
2. "Xush kelibsiz!" ostiga yana bitta `Text` qo'shing (masalan, bugungi sana uchun joy).
3. `flutter analyze` ishga tushiring, **0 issues** bo'lishi kerak.
4. `flutter test` ishga tushiring. Topshiriq 2 dan keyin test buziladimi? Nega?
