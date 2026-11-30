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

  group('AppFrame', () {
    Future<void> pumpFrame(WidgetTester tester, Size size) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      // Test tugagach ekran o'lchamini standartga qaytaramiz.
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        const CupertinoApp(
          home: AppFrame(child: SizedBox.expand(key: Key('content'))),
        ),
      );
    }

    testWidgets('keng ekranda kontent 600px, markazda', (tester) async {
      await pumpFrame(tester, const Size(1400, 900));

      final rect = tester.getRect(find.byKey(const Key('content')));
      expect(rect.width, AppFrame.maxContentWidth);
      expect(rect.center.dx, 700);
    });

    testWidgets('telefonda butun kenglik', (tester) async {
      await pumpFrame(tester, const Size(390, 844));

      expect(tester.getSize(find.byKey(const Key('content'))).width, 390);
    });

    testWidgets("sheet ortidagi fon qora (oq chaqnash bo'lmasin)", (
      tester,
    ) async {
      await pumpFrame(tester, const Size(390, 844));

      final backdrop = tester.widget<ColoredBox>(
        find
            .ancestor(
              of: find.byKey(const Key('content')),
              matching: find.byType(ColoredBox),
            )
            .first,
      );
      expect(backdrop.color, AppColors.backdrop);
    });
  });
}
