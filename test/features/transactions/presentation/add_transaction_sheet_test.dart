// =============================================================================
// add_transaction_sheet_test.dart - TO'LIQ OQIM: tugma -> forma -> bosh ekran
// =============================================================================

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hamyon/core/design_system/design_system.dart';
import 'package:hamyon/core/providers/core_providers.dart';

import '../../../helpers/pump_app.dart';

final _nbsp = String.fromCharCode(0xA0);

void main() {
  final now = DateTime(2026, 11, 29, 12);
  final fixedClock = clockProvider.overrideWithValue(() => now);

  // Kartochkadagi tugmani topish. "Xarajat" matni statistikada ham bor,
  // shuning uchun aynan `AppButton` ichidagisini qidiramiz.
  Finder button(String label) =>
      find.descendant(of: find.byType(AppButton), matching: find.text(label));

  Finder saveButton() => find.widgetWithText(CupertinoButton, 'Saqlash');

  bool isEnabled(WidgetTester tester, Finder finder) =>
      tester.widget<CupertinoButton>(finder).onPressed != null;

  testWidgets("xarajat qo'shiladi va bosh ekranda ko'rinadi", (tester) async {
    await pumpHamyonApp(tester, overrides: [fixedClock]);

    await tester.tap(button('Xarajat'));
    await tester.pumpAndSettle();
    expect(find.text('Yangi xarajat'), findsOneWidget);

    // Bo'sh forma - saqlab bo'lmaydi.
    expect(isEnabled(tester, saveButton()), isFalse);

    // Summa: formatter "245000" ni "245 000" qiladi.
    await tester.enterText(find.byType(CupertinoTextField).first, '245000');
    await tester.pump();
    expect(find.text('245${_nbsp}000'), findsOneWidget);
    // Kategoriya hali tanlanmagan.
    expect(isEnabled(tester, saveButton()), isFalse);

    await tester.tap(find.text('Transport'));
    await tester.pump();
    expect(isEnabled(tester, saveButton()), isTrue);

    await tester.enterText(find.byType(CupertinoTextField).last, 'Taksi');
    await tester.tap(saveButton());
    await tester.pumpAndSettle();

    // Sheet yopildi, operatsiya ro'yxatda.
    expect(find.text('Yangi xarajat'), findsNothing);
    expect(find.text('Transport'), findsOneWidget);
    expect(find.text('Taksi'), findsOneWidget);
    expect(find.text("Bu oyda hali operatsiya yo'q"), findsNothing);
  });

  testWidgets("daromadga o'tilsa daromad kategoriyalari chiqadi", (
    tester,
  ) async {
    await pumpHamyonApp(tester, overrides: [fixedClock]);

    await tester.tap(button('Xarajat'));
    await tester.pumpAndSettle();
    expect(find.text('Oziq-ovqat'), findsOneWidget);

    // Segmented control'dagi "Daromad".
    await tester.tap(
      find.descendant(
        // `byType` generic tipni ANIQ solishtiradi (`<TransactionType>` !=
        // `<Object>`), shuning uchun predicate bilan qidiramiz.
        of: find.byWidgetPredicate(
          (w) => w is CupertinoSlidingSegmentedControl,
        ),
        matching: find.text('Daromad'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Yangi daromad'), findsOneWidget);
    expect(find.text('Maosh'), findsOneWidget);
    expect(find.text('Oziq-ovqat'), findsNothing);
  });

  testWidgets('"Bekor qilish" hech narsa saqlamaydi', (tester) async {
    await pumpHamyonApp(tester, overrides: [fixedClock]);

    await tester.tap(button('Daromad'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(CupertinoTextField).first, '1000');
    await tester.tap(find.text('Bekor qilish'));
    await tester.pumpAndSettle();

    expect(find.text('Yangi daromad'), findsNothing);
    expect(find.text("Bu oyda hali operatsiya yo'q"), findsOneWidget);
  });
}
