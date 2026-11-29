// =============================================================================
// app_button_test.dart - AppButton xatti-harakati
// =============================================================================
// Ko'rinishni emas, XATTI-HARAKATNI tekshiramiz: bosilganda callback
// chaqiriladimi, loading/disabled holatda bosilmaydimi.
// RTL falsafasi bilan bir xil: "foydalanuvchi nima ko'radi va nima qiladi".
// =============================================================================

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hamyon/core/design_system/design_system.dart';

// Har bir testda takrorlanmasligi uchun yordamchi: widget'ni minimal
// CupertinoApp ichiga o'rab chizadi (RTL'dagi custom `render` wrapper).
Future<void> _pump(WidgetTester tester, Widget child) {
  return tester.pumpWidget(
    CupertinoApp(
      theme: AppTheme.theme,
      home: Center(child: child),
    ),
  );
}

void main() {
  // `group` - Jest'dagi `describe`.
  group('AppButton', () {
    testWidgets('bosilganda onPressed chaqiriladi', (tester) async {
      var taps = 0;
      await _pump(tester, AppButton(label: 'Saqlash', onPressed: () => taps++));

      // `tester.tap` - RTL'dagi `fireEvent.click` / `userEvent.click`.
      await tester.tap(find.text('Saqlash'));
      expect(taps, 1);
    });

    testWidgets('loading holatida spinner chiqadi va bosilmaydi', (
      tester,
    ) async {
      var taps = 0;
      await _pump(
        tester,
        AppButton(label: 'Saqlash', isLoading: true, onPressed: () => taps++),
      );

      expect(find.text('Saqlash'), findsNothing);
      expect(find.byType(CupertinoActivityIndicator), findsOneWidget);

      await tester.tap(find.byType(AppButton));
      expect(taps, 0);
    });

    testWidgets('har bir variant xatosiz chiziladi', (tester) async {
      // `AppButtonVariant.values` - enum'ning barcha qiymatlari ro'yxati.
      for (final variant in AppButtonVariant.values) {
        await _pump(
          tester,
          AppButton(
            label: variant.name,
            variant: variant,
            icon: CupertinoIcons.add,
            onPressed: () {},
          ),
        );
        expect(find.text(variant.name), findsOneWidget);
      }
    });
  });

  group('AppColors', () {
    testWidgets('dark rejimda dark qiymat tanlanadi', (tester) async {
      late Color resolved;

      await tester.pumpWidget(
        CupertinoApp(
          // Temani majburan dark qilamiz.
          theme: const CupertinoThemeData(brightness: Brightness.dark),
          // `Builder` - yangi `context` olish uchun. `resolveFrom` ga
          // CupertinoApp'dan PASTDAGI context kerak.
          home: Builder(
            builder: (context) {
              resolved = AppColors.income.resolveFrom(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      // `resolveFrom` hali ham `CupertinoDynamicColor` qaytaradi, shuning
      // uchun obyektni emas, rangning ARGB qiymatini solishtiramiz.
      expect(resolved.toARGB32(), AppColors.income.darkColor.toARGB32());
    });
  });
}
