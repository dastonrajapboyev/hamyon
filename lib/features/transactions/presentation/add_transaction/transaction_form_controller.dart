// =============================================================================
// transaction_form_controller.dart - FORMA MANTIQI
// =============================================================================
// Forma qoidalari UI'da emas, shu yerda:
//   - tur o'zgarsa, eski turdagi kategoriya tanlovi tozalanadi
//   - sana tanlanganda vaqt qanday belgilanadi
//   - saqlashda bo'sh joylar olib tashlanadi
// Natijada qoidalarni widget chizmasdan test qilish mumkin.
// React'da forma mantiqini custom hook'ga (`useTransactionForm`) chiqarishga
// o'xshaydi.
// =============================================================================

import 'package:hamyon/core/domain/money.dart';
import 'package:hamyon/core/providers/core_providers.dart';
import 'package:hamyon/features/transactions/domain/entities/transaction_type.dart';
import 'package:hamyon/features/transactions/presentation/add_transaction/transaction_draft.dart';
import 'package:hamyon/features/transactions/presentation/providers/transactions_controller.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'transaction_form_controller.g.dart';

// Parametrli Notifier (family): har bir `initialType` uchun alohida holat.
// autoDispose (default): sheet yopilganda holat o'chadi, keyingi safar
// forma toza ochiladi.
@riverpod
class TransactionForm extends _$TransactionForm {
  @override
  TransactionDraft build({required TransactionType initialType}) =>
      TransactionDraft(
        type: initialType,
        occurredAt: ref.read(clockProvider)(),
      );

  // `state = state.copyWith(...)` - immutable yangilash.
  // React'dagi `setForm(f => ({...f, amount}))` bilan bir xil.

  void setAmount(Money? amount) => state = state.copyWith(amount: amount);

  void setType(TransactionType type) {
    if (type == state.type) return;
    // Xarajat kategoriyasi daromadga to'g'ri kelmaydi: tanlovni tozalaymiz.
    state = state.copyWith(type: type, categoryId: null);
  }

  void setCategory(String categoryId) =>
      state = state.copyWith(categoryId: categoryId);

  void setNote(String note) => state = state.copyWith(note: note);

  /// Foydalanuvchi KUNni tanlaydi (soatni emas).
  //
  // Vaqt sifatida HOZIRGI soat olinadi: kechagi ikki xarajat kiritilsa,
  // ular kiritilgan tartibda turadi. Kelajakdagi sana tanlab bo'lmaydi
  // (date picker `maximumDate` bilan cheklaydi), lekin himoya uchun
  // bu yerda ham tekshiramiz.
  void setDate(DateTime day) {
    final now = ref.read(clockProvider)();
    final combined = DateTime(
      day.year,
      day.month,
      day.day,
      now.hour,
      now.minute,
      now.second,
    );
    state = state.copyWith(occurredAt: combined.isAfter(now) ? now : combined);
  }

  /// Saqlaydi va yangi operatsiya ID'sini qaytaradi.
  /// Forma to'liq bo'lmasa - `StateError` (UI bunga yo'l qo'ymasligi kerak).
  Future<String> submit() {
    final draft = state;
    final amount = draft.amount;
    final categoryId = draft.categoryId;
    if (!draft.canSubmit || amount == null || categoryId == null) {
      throw StateError("Forma to'liq emas");
    }

    final note = draft.note.trim();
    return ref
        .read(transactionsControllerProvider.notifier)
        .add(
          type: draft.type,
          amount: amount,
          categoryId: categoryId,
          occurredAt: draft.occurredAt,
          // Bo'sh izoh bazaga `''` emas, `null` bo'lib tushsin.
          note: note.isEmpty ? null : note,
        );
  }
}
