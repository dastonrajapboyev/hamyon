# Hamyon - Claude uchun loyiha konteksti

## Loyiha nima
"Hamyon" - shaxsiy xarajatlar hisobi uchun Flutter ilovasi. Bu bir vaqtda:
1. **Darslik**: foydalanuvchi Flutter'ni shu loyiha orqali o'rganmoqda.
2. **Production ilova**: Play Store / App Store / Web'ga chiqariladi, portfolio uchun.

## Foydalanuvchi haqida
- React, TypeScript, React Native (Expo) tajribasi bor. Dart/Flutter'da yangi.
- O'zbek tilida (lotin) yozadi, **javoblar o'zbek tilida bo'lsin**.
- Kod sifati senior/middle darajada bo'lishi kerak, "tutorial kod" emas.
- Windows'da ishlaydi (iOS/macOS build uchun Mac yo'q, keyin GitHub Actions macOS runner orqali qilinadi).

## Dars formati (MUHIM)
- Har bir dars bitta aniq vazifa. Kod hajmi bir darsda haddan oshib ketmasin.
- Kodning muhim qatorlariga **o'zbekcha comment**, kerakli joyda React/TS bilan solishtirish
  (masalan: `// React'dagi useState ga o'xshaydi`).
- Har bir dars uchun `docs/lessons/NN-nom.md` fayli: maqsad, tushuntirish, React↔Flutter jadvallari, oxirida **topshiriq**.
- Dars tugagach: `dart format lib test` → `flutter analyze` (0 issues) → `flutter test` → README'dagi dars jadvalini yangilash → bitta commit (`lesson NN: ...`).
- Foydalanuvchi topshiriqni bajarsa, uni tekshirib, fikr bildiring.

## Texnik qarorlar
- **Flutter 3.50 / Dart 3.14.** SDK manzili: `C:\Users\hp\dev\flutter`.
- **UI: faqat `cupertino_ui`** (`import 'package:cupertino_ui/cupertino_ui.dart';`).
  `package:flutter/cupertino.dart` va `material.dart` 3.47 dan beri deprecated, ularni ishlatmang.
  Material ishlatilmaydi, ilova `CupertinoApp` ustida, hamma platformada iOS uslubida.
- **Dart 3.14 konstruktor sintaksisi:** `const new({super.key});` (linter talab qiladi).
- Dinamik ranglar har doim `.resolveFrom(context)` bilan ishlatiladi (dark mode uchun).
- Platformalar: android, ios, web, windows, macos, linux.
- Bundle ID: `com.dastonrajapboyev.hamyon` (o'zgartirilmaydi).
- Lint: `very_good_analysis` (`public_member_api_docs` o'chirilgan).

## Arxitektura
Feature-first Clean Architecture:
```
lib/
├── main.dart
├── app/            # App widget, router, tema
├── core/           # design_system/, utils, extensions
├── l10n/           # ARB tarjimalar (uz, ru, en)
└── features/<feature>/{domain,data,presentation}/
```
Bog'liqlik: `presentation → domain ← data`. `domain` sof Dart (Flutter importsiz).

Design system: `lib/core/design_system/` (tokenlar `AppColors`, `AppSpacing`, `AppRadius`,
`AppTypography`; widget'lar `AppButton`, `AppCard`, `AppSection`, `AppIconBadge`).
Widget'larda xom `Color(...)`/raqamli padding yozilmaydi, faqat tokenlar.
Named konstruktor Dart 3.14'da: `const new primary(...)` (nuqtasiz).

## Stek (reja)
| Vazifa | Paket | Holat |
|---|---|---|
| State | flutter_riverpod (+ riverpod_generator) | ✅ qo'shilgan |
| Router | go_router (StatefulShellRoute bilan tab bar) | ✅ qo'shilgan |
| Modellar | freezed + json_serializable | 4-dars |
| Database | drift + drift_flutter (web'da ham ishlaydi) | 5-dars |
| Grafik | fl_chart | 9-dars |
| Tarjima | flutter_localizations + ARB (uz/ru/en) | 10-dars |
| Test | flutter_test + mocktail | 11-dars |

## Backend strategiyasi
- 1-bosqich: **offline-first**, faqat lokal Drift (SQLite). Backend yo'q.
- 2-bosqich: cloud sync. Foydalanuvchi TS bilgani uchun variantlar: **Supabase** (tez) yoki o'z backend'i **NestJS + PostgreSQL** (portfolio uchun kuchliroq). Repository pattern tufayli UI o'zgarmaydi.
- Ixtiyoriy: React admin/web dashboard.

## Darslar holati
| # | Mavzu | Holat |
|---|---|---|
| 01 | Loyiha sozlamalari | ✅ |
| 02 | Design system (ranglar, tipografiya, spacing tokenlari, iOS komponentlar: grouped list, card, button; light/dark) | ✅ |
| 03 | Navigatsiya (go_router, tab bar: Bosh, Statistika, Sozlamalar) | ⏭ keyingi |
| 04 | Domain modellari (Transaction, Category) | ⏳ |
| 05 | Database (Drift, repository) | ⏳ |
| 06 | State (Riverpod) | ⏳ |
| 07 | Bosh ekran | ⏳ |
| 08 | Xarajat qo'shish (forma, iOS sheet) | ⏳ |
| 09 | Statistika (grafiklar) | ⏳ |
| 10 | Sozlamalar, til, valyuta (UZS) | ⏳ |
| 11 | Testlar | ⏳ |
| 12 | CI/CD, release (Play Store, Web deploy, iOS via GitHub Actions) | ⏳ |

## Buyruqlar
```bash
flutter run -d chrome     # hozircha asosiy test platformasi
flutter analyze
flutter test
dart format lib test
```
Muhit: Android SDK va Visual Studio (C++) hali o'rnatilmagan, hozircha faqat Chrome ishlaydi.
