// =============================================================================
// add_transaction_sheet_test.dart - TO'LIQ OQIM: tugma -> forma -> bosh ekran
// =============================================================================

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hamyon/core/design_system/design_system.dart';
import 'package:hamyon/core/domain/money.dart';
import 'package:hamyon/core/providers/core_providers.dart';
import 'package:hamyon/features/transactions/data/repositories/drift_transaction_repository.dart';
import 'package:hamyon/features/transactions/domain/entities/transaction.dart';
import 'package:hamyon/features/transactions/domain/entities/transaction_type.dart';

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

  group('adaptiv sheet', () {
    // Ochilgan formaning route turi: telefonda iOS sheet, keng ekranda oyna.
    Future<ModalRoute<Object?>?> openForm(
      WidgetTester tester,
      Size size,
    ) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await pumpHamyonApp(tester, overrides: [fixedClock]);
      await tester.tap(button('Xarajat'));
      await tester.pumpAndSettle();
      return ModalRoute.of(tester.element(find.text('Yangi xarajat')));
    }

    testWidgets('telefonda - iOS sheet', (tester) async {
      final route = await openForm(tester, const Size(390, 844));
      expect(route, isA<CupertinoSheetRoute<String>>());
    });

    testWidgets('keng ekranda - markazdagi oyna, 520px', (tester) async {
      final route = await openForm(tester, const Size(1400, 900));
      expect(route, isNot(isA<CupertinoSheetRoute<String>>()));

      final scaffold = find.ancestor(
        of: find.text('Yangi xarajat'),
        matching: find.byType(CupertinoPageScaffold),
      );
      final rect = tester.getRect(scaffold);
      expect(rect.width, AppLayout.dialogMaxWidth);
      expect(rect.center.dx, 700);
    });
  });

  group('tahrirlash', () {
    Future<void> pumpWithTaxi(WidgetTester tester) async {
      final db = createTestDatabase();
      await DriftTransactionRepository(db).save(
        Transaction.create(
          id: 'tx-1',
          now: now,
          type: TransactionType.expense,
          amount: const Money.fromMajor(245000),
          categoryId: 'default-transport',
          note: 'Taksi',
        ),
      );
      await pumpHamyonApp(tester, database: db, overrides: [fixedClock]);
    }

    testWidgets("qator bosilsa forma to'ldirilgan holda ochiladi", (
      tester,
    ) async {
      await pumpWithTaxi(tester);

      await tester.tap(find.text('Taksi'));
      await tester.pumpAndSettle();

      expect(find.text('Tahrirlash'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(CupertinoTextField).first,
          matching: find.text('245${_nbsp}000'),
        ),
        findsOneWidget,
      );
      expect(isEnabled(tester, saveButton()), isTrue);
    });

    testWidgets("summa o'zgartirilsa ro'yxatda yangilanadi", (tester) async {
      await pumpWithTaxi(tester);

      await tester.tap(find.text('Taksi'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(CupertinoTextField).first, '30000');
      await tester.tap(saveButton());
      await tester.pumpAndSettle();

      expect(find.text('Tahrirlash'), findsNothing);
      // Kartochkadagi "Xarajat" summasi ham, qatordagisi ham yangilandi.
      expect(find.textContaining('30${_nbsp}000'), findsWidgets);
      expect(find.textContaining('245${_nbsp}000'), findsNothing);
    });

    // Tugma formaning eng pastida (iOS odati): avval unga scroll qilamiz.
    Future<void> tapDelete(WidgetTester tester) async {
      final delete = find.widgetWithText(AppButton, "O'chirish");
      await tester.ensureVisible(delete);
      await tester.pumpAndSettle();
      await tester.tap(delete);
      await tester.pumpAndSettle();
    }

    testWidgets("o'chirish tasdiqdan keyin bajariladi", (tester) async {
      await pumpWithTaxi(tester);

      await tester.tap(find.text('Taksi'));
      await tester.pumpAndSettle();
      await tapDelete(tester);

      // Avval tasdiqlash so'raladi. Bekor qilinsa - hech narsa bo'lmaydi.
      expect(find.text("Operatsiya o'chirilsinmi?"), findsOneWidget);
      final sheet = find.byType(CupertinoActionSheet);
      await tester.tap(
        find.descendant(of: sheet, matching: find.text('Bekor qilish')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Tahrirlash'), findsOneWidget);

      await tapDelete(tester);
      await tester.tap(
        find.descendant(of: sheet, matching: find.text("O'chirish")),
      );
      await tester.pumpAndSettle();

      expect(find.text('Tahrirlash'), findsNothing);
      expect(find.text('Taksi'), findsNothing);
      expect(find.text("Bu oyda hali operatsiya yo'q"), findsOneWidget);
    });
  });
}
