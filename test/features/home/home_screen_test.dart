// =============================================================================
// home_screen_test.dart - BOSH EKRAN: bo'sh holat va haqiqiy ma'lumot
// =============================================================================

import 'package:flutter_test/flutter_test.dart';
import 'package:hamyon/core/domain/money.dart';
import 'package:hamyon/core/providers/core_providers.dart';
import 'package:hamyon/features/transactions/data/repositories/drift_transaction_repository.dart';
import 'package:hamyon/features/transactions/domain/entities/transaction.dart';
import 'package:hamyon/features/transactions/domain/entities/transaction_type.dart';

import '../../helpers/pump_app.dart';

// Ekrandagi matnda no-break space va haqiqiy minus bor.
// `find.text` aniq moslikni talab qiladi, shuning uchun shu belgilar
// bilan qidiramiz.
String _money(String plain) =>
    plain.replaceAll(' ', '\u00A0').replaceAll('-', '\u2212');

void main() {
  // Qat'iy "hozir": 29-noyabr, 12:00 (lokal).
  final now = DateTime(2026, 11, 29, 12);
  final fixedClock = clockProvider.overrideWithValue(() => now);

  testWidgets("operatsiya yo'q bo'lsa - bo'sh holat", (tester) async {
    await pumpHamyonApp(tester, overrides: [fixedClock]);

    expect(find.text('Noyabr balansi'), findsOneWidget);
    expect(find.text(_money("0 so'm")), findsWidgets);
    expect(find.text("Bu oyda hali operatsiya yo'q"), findsOneWidget);
  });

  testWidgets("operatsiyalar kun bo'yicha, balans hisoblangan", (tester) async {
    final db = createTestDatabase();
    final repo = DriftTransactionRepository(db);

    Future<void> add(
      String id,
      DateTime occurredAt,
      TransactionType type,
      int major,
      String categoryId, {
      String? note,
    }) => repo.save(
      Transaction.create(
        id: id,
        now: now,
        type: type,
        amount: Money.fromMajor(major),
        categoryId: categoryId,
        occurredAt: occurredAt,
        note: note,
      ),
    );

    await add(
      '1',
      DateTime(2026, 11, 29, 9),
      TransactionType.expense,
      245000,
      'default-food',
      note: 'Bozor',
    );
    await add(
      '2',
      DateTime(2026, 11, 28, 18),
      TransactionType.income,
      5000000,
      'default-salary',
    );
    // O'tgan oy - ko'rinmasligi kerak.
    await add(
      '3',
      DateTime(2026, 10, 31, 10),
      TransactionType.expense,
      1000,
      'default-food',
    );

    await pumpHamyonApp(tester, database: db, overrides: [fixedClock]);

    // Balans: 5 000 000 - 245 000.
    expect(find.text(_money("4 755 000 so'm")), findsOneWidget);

    // Kun sarlavhalari kunlik jami bilan.
    expect(find.textContaining('Bugun'), findsOneWidget);
    expect(find.textContaining('Kecha'), findsOneWidget);

    // Qatorlar: kategoriya nomi, izoh, belgili summa.
    expect(find.text('Oziq-ovqat'), findsOneWidget);
    expect(find.text('Bozor'), findsOneWidget);
    expect(find.text(_money("-245 000 so'm")), findsWidgets);
    expect(find.text('Maosh'), findsOneWidget);
    expect(find.text(_money("+5 000 000 so'm")), findsWidgets);

    expect(find.text("Bu oyda hali operatsiya yo'q"), findsNothing);
  });
}
