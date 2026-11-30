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
Palitra o'zimizniki (tizim ranglari emas): `primary` #2F6BFF, `background`/`surface`/`surfacePressed`/`bar`/`separator`,
`textPrimary`/`textSecondary`, `heroStart`/`heroEnd` (balans gradienti), `backdrop` (sheet ortidagi qora).
Shrift: Inter (`assets/fonts/inter`, OFL), `AppTheme` har bir `CupertinoTextThemeData` uslubiga qo'llaydi.
`AppFrame` (`CupertinoApp.builder`): faqat Navigator ortidagi fon (`AppColors.backdrop` dinamik: dark qora, light kulrang-ko'k).
600px cheklov `AppShell` ichida (`AppMaxWidth`), Navigator butun oynani egallaydi (dialog xiralashtirishi to'liq qoplasin).
Sheet'lar faqat `showAppSheet` orqali: < `AppLayout.wideBreakpoint` (700) - `showCupertinoSheet`, keng ekranda markazdagi oyna
(builder'dagi `scrollController` nullable). Testlar default 800x600 = keng rejim; telefon rejimi uchun `tester.view.physicalSize`.
Pastdan chiqadigan popup'lar (sana, action sheet) keng ekranda `dialogMaxWidth` bilan cheklanadi.
`HapticFeedback` hech qachon `await` qilinmaydi (`unawaited`): testda javob kelmaydi, forma osilib qoladi.
`web/index.html` fon ranglari `AppColors.background` bilan bir xil saqlanadi.
`AppIconBadgeStyle.tinted` - kategoriyalar/operatsiyalar; `filled` - sozlamalar va tanlangan kategoriya.
Katta ikonkali qatorlar uchun `AppSection(dividerIndent: ...)`. Bosilgan qator: `AppColors.surfacePressed`.

Web performance: `flutter run` (debug, DDC) web'da sekin - tezlikni faqat release'da baholash.
Web'da bar'lar noshaffof (`kIsWeb ? AppColors.barOpaque : AppColors.bar`) - BackdropFilter blur chizilmaydi.
Release web build `--wasm` (skwasm, JS fallback bilan). `uses-material-design: true` qoladi: go_router material_ui'ni
import qiladi, `false` bo'lsa MaterialIcons ogohlantirishi chiqadi (tree-shaking bilan ~1KB).
Foydalanuvchi `flutter run`i ishlab turganda release build kerak bo'lsa: `git worktree add --detach $TMP/hamyon-wasm HEAD`
va o'sha nusxada build qilish (alohida `build/`, `.dart_tool/`); preview `python -m http.server 7300` (build/web ichida).
Named konstruktor Dart 3.14'da: `const new primary(...)` (nuqtasiz).

Router: `lib/app/router/` (`AppRoutes` yo'l konstantalari, `routerProvider` - Riverpod `Provider<GoRouter>`).
Tab bar: `StatefulShellRoute.indexedStack` + `lib/app/shell/app_shell.dart`. Navigatsiya asosan `context.go`.

Domain: `lib/core/domain/` (`Money` extension type - tiyinda int, `Syncable`, `IdGenerator`/UUID v7),
`lib/features/transactions/domain/` (`Transaction`, `Category`, `TransactionType`, repository interfeyslari).
freezed + Dart 3.14: `factory({...}) = _X;` (nomsiz), `factory create(...)`, `const new _();`.
`@Assert` bo'lsa factory `const` bo'lmaydi; assert xabarida apostrof ishlatilmaydi (freezed buzadi).
Vaqtlar UTC; `id`/`now` domain'ga tashqaridan beriladi. Generatsiya: `dart run build_runner build`, `*.freezed.dart` commit qilinadi.

Database: `lib/core/database/app_database.dart` (`AppDatabase(executor)` testlar uchun, `AppDatabase.defaults()` ilova uchun).
Jadvallar `features/<f>/data/tables/` (`@DataClassName('XRow')`), mapper'lar `data/mappers/`, `Drift*Repository` `data/repositories/`.
Vaqt ustunlari: `integer().map(UtcDateTimeConverter())` (UTC ms); pul: `MoneyConverter`. Enum: `textEnum`.
Filtrlarda converter ishlamaydi, ms'ga qo'lda aylantiriladi. `PRAGMA foreign_keys = ON` `beforeOpen`da.
Default kategoriyalar qat'iy ID bilan (`default-*`), sync'da dublikat bo'lmasin.
Sxema o'zgarsa: `schemaVersion++`, `onUpgrade`, `dart run drift_dev schema dump lib/core/database/app_database.dart drift_schemas/`.
Web: `web/sqlite3.wasm` (sqlite3 paketi versiyasi bilan bir xil release) va `web/drift_worker.js` (drift paketidan nusxa); paket yangilansa, ular ham yangilanadi.
Testlar: `AppDatabase(NativeDatabase.memory())`; Stream testlarida poyga bo'lmasligi uchun `StreamIterator`.
Dart 3.14 private named parameter: `new(this._db, {this._clock = DateTime.now})`, chaqiruv `clock:`.

State: faqat `@riverpod` codegen (qo'lda `Provider(...)` yozilmaydi). `keepAlive: true`: db, repository, clock, idGenerator, router.
Repository provider tipi domain interfeysi. O'qish: `presentation/providers/*_providers.dart` (Stream provider'lar);
yozish: `*Controller` (`@riverpod class`, `FutureOr<void> build`, `AsyncValue.guard`). Vaqt `clockProvider`, ID `idGeneratorProvider` orqali.
Oy oralig'i lokal vaqtda (`monthRangeOf`). Debug UI faqat `kDebugMode` (`package:flutter/foundation.dart` show kDebugMode).
Testlar: `ProviderContainer.test(overrides: [...])`; autoDispose provider'ni `read(.future)` dan oldin `listen` qilish shart.
Widget testlari: `test/helpers/pump_app.dart` `pumpHamyonApp` (xotiradagi baza). Tozalash: unmount -> `pump(100ms)` -> `db.close()`,
aks holda test osilib qoladi. Testlarni `flutter test --timeout 30s` bilan ishga tushirish.
`pumpHamyonApp(tester, database: db, overrides: [clockProvider.overrideWithValue(...)])` (`Override` - `flutter_riverpod/misc.dart`).

Formatlash: `lib/core/formatting/` (`formatMoney` + `MoneySign`, `formatDayLabel`, `formatMonthName`; 14-darsda intl'ga o'tadi).
UI "hozir"ni `clockProvider`dan oladi. Kategoriya ikonka/rangi: `category_visuals.dart` extension (`category.icon`, `category.color`).
Rang qoidasi: daromad `AppColors.income`, xarajat ro'yxatda `textPrimary`; qizil faqat ogohlantirish uchun.
Ko'rinmas/o'xshash belgilar (NBSP, U+2212) kodda faqat `\u00A0` / `\u2212` escape bilan yoziladi.

Ish jarayoni qoidalari:
- Unicode matnli fayllarni (CLAUDE.md, README, darslar) Edit tool bilan tahrirlash; Python heredoc Windows'da cp1252
  muammosini beradi. Python kerak bo'lsa: manba faqat ASCII, belgilar `chr()`/`\uXXXX`, fayllar `rb`/`wb`.
- Skript xato bersa, keyingi git buyruqlari ishlamasin (`&&` bilan bog'lash).
- Commit'dan oldin `git status` va `git diff --cached --stat`: foydalanuvchining o'z tahrirlari (masalan, README
  IDE formatlashi) va `flutter_*.png` skrinshotlar so'ralmasa commit'ga kirmasin.
- Foydalanuvchining `flutter run` jarayonini (`run -d chrome`) to'xtatmaslik; faqat o'zim ochgan PID'larni.
- `flutter build web`ni foydalanuvchining `flutter run`i ishlab turganda ISHGA TUSHIRMASLIK: ikkalasi `build/` va
  `.dart_tool/`ga yozadi, dev server buziladi ("Cannot find context", "No client connected"). Avval tekshirish:
  PowerShell `Get-CimInstance Win32_Process -Filter "Name='dart.exe'"` -> CommandLine'da `run -d chrome` bormi.
  Bor bo'lsa, release build'ni CI'ga qoldirish (`flutter analyze` + `flutter test` yetarli).
- Foydalanuvchiga web'da F5 emas, terminalda `R` (hot restart) tavsiya qilinadi; F5 debug ulanishini uzadi.
  Ulanish uzilsa: `q` -> Chrome oynasini yopish -> `flutter run -d chrome --web-port=7206`.

Deploy (web): GitHub Pages, `.github/workflows/deploy-web.yml` (main'ga push -> analyze, test, build, deploy).
Manzil `https://dastonrajapboyev.github.io/hamyon/`, build `--base-href /hamyon/`. CI'dagi `flutter-version` lokal SDK bilan bir xil bo'lsin.
Git Bash'da `/hamyon/` kabi argumentlar Windows yo'liga aylanib ketadi: `MSYS_NO_PATHCONV=1 flutter build web --base-href /hamyon/`.
Pages'da COOP/COEP header yo'q -> drift IndexedDB ishlatadi (OPFS emas); OPFS kerak bo'lsa 16-darsda Cloudflare Pages + `_headers`.
`gh` CLI o'rnatilmagan. Repo hozircha private: Pages ishlashi uchun foydalanuvchi uni public qilishi va
Settings -> Pages -> Source: GitHub Actions ni yoqishi kerak.

Tahrirlash: `showEditTransactionSheet(context, tx)`, `TransactionForm(initialType, editing: tx)`, `TransactionsController.edit`
(`copyWith` + `updatedAt`, `id`/`createdAt` o'zgarmaydi). 8-dars topshirig'ining 1-2 bandlari shu bilan bajarilgan.
O'chirish tasdiqsiz + "Qaytarish" toast (`showDeletedToast` -> `showAppToast`, `TransactionsController.restore`).
Ro'yxatda `Dismissible` + `HomeScreen._pendingDeletes` (optimistic). HomeScreen `transactionsControllerProvider`ni
`ref.listen` qilib tirik ushlaydi (toast'dagi undo shunga tayanadi). Toast testlarida timer tugashi uchun `pump(5s)`.
Oy: `selectedMonthProvider` (`SelectedMonth`), `selectedMonthTransactions/SummaryProvider` (avvalgi `currentMonth*`).
Formalar (8-dars): `presentation/add_transaction/` - `TransactionDraft` (freezed, nullable maydonlar) + `TransactionForm`
(`@riverpod class`, family `initialType`) + sheet (`showCupertinoSheet(scrollableBuilder: ...)`, natija `pop(id)`).
Summa: `AmountInputFormatter` + `parseAmount`, `maxAmountMajor` = 1 trillion. TextEditingController'lar `dispose` qilinadi.
`CupertinoPageScaffold` ichidagi `ListView`/`CustomScrollView`ga `padding` BERMASLIK (nav bar safe area yo'qoladi);
pastki bo'shliq oxirgi `SizedBox` bilan.
Testlarda generic widget: `find.byWidgetPredicate((w) => w is X)` (`find.byType(X<Object>)` mos kelmaydi).
Edit/Write tool'lari `\uXXXX` escape'larni HAQIQIY belgiga aylantirib yozadi: Dart kodida escape kerak bo'lsa,
Python skript (`chr(92) + 'u00A0'`) bilan yozish yoki belgini `String.fromCharCode(0xA0)` bilan yasash.

## Stek (reja)
| Vazifa | Paket | Holat |
|---|---|---|
| State | flutter_riverpod + riverpod_annotation/riverpod_generator (`@riverpod`) | ✅ qo'shilgan |
| Router | go_router (StatefulShellRoute bilan tab bar) | ✅ qo'shilgan |
| Modellar | freezed (domain'da JSON yo'q; json_serializable sync DTO'lari uchun 12-darsda) | ✅ qo'shilgan |
| Database | drift + drift_flutter (web'da ham ishlaydi) | ✅ qo'shilgan |
| ID | uuid (v7, klientda yaratiladi) | ✅ qo'shilgan |
| HTTP | dio | 12-dars |
| Grafik | fl_chart | 13-dars |
| Tarjima | flutter_localizations + ARB (uz/ru/en) | 14-dars |
| Test | flutter_test + mocktail | 15-dars |

## Backend strategiyasi (tanlangan)
- **Offline-first**: ilova to'liq lokal Drift (SQLite) bilan ishlaydi, backend faqat sync va auth uchun.
- **Stek:** Cloudflare Workers + **Hono** (TypeScript) + **D1** (SQLite) + **Drizzle ORM** + **Zod**
  (`@hono/zod-openapi` bilan OpenAPI). Auth: Better Auth yoki Google/Apple Sign-In + JWT.
  Foydalanuvchi oldingi loyihalarda shu stek bilan Cloudflare'da ishlagan.
- **Joylashuv:** shu repo ichida `server/` papka (Flutter kodi ildizda qoladi).
- **Sync uchun model talablari (4-darsdan boshlab majburiy):** ID klientda yaratiladigan UUID v7,
  har bir yozuvda `createdAt`, `updatedAt`, soft delete uchun `deletedAt`. Autoincrement ID ishlatilmaydi.
- **Sync API:** `POST /sync/push` (o'zgarishlar), `GET /sync/pull?since=<updatedAt>`; konflikt: last-write-wins (`updatedAt`).
- Repository pattern: UI va domain backend'dan bexabar.
- Ixtiyoriy: React admin/web dashboard.

## Darslar holati
| # | Mavzu | Holat |
|---|---|---|
| 01 | Loyiha sozlamalari | ✅ |
| 02 | Design system (ranglar, tipografiya, spacing tokenlari, iOS komponentlar: grouped list, card, button; light/dark) | ✅ |
| 03 | Navigatsiya (go_router, tab bar: Bosh, Statistika, Sozlamalar) | ✅ |
| 04 | Domain modellari (Transaction, Category; sync-ready: UUID v7, updatedAt, deletedAt) | ✅ |
| 05 | Database (Drift, repository) | ✅ |
| 06 | State (Riverpod) | ✅ |
| 07 | Bosh ekran | ✅ |
| 08 | Xarajat qo'shish (forma, iOS sheet) | ✅ |
| 09 | Backend: Hono + D1 + Drizzle sozlash (`server/`) | ✅ |
| 10 | Backend: Auth | ⏭ keyingi |
| 11 | Backend: Sync API (push/pull) | ⏳ |
| 12 | Flutter'da sync (dio, offline queue) | ⏳ |
| 13 | Statistika (grafiklar) | ⏳ |
| 14 | Sozlamalar, til, valyuta (UZS) | ⏳ |
| 15 | Testlar | ⏳ |
| 16 | CI/CD, release (Play Store, Web + Workers deploy, iOS via GitHub Actions) | ⏳ |

## Buyruqlar
```bash
flutter run -d chrome --web-port=7206   # asosiy test platformasi; o'zgarishdan keyin r (reload) yoki R (restart)
flutter analyze
flutter test --timeout 30s   # osilib qolgan test abadiy kutmasin
dart format lib test
dart run build_runner build   # freezed (keyin drift) kodini generatsiya qilish
```
Muhit: Android SDK va Visual Studio (C++) hali o'rnatilmagan, hozircha faqat Chrome ishlaydi.

## Backend (`server/`)
Node 22, **pnpm 12** (`packageManager` maydoni), TypeScript 7. Buyruqlar `server/` ichida:
```bash
pnpm install
pnpm typecheck && pnpm test          # testlar workerd runtime'ida, lokal D1
pnpm db:generate                     # schema.ts o'zgarsa -> drizzle/NNNN_*.sql (nom: npx drizzle-kit generate --name <nom>)
pnpm db:migrate:local
pnpm dev                             # :8787 /health /docs /openapi.json
pnpm cf-typegen                      # wrangler.jsonc o'zgarsa -> worker-configuration.d.ts (commit qilinadi)
```
- Tuzilma: `src/app.ts` (`createApp`, middleware: requestId, logger, secureHeaders, CORS `ALLOWED_ORIGINS`, `c.set('db')`),
  `src/routes/*` (`OpenAPIHono` + `createRoute` + Zod sxema), `src/db/schema.ts`, `src/db/client.ts`, `src/types.ts` (`AppEnv`).
- Sxema Flutter Drift jadvallarining egizagi: vaqt UTC ms int, pul tiyin int, enum text. Kalitlar `(user_id, id)`,
  transactions -> categories kompozit FK. Migratsiyalar `drizzle/` (commit qilinadi). D1'da FK default yoqiq.
- Xato formati: `{ "error": "<kod>" }`; ichki xato tafsiloti javobda yo'q.
- Testlar: `@cloudflare/vitest-plugin` (`vitest-pool-workers` DEPRECATED), `import { env, exports } from 'cloudflare:workers'`,
  migratsiyalar `test/setup.ts`da `applyD1Migrations`. Yangi cheklov uchun test yozilganda mutation bilan tekshirish.
- pnpm build skriptlari faqat `pnpm-workspace.yaml` `allowBuilds` ro'yxatidagilar (esbuild, workerd).
- `wrangler dev`ni to'xtatgandan keyin port egasini tekshirish (`Get-NetTCPConnection -LocalPort 8787`): TaskStop
  Windows'da `node`/`workerd` bolalarini qoldirib ketadi; faqat `server\node_modules`dan ishga tushganlarini to'xtatish.
- Deploy yo'q (16-dars): `database_id` soxta, foydalanuvchining Cloudflare akkauntiga hech narsa yuborilmaydi (so'ramasdan).
- `analysis_options.yaml` `server/**`ni istisno qiladi (aks holda `flutter analyze` node_modules'ni aylanib 2+ daqiqa).
