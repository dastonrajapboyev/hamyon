# 03-dars: Navigatsiya (go_router + tab bar)

## 🎯 Maqsad
- `go_router` bilan URL asosidagi navigatsiya
- `StatefulShellRoute` orqali iOS tab bar: **Bosh**, **Statistika**, **Sozlamalar**
- Har bir tabning o'z navigatsiya steki (ichki sahifa: Sozlamalar → Ilova haqida)
- Routerni Riverpod provider qilib berish
- Navigatsiyani widget testlari bilan tekshirish

---

## 1. Fayllar

```
lib/app/
├── app.dart                    # CupertinoApp.router
├── router/
│   ├── app_routes.dart         # yo'l konstantalari
│   └── app_router.dart         # GoRouter konfiguratsiyasi (routerProvider)
└── shell/
    └── app_shell.dart          # tab bar'li layout
lib/features/
├── home/presentation/home_screen.dart
├── statistics/presentation/statistics_screen.dart
└── settings/presentation/
    ├── settings_screen.dart
    └── about_screen.dart       # /settings/about
```

## 2. go_router = React Router

| React Router / Next.js | go_router |
|---|---|
| `createBrowserRouter([...])` | `GoRouter(routes: [...])` |
| `<RouterProvider router={r} />` | `CupertinoApp.router(routerConfig: r)` |
| `{ path: '/', element: <Home/> }` | `GoRoute(path: '/', builder: (c, s) => HomeScreen())` |
| `children: [{ path: 'about' }]` | `GoRoute(routes: [GoRoute(path: 'about')])` |
| `layout.tsx` + `<Outlet />` | `StatefulShellRoute` + `navigationShell` |
| `navigate('/settings')` | `context.go('/settings')` |
| `navigate(-1)` | `context.pop()` |
| `useParams()` | `state.pathParameters` |
| `useSearchParams()` | `state.uri.queryParameters` |

Flutter'da URL web'dagidek ishlaydi: Chrome'da manzil satriga
`localhost:xxxx/#/settings/about` yozsangiz, to'g'ridan-to'g'ri shu sahifa
ochiladi (deep link). Telefonda esa shu yo'l push-bildirishnomadan yoki
havoladan ochilganda ishlaydi.

> URL'dagi `#` belgisi web'ning standart "hash" rejimi. Uni olib tashlashni
> (`usePathUrlStrategy`) 16-darsda, deploy paytida qilamiz: server SPA
> fallback'ini sozlashi kerak bo'ladi.

## 3. `go` va `push` farqi

```dart
context.go('/settings/about');   // URL'ni almashtiradi, stek URL'dan quriladi
context.push('/settings/about'); // joriy stek ustiga qo'shadi
```

- `go` - **deklarativ**: "men shu manzildaman". Router `/settings/about`
  yo'lidan `[Sozlamalar, Ilova haqida]` stekini o'zi quradi. Web va deep link
  uchun to'g'ri tanlov. Biz asosan `go` ishlatamiz.
- `push` - **imperativ**: natija qaytaradigan modal/forma uchun qulay
  (`final result = await context.push<bool>(...)`). 8-darsda ko'ramiz.

## 4. `StatefulShellRoute.indexedStack`

```dart
StatefulShellRoute.indexedStack(
  builder: (context, state, navigationShell) =>
      AppShell(navigationShell: navigationShell),
  branches: [
    StatefulShellBranch(routes: [GoRoute(path: '/', ...)]),
    StatefulShellBranch(routes: [GoRoute(path: '/statistics', ...)]),
    StatefulShellBranch(routes: [GoRoute(path: '/settings', ...)]),
  ],
)
```

- **Branch** = bitta tab. Har bir branch'ning **alohida `Navigator`i** (steki) bor.
- **`indexedStack`** = hamma tablar xotirada, faqat bittasi ko'rinadi.
  Tabdan tabga o'tganda scroll holati, ochiq sahifalar yo'qolmaydi.
- Oddiy `ShellRoute` ham bor, lekin u tab almashganda holatni saqlamaydi.

iOS odati ham qo'shilgan: **aktiv tabni qayta bossangiz, tabning boshiga qaytadi.**

```dart
navigationShell.goBranch(
  index,
  initialLocation: index == navigationShell.currentIndex,
);
```

## 5. Tab bar layout: `Stack` va `MediaQuery`

iOS'da kontent tab bar **ostidan** o'tadi, tab bar esa xira (blur) ko'rinadi.
`Column` bilan qilsak, kontent tab bar tepasida to'xtaydi va blur ko'rinmaydi.
Shuning uchun `Stack` ishlatamiz:

