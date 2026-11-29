// =============================================================================
// repository_providers.dart - REPOSITORY'LARNI "DI" QILISH
// =============================================================================
// Bu yerda Clean Architecture va Riverpod uchrashadi: provider TIPI domain
// interfeysi (`TransactionRepository`), qiymati esa Drift implementatsiyasi.
//
// UI faqat `ref.watch(transactionRepositoryProvider)` deydi va qaysi
// implementatsiya kelayotganini bilmaydi. 12-darsda sync qo'shilganda
// faqat shu fayl o'zgaradi. NestJS'dagi
//   { provide: TransactionRepository, useClass: DriftTransactionRepository }
// bilan bir xil g'oya.
// =============================================================================

import 'package:hamyon/core/database/database_provider.dart';
import 'package:hamyon/core/providers/core_providers.dart';
import 'package:hamyon/features/transactions/data/repositories/drift_category_repository.dart';
import 'package:hamyon/features/transactions/data/repositories/drift_transaction_repository.dart';
import 'package:hamyon/features/transactions/domain/repositories/category_repository.dart';
import 'package:hamyon/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'repository_providers.g.dart';

@Riverpod(keepAlive: true)
TransactionRepository transactionRepository(Ref ref) =>
    // `ref.watch` provider ichida ham ishlaydi: bog'liqlik (dependency)
    // shu tarzda e'lon qilinadi. `appDatabaseProvider` o'zgarsa (testda
    // override), repository ham qayta yaratiladi.
    DriftTransactionRepository(
      ref.watch(appDatabaseProvider),
      clock: ref.watch(clockProvider),
    );

@Riverpod(keepAlive: true)
CategoryRepository categoryRepository(Ref ref) => DriftCategoryRepository(
  ref.watch(appDatabaseProvider),
  clock: ref.watch(clockProvider),
);
