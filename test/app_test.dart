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
  testWidgets("Ilova ochiladi va bosh ekran ko'rinadi", (tester) async {
    await tester.pumpWidget(const ProviderScope(child: HamyonApp()));

    expect(find.text('Hamyon'), findsOneWidget);
    expect(find.text('Joriy balans'), findsOneWidget);
  });
}
