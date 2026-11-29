// =============================================================================
// transaction_draft.dart - FORMA HOLATI (hali saqlanmagan operatsiya)
// =============================================================================
// `Transaction` (domain) - TO'G'RI ma'lumot: summa musbat, kategoriya bor.
// `TransactionDraft` - foydalanuvchi YOZAYOTGAN ma'lumot: summa bo'sh
// bo'lishi, kategoriya tanlanmagan bo'lishi mumkin. Ikkalasini aralashtirish
// mumkin emas, shuning uchun alohida class.
// React Hook Form'dagi "form values" va backend'ga ketadigan DTO farqi.
// =============================================================================

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hamyon/core/domain/money.dart';
import 'package:hamyon/core/formatting/amount_input.dart';
import 'package:hamyon/features/transactions/domain/entities/transaction_type.dart';

part 'transaction_draft.freezed.dart';

/// Izohning eng katta uzunligi.
const maxNoteLength = 200;

@freezed
abstract class TransactionDraft with _$TransactionDraft {
  const factory({
    required TransactionType type,
    required DateTime occurredAt,
    Money? amount,
    String? categoryId,
    @Default('') String note,
  }) = _TransactionDraft;

  const new _();

  /// Summa xatosi (UI qizil matn bilan ko'rsatadi) yoki `null`.
  //
  // Bo'sh summa "xato" emas: foydalanuvchi hali yozmagan. Faqat
  // "Saqlash" tugmasi o'chiq turadi.
  String? get amountError {
    final amount = this.amount;
    if (amount == null) return null;
    if (!amount.isPositive) return "Summa 0 dan katta bo'lishi kerak";
    if (amount > const Money.fromMajor(maxAmountMajor)) {
      return 'Summa juda katta';
    }
    return null;
  }

  /// Saqlash mumkinmi: summa to'g'ri va kategoriya tanlangan.
  bool get canSubmit =>
      amount != null &&
      amountError == null &&
      categoryId != null &&
      note.length <= maxNoteLength;
}
