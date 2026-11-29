// =============================================================================
// app_test.dart - "SMOKE TEST"
// =============================================================================
// Eng oddiy test: ilova xatosiz ochiladimi?
// React'dagi Jest + React Testing Library bilan bir xil g'oya:
//   render(<App />); expect(screen.getByText('Hamyon')).toBeInTheDocument();
//
// Ishga tushirish:  flutter test
// =============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hamyon/app/app.dart';

void main() {
  // `testWidgets` - widget testi. `tester` orqali ekranni boshqaramiz.
  // Matn ichida `'` bo'lsa, tashqi qo'shtirnoqni `"` qilamiz.
  testWidgets("Ilova ochiladi va sarlavha ko'rinadi", (tester) async {
    // `pumpWidget` - widget'ni test "ekrani"ga chizadi (RTL'dagi render).
    await tester.pumpWidget(const ProviderScope(child: HamyonApp()));

    // `find.text` - RTL'dagi `screen.getByText`.
    // `findsOneWidget` - aynan bitta topilishi kerak.
    expect(find.text('Hamyon'), findsOneWidget);
    expect(find.text('Xush kelibsiz!'), findsOneWidget);
  });
}
