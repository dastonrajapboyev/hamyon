/// Operatsiya turi.
//
// Domain qatlami - SOF DART: bu papkada `cupertino_ui` yoki boshqa Flutter
// importi bo'lmaydi. Shunda biznes mantiqni server (Dart), CLI yoki
// testda Flutter'siz ishlatish mumkin.
enum TransactionType {
  income,
  expense;

  // Enum ichida getter (enhanced enum, Dart 2.17+). TS enum'larida bunday
  // imkoniyat yo'q, u yerda alohida funksiya yozilardi.

  /// Balansga ta'sir belgisi: daromad +1, xarajat -1.
  int get sign => switch (this) {
    TransactionType.income => 1,
    TransactionType.expense => -1,
  };
}
