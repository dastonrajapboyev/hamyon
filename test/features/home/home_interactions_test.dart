// =============================================================================
// home_interactions_test.dart - SURIB O'CHIRISH, "QAYTARISH", OY ALMASHTIRISH
// =============================================================================

import 'package:flutter_test/flutter_test.dart';
import 'package:hamyon/core/database/app_database.dart';
import 'package:hamyon/core/domain/money.dart';
import 'package:hamyon/core/providers/core_providers.dart';
import 'package:hamyon/features/transactions/data/repositories/drift_transaction_repository.dart';
import 'package:hamyon/features/transactions/domain/entities/transaction.dart';
import 'package:hamyon/features/transactions/domain/entities/transaction_type.dart';

import '../../helpers/pump_app.dart';

void main() {
  final now = DateTime(2026, 11, 29, 12);
  final fixedClock = clockProvider.overrideWithValue(() => now);

  Future<AppDatabase> pumpWith(
    WidgetTester tester,
    List<({String id, DateTime at, String note})> items,
  ) async {
    final db = createTestDatabase();
    final repo = DriftTransactionRepository(db);
    for (final item in items) {
      await repo.save(
        Transaction.create(
          id: item.id,
          now: now,
          type: TransactionType.expense,
          amount: const Money.fromMajor(10000),
          categoryId: 'default-food',
          occurredAt: item.at,
          note: item.note,
        ),
      );
    }
    await pumpHamyonApp(tester, database: db, overrides: [fixedClock]);
    return db;
  }

  group("surib o'chirish", () {
    testWidgets("chapga surilsa o'chadi va toast chiqadi", (tester) async {
      final db = await pumpWith(tester, [
        (id: 'a', at: DateTime(2026, 11, 29, 9), note: 'Non'),
      ]);

      await tester.drag(find.text('Non'), const Offset(-600, 0));
      await tester.pumpAndSettle();

      expect(find.text('Non'), findsNothing);
      expect(find.text("Bu oyda hali operatsiya yo'q"), findsOneWidget);
      expect(find.text("Operatsiya o'chirildi"), findsOneWidget);

      // 4 soniyadan keyin toast o'zi yo'qoladi, o'chirish esa qoladi.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(find.text("Operatsiya o'chirildi"), findsNothing);

      final row = await (db.select(
        db.transactions,
      )..where((t) => t.id.equals('a'))).getSingle();
      // Soft delete: yozuv bazada, faqat belgilangan.
      expect(row.deletedAt, isNotNull);
    });

    testWidgets('"Qaytarish" qatorni o\'z joyiga qaytaradi', (tester) async {
      await pumpWith(tester, [
        (id: 'a', at: DateTime(2026, 11, 29, 9), note: 'Non'),
        (id: 'b', at: DateTime(2026, 11, 28, 9), note: 'Sut'),
      ]);

      await tester.drag(find.text('Non'), const Offset(-600, 0));
      await tester.pumpAndSettle();
      expect(find.text('Non'), findsNothing);
      // Boshqa qator joyida.
      expect(find.text('Sut'), findsOneWidget);

      await tester.tap(find.text('Qaytarish'));
      await tester.pumpAndSettle();
      expect(find.text('Non'), findsOneWidget);
    });

    testWidgets("o'ngga surish hech narsa qilmaydi", (tester) async {
      await pumpWith(tester, [
        (id: 'a', at: DateTime(2026, 11, 29, 9), note: 'Non'),
      ]);

      await tester.drag(find.text('Non'), const Offset(600, 0));
      await tester.pumpAndSettle();
      expect(find.text('Non'), findsOneWidget);
    });
  });

  group('oy almashtirish', () {
    Finder arrow(String label) => find.bySemanticsLabel(label);

    testWidgets("o'tgan oyga o'tiladi, kelajakka o'tilmaydi", (tester) async {
      await pumpWith(tester, [
        (id: 'nov', at: DateTime(2026, 11, 29, 9), note: 'Noyabrdagi'),
        (id: 'oct', at: DateTime(2026, 10, 15, 9), note: 'Oktabrdagi'),
      ]);

      expect(find.text('Noyabr balansi'), findsOneWidget);
      expect(find.text('Noyabrdagi'), findsOneWidget);
      expect(find.text('Oktabrdagi'), findsNothing);

      // Joriy oyda "Keyingi oy" o'chiq: bosish hech narsa qilmaydi.
      await tester.tap(arrow('Keyingi oy'));
      await tester.pumpAndSettle();
      expect(find.text('Noyabr balansi'), findsOneWidget);

      await tester.tap(arrow('Oldingi oy'));
      await tester.pumpAndSettle();
      expect(find.text('Oktabr balansi'), findsOneWidget);
      expect(find.text('Oktabrdagi'), findsOneWidget);
      expect(find.text('Noyabrdagi'), findsNothing);

      await tester.tap(arrow('Keyingi oy'));
      await tester.pumpAndSettle();
      expect(find.text('Noyabr balansi'), findsOneWidget);
    });

    testWidgets(
      'boshqa yil yil bilan yoziladi; sarlavha joriy oyga qaytaradi',
      (tester) async {
        await pumpWith(tester, []);

        for (var i = 0; i < 11; i++) {
          await tester.tap(arrow('Oldingi oy'));
          await tester.pump();
        }
        await tester.pumpAndSettle();
        expect(find.text('Dekabr 2025 balansi'), findsOneWidget);

        await tester.tap(find.text('Dekabr 2025 balansi'));
        await tester.pumpAndSettle();
        expect(find.text('Noyabr balansi'), findsOneWidget);
      },
    );
  });

  test('Transaction.restore: deletedAt tozalanadi, updatedAt yangilanadi', () {
    final created = DateTime.utc(2026, 11, 3);
    final tx = Transaction.create(
      id: 'x',
      now: created,
      type: TransactionType.expense,
      amount: const Money.fromMajor(500),
      categoryId: 'default-food',
    );
    final later = DateTime.utc(2026, 11, 4);
    final restored = tx
        .markDeleted(later)
        .restore(later.add(const Duration(minutes: 1)));

    expect(restored.deletedAt, isNull);
    expect(restored.createdAt, created);
    expect(restored.updatedAt, later.add(const Duration(minutes: 1)));
  });
}