```dart
Stack(children: [
  MediaQuery(data: ...bottom padding = tab bar balandligi..., child: navigationShell),
  Align(alignment: Alignment.bottomCenter, child: tabBar),
])
```

| CSS | Flutter |
|---|---|
| `position: relative` konteyner | `Stack` |
| `position: fixed; bottom: 0` | `Align(alignment: Alignment.bottomCenter)` |
| `padding-bottom: env(safe-area-inset-bottom)` | `MediaQuery.of(context).padding.bottom` |

`MediaQuery` - ekran o'lchami, safe area, klaviatura balandligi haqidagi
ma'lumot. Biz uni bolalar uchun "qayta yozamiz": "pastda tab bar
balandligicha joy band". Natijada ro'yxatning oxirgi qatori tab bar ostida
qolib ketmaydi. `CupertinoTabScaffold` ichida ham aynan shunday qilingan.

## 6. Nega router - Riverpod provider?

```dart
final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(...);
  ref.onDispose(router.dispose);
  return router;
});
```

1. **Testlar izolyatsiyasi:** har bir testdagi `ProviderScope` yangi router
   oladi. Global `final router = GoRouter(...)` bo'lsa, bir testda ochilgan
   sahifa keyingi testda ham ochiq qolardi.
2. **Auth redirect (10-dars):** router `ref.watch(authProvider)` qilib,
   tizimga kirmagan foydalanuvchini login sahifasiga yo'naltira oladi.

`HamyonApp` endi `ConsumerWidget`: `build(context, ref)` va
`ref.watch(routerProvider)`. Riverpod'ni 6-darsda chuqur o'rganamiz.

## 7. Orqaga tugmasi o'zi chiqadi

`AboutScreen`da orqaga tugmasi yozilmagan. `CupertinoSliverNavigationBar`
stekda oldingi sahifa borligini ko'radi va `‹ Sozlamalar` tugmasini o'zi
qo'shadi. iOS'da chapdan o'ngga surish (swipe back) ham avtomatik ishlaydi.

## 8. Testlar

`test/app/router/navigation_test.dart`:

| Test | Nimani tekshiradi |
|---|---|
| 3 ta tab bor | tab bar yozuvlari, boshlang'ich ekran |
| tab bosilganda mos ekran ochiladi | `goBranch` |
| ichki stek holati saqlanadi | `indexedStack` |
| aktiv tabni qayta bosish | `initialLocation: true` |
| deep link | `router.go('/settings/about')` + orqaga tugmasi |

Yangi tushunchalar:

| RTL | flutter_test |
|---|---|
| `within(el).getByText('x')` | `find.descendant(of: ..., matching: find.text('x'))` |
| `await waitFor(...)` | `await tester.pumpAndSettle()` |
| `screen.getByRole('button')` | `find.byType(CupertinoNavigationBarBackButton)` |

`pumpAndSettle` - sahifa o'tish animatsiyasi tugaguncha kadrlarni "aylantiradi".
Usiz test animatsiya o'rtasida qolib ketadi.

---

## ▶️ Ishga tushirish

```bash
flutter run -d chrome
```

Sinab ko'ring:
1. Tablar orasida o'ting.
2. Sozlamalar → Ilova haqida → Bosh → Sozlamalar: "Ilova haqida" ochiq qoladi.
3. "Sozlamalar" tabini yana bosing: tab boshiga qaytadi.
4. Manzil satriga `.../#/settings/about` yozing va Enter bosing.
5. Brauzerning "orqaga" tugmasini bosing.

## 📝 Topshiriq

1. Manzil satriga mavjud bo'lmagan yo'l yozing (`/#/abc`). Nima chiqadi?
   `GoRouter`ga `errorBuilder` qo'shib, o'zimizning `NotFoundScreen`ni yarating
   (`features/` emas, `lib/app/router/` ichiga). "Bosh sahifaga qaytish" tugmasi
   `context.go(AppRoutes.home)` qilsin. Unga test yozing.
2. Bosh ekrandagi "Oxirgi xarajatlar" qatorlaridan biri bosilganda
   `/transactions/:id` sahifasiga o'tsin (Bosh tab ichidagi ichki route).
   Sahifada `state.pathParameters['id']` ni ko'rsating.
   Maslahat: `AppRoutes`ga yo'l yaratuvchi funksiya qo'shing:
   `static String transaction(String id) => '/transactions/$id';`
3. ⭐ Savol: 2-topshiriqdagi sahifani Bosh tab ichida emas, tab bar'siz
   **butun ekranda** ochish kerak bo'lsa nima qilasiz?
   (Kalit so'z: `parentNavigatorKey`.)
