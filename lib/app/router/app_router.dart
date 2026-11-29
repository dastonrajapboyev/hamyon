// =============================================================================
// app_router.dart - ROUTER KONFIGURATSIYASI
// =============================================================================
// go_router - Flutter jamoasining rasmiy routeri. URL asosida ishlaydi,
// shuning uchun web'da manzil satri, "orqaga" tugmasi va deep link'lar
// o'z-o'zidan ishlaydi. React Router / Next.js App Router'ga juda o'xshaydi:
//
//   React Router                     go_router
//   <Route path="/" element={..}/>   GoRoute(path: '/', builder: ...)
//   <Outlet />  (layout)             ShellRoute / StatefulShellRoute
//   navigate('/settings')            context.go('/settings')
//   useParams()                      state.pathParameters
// =============================================================================

import 'package:go_router/go_router.dart';
import 'package:hamyon/app/router/app_routes.dart';
import 'package:hamyon/app/shell/app_shell.dart';
import 'package:hamyon/features/home/presentation/home_screen.dart';
import 'package:hamyon/features/settings/presentation/about_screen.dart';
import 'package:hamyon/features/settings/presentation/settings_screen.dart';
import 'package:hamyon/features/statistics/presentation/statistics_screen.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_router.g.dart';

/// Ilovaning yagona `GoRouter` obyekti.
//
// Nega global `final router = GoRouter(...)` emas, Riverpod provider?
//   1) Testlarda har bir `ProviderScope` o'z routerini oladi, testlar
//      bir-biriga ta'sir qilmaydi (global o'zgaruvchi state'ni saqlab qoladi).
//   2) 10-darsda auth holatiga qarab `redirect` qilish uchun router boshqa
//      provider'larni (masalan, `authProvider`) o'qiy oladi.
//
// 6-darsda generator uslubiga o'tkazildi: `@Riverpod` funksiyadan
// `routerProvider` generatsiya qilinadi (nomi o'zgarmadi).
@Riverpod(keepAlive: true)
GoRouter router(Ref ref) {
  final router = GoRouter(
    initialLocation: AppRoutes.home,
    // Debug konsolga navigatsiya loglarini chiqaradi (faqat debug build'da).
    debugLogDiagnostics: true,
    routes: [
      // StatefulShellRoute - tab bar uchun maxsus route.
      // Har bir tab (branch) o'zining ALOHIDA navigatsiya stekiga ega:
      // Sozlamalar ichida "Ilova haqida"ga o'tib, Bosh tabga o'tsangiz va
      // qaytsangiz, "Ilova haqida" ochiq qolgan bo'ladi (iOS'dagi kabi).
      //
      // `.indexedStack` - hamma tablar xotirada turadi, faqat bittasi
      // ko'rinadi. Scroll holati va formalar yo'qolmaydi.
      // React'da har bir tab uchun alohida <Routes> va `display: none`
      // bilan yashirishga o'xshaydi.
      StatefulShellRoute.indexedStack(
        // `navigationShell` - hozirgi tab kontenti + tablar orasida
        // o'tish metodlari. Uni tab bar chizadigan "layout"ga beramiz.
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.statistics,
                builder: (context, state) => const StatisticsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.settings,
                builder: (context, state) => const SettingsScreen(),
                // Ichki route'lar: `/settings/about`.
                // Next.js'dagi `app/settings/about/page.tsx` papka
                // tuzilmasiga o'xshaydi. Ota sahifa stekda ostida qoladi,
                // shuning uchun "orqaga" tugmasi avtomatik paydo bo'ladi.
                routes: [
                  GoRoute(
                    path: AppRoutes.aboutSegment,
                    builder: (context, state) => const AboutScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );

  // Provider yo'q qilinganda routerni ham tozalaymiz (memory leak bo'lmasin).
  // React'dagi `useEffect(() => () => router.dispose(), [])` cleanup'i.
  ref.onDispose(router.dispose);

  return router;
}
