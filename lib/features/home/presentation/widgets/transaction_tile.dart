// =============================================================================
// transaction_tile.dart - RO'YXATDAGI BITTA OPERATSIYA
// =============================================================================

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:hamyon/core/design_system/design_system.dart';
import 'package:hamyon/core/formatting/money_format.dart';
import 'package:hamyon/features/home/presentation/models/day_group.dart';
import 'package:hamyon/features/transactions/domain/entities/transaction_type.dart';
import 'package:hamyon/features/transactions/presentation/category_visuals.dart';

class TransactionTile extends StatelessWidget {
  const new({required this.item, super.key});

  final TransactionItem item;

  @override
  Widget build(BuildContext context) {
    // Record maydonlarini "destructuring" qilish (TS: const {a, b} = item).
    final (:transaction, :category) = item;
    final note = transaction.note;

    // Rang qoidasi (Apple Wallet uslubi): daromad - yashil, xarajat -
    // oddiy matn rangi. Hamma narsa qizil bo'lsa, ro'yxat "xavotirli"
    // ko'rinadi. Qizil faqat ogohlantirish uchun.
    final amountColor = switch (transaction.type) {
      TransactionType.income => AppColors.income,
      TransactionType.expense => AppColors.textPrimary,
    }.resolveFrom(context);

    return CupertinoListTile(
      leading: AppIconBadge(
        icon: category?.icon ?? CupertinoIcons.tag_fill,
        color: category?.color ?? CupertinoColors.systemGrey,
      ),
      title: Text(category?.name ?? 'Kategoriyasiz'),
      // `note == null ? null : ...` - izoh bo'lmasa subtitle umuman yo'q,
      // qator balandligi ham kichik bo'ladi.
      subtitle: note == null || note.isEmpty
          ? null
          : Text(note, maxLines: 1, overflow: TextOverflow.ellipsis),
      additionalInfo: Text(
        formatMoney(transaction.signedAmount, sign: MoneySign.always),
        style: TextStyle(
          color: amountColor,
          fontWeight: FontWeight.w600,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}
