// =============================================================================
// navigation_test.dart - TAB BAR VA ROUTER XATTI-HARAKATI
// =============================================================================
// Haqiqiy `HamyonApp` (haqiqiy router bilan) chiziladi va foydalanuvchi
// kabi tablarni bosamiz. React'dagi `render(<App />, {wrapper: MemoryRouter})`
// bilan integratsion test yozishga o'xshaydi.
// =============================================================================

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hamyon/app/app.dart';
import 'package:hamyon/app/router/app_router.dart';
import 'package:hamyon/app/router/app_routes.dart';

import '../../helpers/pump_app.dart';

// "Sozlamalar" matni ekranda bir necha joyda bo'lishi mumkin (sarlavha,
// orqaga tugmasi). Shuning uchun aynan tab bar ICHIDAGI yozuvni qidiramiz.
// RTL'dagi `within(tabBar).getByText(...)` bilan bir xil.
Finder _tab(String label) => find.descendant(
  of: find.byType(CupertinoTabBar),
  matching: find.text(label),
);

Future<void> _tapTab(WidgetTester tester, String label) async {
  await tester.tap(_tab(label));
  // `pumpAndSettle` - hamma animatsiyalar tugaguncha kutadi.
  // RTL'dagi `await waitFor(...)` ga o'xshaydi.
  await tester.pumpAndSettle();
}

// Ilova xotiradagi baza bilan chiziladi (6-darsdan beri Sozlamalar ekrani
// bazadan o'qiydi). Batafsil: `test/helpers/pump_app.dart`.
Future<void> _pumpApp(WidgetTester tester) => pumpHamyonApp(tester);

const _aboutText = 'Shaxsiy xarajatlar hisobi. Flutter bilan yozilgan.';

void main() {
  group('Tab bar', () {
    testWidgets('3 ta tab bor va Bosh ekran birinchi ochiladi', (tester) async {
      await _pumpApp(tester);

      expect(_tab('Bosh'), findsOneWidget);
      expect(_tab('Statistika'), findsOneWidget);
      expect(_tab('Sozlamalar'), findsOneWidget);
      expect(find.textContaining('balansi'), findsOneWidget);
    });

    testWidgets('tab bosilganda mos ekran ochiladi', (tester) async {
      await _pumpApp(tester);

      await _tapTab(tester, 'Statistika');
      expect(find.text("Grafiklar 13-darsda qo'shiladi"), findsOneWidget);
      // IndexedStack'da Bosh ekran xotirada qoladi, lekin ko'rinmaydi.
      // `find` default holatda ko'rinmas (offstage) widget'larni o'tkazib
      // yuboradi.
      expect(find.textContaining('balansi'), findsNothing);
    });

    testWidgets('tabning ichki stek holati saqlanadi', (tester) async {
      await _pumpApp(tester);

      await _tapTab(tester, 'Sozlamalar');
      await tester.tap(find.text('Ilova haqida'));
      await tester.pumpAndSettle();
      expect(find.text(_aboutText), findsOneWidget);

      // Boshqa tabga o'tib, qaytamiz: "Ilova haqida" ochiq qolishi kerak.
      await _tapTab(tester, 'Bosh');
      await _tapTab(tester, 'Sozlamalar');
      expect(find.text(_aboutText), findsOneWidget);
    });

    testWidgets('aktiv tabni qayta bosish tab boshiga qaytaradi', (
      tester,
    ) async {
      await _pumpApp(tester);

      await _tapTab(tester, 'Sozlamalar');
      await tester.tap(find.text('Ilova haqida'));
      await tester.pumpAndSettle();

      await _tapTab(tester, 'Sozlamalar');
      expect(find.text(_aboutText), findsNothing);
      expect(find.text('Umumiy'), findsOneWidget);
    });
  });

  testWidgets("deep link: URL bo'yicha ichki sahifa va orqaga tugmasi", (
    tester,
  ) async {
    await _pumpApp(tester);

    // Test ichidan Riverpod konteynerini olib, routerni boshqaramiz.
    // Web'da foydalanuvchi manzil satriga `/settings/about` yozganiga teng.
    final container = ProviderScope.containerOf(
      tester.element(find.byType(HamyonApp)),
    );
    container.read(routerProvider).go(AppRoutes.about);
    await tester.pumpAndSettle();

    expect(find.text(_aboutText), findsOneWidget);

    // Stek [Sozlamalar, Ilova haqida] bo'lgani uchun orqaga tugmasi bor.
    await tester.tap(find.byType(CupertinoNavigationBarBackButton));
    await tester.pumpAndSettle();
    expect(find.text('Umumiy'), findsOneWidget);
  });
}
