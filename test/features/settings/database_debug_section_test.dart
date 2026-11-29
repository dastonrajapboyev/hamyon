// =============================================================================
// database_debug_section_test.dart - UI -> controller -> baza -> Stream -> UI
// =============================================================================
// To'liq zanjirni bitta widget testida tekshiramiz: tugma bosiladi,
// controller bazaga yozadi, Stream yangi qiymat beradi, ekrandagi son
// o'zi yangilanadi.
// =============================================================================

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

Finder _tab(String label) => find.descendant(
  of: find.byType(CupertinoTabBar),
  matching: find.text(label),
);

/// `title` qatoridagi `additionalInfo` matni.
String _infoOf(WidgetTester tester, String title) {
  final tile = tester.widget<CupertinoListTile>(
    find.ancestor(
      of: find.text(title),
      matching: find.byType(CupertinoListTile),
    ),
  );
  return (tile.additionalInfo! as Text).data!;
}

void main() {
  testWidgets("namuna xarajat qo'shilganda sonlar o'zi yangilanadi", (
    tester,
  ) async {
    await pumpHamyonApp(tester);

    await tester.tap(_tab('Sozlamalar'));
    await tester.pumpAndSettle();

    // 9 ta default xarajat kategoriyasi, operatsiya yo'q.
    expect(_infoOf(tester, 'Xarajat kategoriyalari'), '9');
    expect(_infoOf(tester, 'Shu oy operatsiyalari'), '0');

    // Debug bo'limi ekran pastida: avval unga scroll qilamiz.
    final addButton = find.text("Namuna xarajat qo'shish");
    await tester.scrollUntilVisible(addButton, 100);
    await tester.tap(addButton);
    await tester.pumpAndSettle();

    expect(_infoOf(tester, 'Shu oy operatsiyalari'), '1');
    // Xarajat qo'shildi, demak balans manfiy.
    expect(_infoOf(tester, 'Shu oy balansi'), startsWith('-'));
  });
}
