// =============================================================================
// undo_delete.dart - "OPERATSIYA O'CHIRILDI · QAYTARISH"
// =============================================================================
// O'chirish ikki joydan bo'ladi (ro'yxatda surish, tahrirlash oynasidagi
// tugma), "Qaytarish" mantiqi esa bitta: shu yerda.
// =============================================================================

import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hamyon/core/design_system/design_system.dart';
import 'package:hamyon/features/transactions/domain/entities/transaction.dart';
import 'package:hamyon/features/transactions/presentation/providers/transactions_controller.dart';

/// `deleted` - o'chirishdan OLDINGI holat (uni qayta tiklaymiz).
void showDeletedToast(BuildContext context, Transaction deleted) {
  // "Qaytarish" 4 soniyagacha bosilishi mumkin. Bu vaqtda toast'ni
  // chaqirgan widget (masalan, yopilgan sheet) yo'q bo'lib ketgan bo'ladi,
  // uning `ref`i ishlamaydi. Shuning uchun ilova darajasidagi
  // `ProviderContainer`ni hozir olib qo'yamiz.
  final container = ProviderScope.containerOf(context, listen: false);

  showAppToast(
    context,
    message: "Operatsiya o'chirildi",
    actionLabel: 'Qaytarish',
    onAction: () => unawaited(
      container.read(transactionsControllerProvider.notifier).restore(deleted),
    ),
  );
}
