// =============================================================================
// database_provider.dart - BAZANI ILOVAGA ULASH
// =============================================================================

import 'package:hamyon/core/database/app_database.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'database_provider.g.dart';

/// Ilovadagi YAGONA baza obyekti.
//
// `keepAlive: true` - baza butun ilova davomida ochiq turadi. Aks holda
// har safar ekran yopilganda baza yopilib, qayta ochilardi.
//
// Testlarda: `appDatabaseProvider.overrideWithValue(
//   AppDatabase(NativeDatabase.memory()))`.
@Riverpod(keepAlive: true)
AppDatabase appDatabase(Ref ref) {
  final db = AppDatabase.defaults();
  // Provider yo'q qilinganda (ilova yopilganda) bazani ham yopamiz.
  ref.onDispose(db.close);
  return db;
}
