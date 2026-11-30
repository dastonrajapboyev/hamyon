// =============================================================================
// app_theme_test.dart - DIZAYN QARORLARI BUZILMASIN
// =============================================================================
// Bu testlar "qaror"larni himoya qiladi: kimdir keyinroq temani o'zgartirsa
// va masalan nav bar yana tizim shriftiga qaytib qolsa, test darhol aytadi.
// =============================================================================

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hamyon/app/shell/app_frame.dart';
import 'package:hamyon/core/design_system/design_system.dart';

void main() {
  group('AppTheme', () {
    test('hamma matn uslublari Inter shriftida', () {
      final text = AppTheme.theme.textTheme;
      final styles = {
        'textStyle': text.textStyle,
        'navTitle': text.navTitleTextStyle,
        'navLargeTitle': text.navLargeTitleTextStyle,
        'navAction': text.navActionTextStyle,
        'tabLabel': text.tabLabelTextStyle,
        'action': text.actionTextStyle,
        'picker': text.pickerTextStyle,
        'dateTimePicker': text.dateTimePickerTextStyle,
      };
      // `forEach` o'rniga `for` - xato bo'lsa qaysi uslubligi `reason`da.
      for (final MapEntry(:key, :value) in styles.entries) {
        expect(value.fontFamily, AppTheme.fontFamily, reason: key);
      }
    });

    testWidgets('dark rejimda asosiy matn och rangda', (tester) async {
      late Color resolved;
      await tester.pumpWidget(
        CupertinoTheme(
          data: AppTheme.theme.copyWith(brightness: Brightness.dark),
          child: Builder(
            builder: (context) {
              resolved = CupertinoTheme.of(context).textTheme.textStyle.color!;
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(resolved.toARGB32(), AppColors.textPrimary.darkColor.toARGB32());
    });
  });

  group('AppMaxWidth', () {
    Future<void> pumpPage(WidgetTester tester, Size size) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      // Test tugagach ekran o'lchamini standartga qaytaramiz.
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        const CupertinoApp(
          home: AppMaxWidth(child: SizedBox.expand(key: Key('content'))),
        ),
      );
    }

    testWidgets('keng ekranda kontent 600px, markazda', (tester) async {
      await pumpPage(tester, const Size(1400, 900));

      final rect = tester.getRect(find.byKey(const Key('content')));
      expect(rect.width, AppLayout.maxContentWidth);
      expect(rect.center.dx, 700);
    });

    testWidgets('telefonda butun kenglik', (tester) async {
      await pumpPage(tester, const Size(390, 844));

      expect(tester.getSize(find.byKey(const Key('content'))).width, 390);
    });
  });

  group('AppFrame', () {
    Future<Color> backdropColor(WidgetTester tester, Brightness mode) async {
      await tester.pumpWidget(
        CupertinoApp(
          theme: AppTheme.theme.copyWith(brightness: mode),
          home: const AppFrame(child: SizedBox.expand(key: Key('content'))),
        ),
      );
      return tester
          .widget<ColoredBox>(
            find
                .ancestor(
                  of: find.byKey(const Key('content')),
                  matching: find.byType(ColoredBox),
                )
                .first,
          )
          .color;
    }

    testWidgets("sheet ortidagi fon: dark'da qora, light'da qora EMAS", (
      tester,
    ) async {
      // Web'da oq chaqnash bo'lmasin (dark), light'da esa keskin qora
      // "teshik" ko'rinmasin.
      final dark = await backdropColor(tester, Brightness.dark);
      expect(dark.toARGB32(), 0xFF000000);

      final light = await backdropColor(tester, Brightness.light);
      expect(light.toARGB32(), AppColors.backdrop.color.toARGB32());
      expect(light.toARGB32(), isNot(0xFF000000));
    });

    testWidgets('Navigator butun oynani egallaydi (cheklov sahifalarda)', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(1400, 900)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await backdropColor(tester, Brightness.light);
      expect(tester.getSize(find.byKey(const Key('content'))).width, 1400);
    });
  });
}
