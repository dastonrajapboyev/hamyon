// =============================================================================
// transactions_controller.dart - YOZISH (MUTATION) AMALLARI
// =============================================================================
// O'qish - provider'lar (`transaction_providers.dart`), yozish - controller.
// React Query'dagi `useQuery` / `useMutation` bo'linishi bilan bir xil.
//
// Controller'ning `state`i - oxirgi amalning holati (`AsyncValue<void>`):
//   AsyncData      - tayyor (yoki muvaffaqiyatli tugadi)
//   AsyncLoading   - saqlanmoqda  -> tugmada spinner (8-dars)
//   AsyncError     - xato         -> foydalanuvchiga xabar
// `useMutation`dagi `isPending` / `isError` ning o'zi.
// =============================================================================

import 'package:hamyon/core/domain/money.dart';
import 'package:hamyon/core/providers/core_providers.dart';
import 'package:hamyon/features/transactions/data/repository_providers.dart';
import 'package:hamyon/features/transactions/domain/entities/transaction.dart';
import 'package:hamyon/features/transactions/domain/entities/transaction_type.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'transactions_controller.g.dart';

// `@riverpod class` - "Notifier": state + uni o'zgartiradigan metodlar.
// React'dagi `useReducer` yoki Zustand store'iga o'xshaydi.
// `_$TransactionsController` - generator yaratgan ota class.
@riverpod
class TransactionsController extends _$TransactionsController {
  // `build` - boshlang'ich state. `FutureOr<void>` - hech narsa
  // yuklamaymiz, shuning uchun darhol "tayyor" (AsyncData(null)).
  @override
  FutureOr<void> build() {}

  /// Yangi operatsiya qo'shadi va uning ID'sini qaytaradi.
  Future<String> add({
    required TransactionType type,
    required Money amount,
    required String categoryId,
    DateTime? occurredAt,
    String? note,
  }) async {
    // `ref.read` - bir martalik o'qish (tinglamaydi). Metod ichida doim
    // `read`, `build` ichida esa `watch` ishlatiladi.
    final transaction = Transaction.create(
      id: ref.read(idGeneratorProvider).newId(),
      now: ref.read(clockProvider)(),
      type: type,
      amount: amount,
      categoryId: categoryId,
      occurredAt: occurredAt,
      note: note,
    );

    await _run(() => ref.read(transactionRepositoryProvider).save(transaction));
    return transaction.id;
  }

  /// Mavjud operatsiyani o'zgartiradi. `id` va `createdAt` o'zgarmaydi,
  /// `updatedAt` yangilanadi: sync'da (11-12-darslar) "kim oxirgi
  /// o'zgartirgan" shu maydon bo'yicha hal qilinadi (last-write-wins).
  Future<String> edit(
    Transaction original, {
    required TransactionType type,
    required Money amount,
    required String categoryId,
    required DateTime occurredAt,
    String? note,
  }) async {
    // `copyWith` - o'zgarmas (immutable) obyektning yangi nusxasi.
    // TS'dagi `{ ...original, amount, updatedAt }` spread bilan bir xil.
    final updated = original.copyWith(
      type: type,
      amount: amount,
      categoryId: categoryId,
      occurredAt: occurredAt.toUtc(),
      note: note,
      updatedAt: ref.read(clockProvider)().toUtc(),
    );

    // `save` - upsert (5-dars): shu ID bor bo'lsa, yangilaydi.
    await _run(() => ref.read(transactionRepositoryProvider).save(updated));
    return updated.id;
  }

  /// O'chirilgan operatsiyani qaytaradi (soft delete'ning foydasi: yozuv
  /// bazada turibdi, faqat `deletedAt` tozalanadi).
  Future<void> restore(Transaction deleted) => _run(
    () => ref
        .read(transactionRepositoryProvider)
        .save(deleted.restore(ref.read(clockProvider)())),
  );

  Future<void> delete(String id) =>
      _run(() => ref.read(transactionRepositoryProvider).delete(id));

  // Umumiy shablon: loading -> bajarish -> data yoki error.
  Future<void> _run(Future<void> Function() action) async {
    state = const AsyncLoading();
    // `AsyncValue.guard` - try/catch'ni o'zi qiladi: xato bo'lsa
    // `AsyncError`, bo'lmasa `AsyncData` qaytaradi.
    state = await AsyncValue.guard(action);
    // UI xatoni `state` orqali ko'rsatadi, chaqiruvchi esa `await` bilan
    // natijani kutadi. Xato bo'lsa chaqiruvchiga ham bildiramiz.
    if (state case AsyncError(:final error, :final stackTrace)) {
      Error.throwWithStackTrace(error, stackTrace);
    }
  }
}
