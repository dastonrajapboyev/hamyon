// =============================================================================
// app_database.dart - LOKAL SQLITE BAZASI (Drift)
// =============================================================================
// Drift - SQLite ustidagi type-safe ORM. Prisma/Drizzle'ga o'xshaydi:
//   - jadvallar Dart'da yoziladi, SQL generatsiya qilinadi
//   - so'rovlar type-safe (ustun nomida xato bo'lsa, kompilyator ushlaydi)
//   - `.watch()` - bazadagi o'zgarishlarni Stream sifatida kuzatish
//
// Bitta baza hamma platformada ishlaydi:
//   Android/iOS/desktop: haqiqiy SQLite fayli (ilova papkasida)
//   Web: SQLite WebAssembly'da, ma'lumot brauzerning OPFS/IndexedDB'sida
//        (`web/sqlite3.wasm` va `web/drift_worker.js` fayllari kerak).
// =============================================================================

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:hamyon/core/database/converters.dart';
import 'package:hamyon/core/domain/money.dart';
import 'package:hamyon/features/transactions/data/mappers/row_mappers.dart';
import 'package:hamyon/features/transactions/data/seed/default_categories.dart';
import 'package:hamyon/features/transactions/data/tables/categories_table.dart';
import 'package:hamyon/features/transactions/data/tables/transactions_table.dart';
import 'package:hamyon/features/transactions/domain/entities/transaction_type.dart';

// Generatsiya qilingan kod (`app_database.g.dart`) bu importlarni
// ishlatadi, shuning uchun ular "ishlatilmayapti" deb ko'rinsa ham kerak.
part 'app_database.g.dart';

@DriftDatabase(tables: [Categories, Transactions])
class AppDatabase extends _$AppDatabase {
  /// Istalgan "executor" bilan ochish. Testlarda xotiradagi baza beriladi:
  /// `AppDatabase(NativeDatabase.memory())`.
  //
  // `super.e` - konstruktor parametrini to'g'ridan-to'g'ri ota class'ga
  // uzatish (TS'dagi `constructor(e) { super(e) }`).
  new(super.e);

  /// Ilova uchun haqiqiy baza: platformaga qarab fayl yoki WASM.
  new defaults()
    : super(
        driftDatabase(
          name: 'hamyon',
          web: DriftWebOptions(
            sqlite3Wasm: Uri.parse('sqlite3.wasm'),
            driftWorker: Uri.parse('drift_worker.js'),
          ),
        ),
      );

  /// Sxema versiyasi. Jadval tuzilmasi o'zgarsa (yangi ustun, jadval)
  /// bu son oshiriladi va `onUpgrade` da migratsiya yoziladi.
  //
  // Prisma'dagi `prisma migrate`, Drizzle'dagi `drizzle-kit generate`
  // vazifasi. Foydalanuvchi telefonidagi eski baza o'chirib
  // yuborilmaydi, balki yangi tuzilmaga "ko'chiriladi".
  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    // Baza birinchi marta yaratilganda.
    onCreate: (m) async {
      await m.createAll();
      await _seedDefaultCategories();
    },
    // Har safar baza ochilganda.
    beforeOpen: (details) async {
      // SQLite'da FOREIGN KEY tekshiruvi default holatda O'CHIQ.
      // Yoqmasak, `references(...)` faqat "bezak" bo'lib qoladi.
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  Future<void> _seedDefaultCategories() async {
    // `batch` - ko'p yozuvni bitta tranzaksiyada yozadi (tez va atomar).
    await batch((b) {
      b.insertAll(categories, [
        for (final category in buildDefaultCategories(DateTime.now()))
          category.toCompanion(),
      ]);
    });
  }
}
