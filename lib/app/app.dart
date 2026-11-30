// =============================================================================
// app.dart - ROOT WIDGET
// =============================================================================
// React'dagi <App /> komponenti. Ilova darajasidagi narsalar shu yerda:
// tema (ranglar), til, router.
// =============================================================================

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hamyon/app/router/app_router.dart';
import 'package:hamyon/app/shell/app_frame.dart';
import 'package:hamyon/core/design_system/design_system.dart';

/// Ilovaning root widget'i.
//
// `ConsumerWidget` - Riverpod provider'larini o'qiy oladigan
// `StatelessWidget`. `build` ga qo'shimcha `WidgetRef ref` keladi.
// React'dagi `useSelector` / `useContext` ishlatadigan komponent kabi.
class HamyonApp extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // `ref.watch` - provider qiymatini oladi va u o'zgarsa widget'ni
    // qayta chizadi (React'dagi `useContext(RouterContext)`).
    final router = ref.watch(routerProvider);

    // `CupertinoApp.router` - `home:` o'rniga butun navigatsiyani
    // routerga topshiradi. React'dagi <RouterProvider router={router} />.
    return CupertinoApp.router(
      title: 'Hamyon',
      debugShowCheckedModeBanner: false,

      // Design system temasi: brend rangi, fon. Pastdagi hamma
      // Cupertino widget'lar shu temani oladi (React'dagi ThemeProvider).
      theme: AppTheme.theme,

      routerConfig: router,

      // `builder` - router'ning butun ekranini (Navigator'ni) o'rab oladi.
      // React'dagi <Layout>{children}</Layout> ga o'xshaydi. Bu yerda ikki
      // ish: keng ekranda kontentni markazga olish va sheet ortidagi fon.
      builder: (context, child) => AppFrame(child: child!),
    );
  }
}
