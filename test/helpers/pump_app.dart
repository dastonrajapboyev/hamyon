// =============================================================================
// pump_app.dart - TESTLAR UCHUN UMUMIY YORDAMCHILAR
// =============================================================================
// Ilovaning haqiqiy bazasi (`AppDatabase.defaults()`) testda ishlamaydi:
// telefon papkasi yoki brauzer yo'q. Shuning uchun Riverpod "override"
// orqali xotiradagi bazani beramiz. React Testing Library'dagi custom
// `render` (Provider'lar bilan o'ralgan) yoki MSW bilan API'ni
// almashtirishga o'xshaydi.
// =============================================================================

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
// `Override` tipi Riverpod 3'da `misc.dart` ichida.
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:hamyon/app/app.dart';
import 'package:hamyon/core/database/app_database.dart';
import 'package:hamyon/core/database/database_provider.dart';

/// Har bir test uchun yangi, bo'sh (faqat default kategoriyalar) baza.
AppDatabase createTestDatabase() {
  // Testlarda har biri yangi baza ochadi. Drift bir vaqtda bir nechta
  // `AppDatabase` ochilsa ogohlantiradi; testlarda bu kutilgan holat.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return AppDatabase(NativeDatabase.memory());
}

/// To'liq `HamyonApp`ni xotiradagi baza bilan chizadi.
//
// `{AppDatabase? database}` - ixtiyoriy named parametr. Test o'zi bazaga
// oldindan ma'lumot yozmoqchi bo'lsa, o'z bazasini beradi.
// `overrides` - qo'shimcha almashtirishlar (masalan, qat'iy `clockProvider`).
Future<AppDatabase> pumpHamyonApp(
  WidgetTester tester, {
  AppDatabase? database,
  List<Override> overrides = const [],
}) async {
  final db = database ?? createTestDatabase();

  await tester.pumpWidget(
    ProviderScope(
      // `overrideWithValue` - provider "retsepti" o'rniga tayyor qiymat.
      overrides: [appDatabaseProvider.overrideWithValue(db), ...overrides],
      child: const HamyonApp(),
    ),
  );
  await tester.pumpAndSettle();

  // Test tugagach tozalash. Tartib MUHIM:
  //   1) Widget daraxtini olib tashlaymiz -> ProviderScope yo'qoladi.
  //   2) Vaqtni oldinga suramiz: Riverpod provider'larni TIMER orqali
  //      dispose qiladi, Stream obunalari shundan keyin bekor bo'ladi.
  //      `testWidgets` SOXTA vaqtda ishlaydi, `pump` qilmasak timer
  //      hech qachon ishlamaydi.
  //   3) Bazani yopamiz. `close()` ochiq Stream so'rovlari tugashini
  //      kutadi: 2-qadamsiz test abadiy osilib qoladi (6-darsda shunday
  //      bo'ldi, batafsil dars faylida).
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 100));
    await db.close();
  });

  return db;
}
