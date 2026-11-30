# 💰 Hamyon

Shaxsiy xarajatlarni hisobga olish uchun zamonaviy ilova. Dizayn toza, iOS uslubida.
**Bitta kod bazadan** iOS, Android, Web, Windows, macOS va Linux uchun ishlaydi.

🌐 **Web demo:** https://dastonrajapboyev.github.io/hamyon/
(har `main`ga push'da [GitHub Actions](.github/workflows/deploy-web.yml) orqali avtomatik yangilanadi)

> Loyiha bir vaqtning o'zida **Flutter darsligi** ham: har bir bosqich
> [`docs/lessons/`](docs/lessons/) papkasida batafsil tushuntirilgan.

## ✨ Imkoniyatlar (reja)

- [x] Daromad va xarajatlarni kiritish
- [ ] Kategoriyalar
- [ ] Oylik statistika va grafiklar
- [x] Light / Dark rejim
- [ ] 3 til: O'zbek, Русский, English
- [ ] Offline-first: internetsiz ishlaydi (lokal SQLite)
- [ ] Cloud sinxronizatsiya

## 🏗 Arxitektura

**Feature-first Clean Architecture**:

```
lib/
├── main.dart              # Kirish nuqtasi
├── app/                   # Ilova darajasi: App widget, router, tema
├── core/                  # Umumiy kod: design system, utils
└── features/              # Har bir feature mustaqil modul
    └── <feature>/
        ├── domain/        # Biznes mantiq (entity, repository interfeysi)
        ├── data/          # Ma'lumot manbalari (database, API)
        └── presentation/  # UI: ekranlar, widget'lar, controller'lar
```

**Bog'liqlik qoidasi:** `presentation → domain ← data`.
`domain` hech narsaga bog'liq emas (sof Dart).

## 🧰 Texnologiyalar

| Vazifa           | Paket                                                                                                                                 |
| ---------------- | ------------------------------------------------------------------------------------------------------------------------------------- |
| UI               | [`cupertino_ui`](https://pub.dev/packages/cupertino_ui)                                                                               |
| State management | [`flutter_riverpod`](https://pub.dev/packages/flutter_riverpod) + [`riverpod_generator`](https://pub.dev/packages/riverpod_generator) |
| Navigatsiya      | [`go_router`](https://pub.dev/packages/go_router)                                                                                     |
| Modellar         | [`freezed`](https://pub.dev/packages/freezed)                                                                                         |
| ID               | [`uuid`](https://pub.dev/packages/uuid) (v7)                                                                                          |
| Database         | [`drift`](https://pub.dev/packages/drift) (SQLite, web'da WASM)                                                                       |
| Lint             | [`very_good_analysis`](https://pub.dev/packages/very_good_analysis)                                                                   |
| Backend          | Cloudflare Workers + [Hono](https://hono.dev) + D1 (SQLite) + [Drizzle](https://orm.drizzle.team) + Zod/OpenAPI (`server/`)           |

## 🚀 Ishga tushirish

```bash
flutter pub get
flutter run -d chrome      # Web
flutter run -d windows     # Windows (Visual Studio C++ kerak)
flutter run                # Ulangan telefon / emulator
```

Backend (`server/`, Node 22 + pnpm):

```bash
cd server
pnpm install
pnpm db:migrate:local      # lokal D1 bazaga migratsiyalar
pnpm dev                   # http://localhost:8787/health, /docs (Swagger UI)
pnpm test                  # testlar workerd runtime'ida
```

## ✅ Sifat tekshiruvi

```bash
flutter analyze            # Lint
flutter test               # Testlar
dart format .              # Formatlash
```

## 📚 Darslar

| #   | Mavzu                                                 | Holat |
| --- | ----------------------------------------------------- | ----- |
| 01  | [Loyiha sozlamalari](docs/lessons/01-setup.md)        | ✅    |
| 02  | [Design system](docs/lessons/02-design-system.md)     | ✅    |
| 03  | [Navigatsiya](docs/lessons/03-navigation.md)          | ✅    |
| 04  | [Domain modellari](docs/lessons/04-domain-models.md)  | ✅    |
| 05  | [Database (Drift)](docs/lessons/05-database.md)       | ✅    |
| 06  | [State (Riverpod)](docs/lessons/06-state-riverpod.md) | ✅    |
| 07  | [Bosh ekran](docs/lessons/07-home-screen.md)          | ✅    |
| 08  | [Xarajat qo'shish](docs/lessons/08-add-transaction.md) | ✅    |
| 09  | [Backend: Hono + D1](docs/lessons/09-backend-setup.md) | ✅    |
| 10  | Backend: Auth                                         | ⏳    |
| 11  | Backend: Sync API                                     | ⏳    |
| 12  | Flutter'da sync                                       | ⏳    |
| 13  | Statistika                                            | ⏳    |
| 14  | Sozlamalar va tillar                                  | ⏳    |
| 15  | Testlar                                               | ⏳    |
| 16  | CI/CD va release                                      | ⏳    |
