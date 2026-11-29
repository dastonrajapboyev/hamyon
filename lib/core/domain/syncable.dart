// =============================================================================
// syncable.dart - SINXRONIZATSIYA QILINADIGAN OBYEKT SHARTNOMASI
// =============================================================================
// 11-12-darslarda ilova serverga (Cloudflare D1) o'zgarishlarni yuboradi
// va oladi. Buning uchun HAR BIR yozuvda shu maydonlar bo'lishi shart:
//
//   id         - UUID v7, telefonda yaratiladi. Internet bo'lmasa ham
//                yangi yozuvga ID berish mumkin, server bilan to'qnashmaydi.
//   createdAt  - yaratilgan vaqt (UTC)
//   updatedAt  - oxirgi o'zgarish (UTC). Sync "since" so'rovlari va
//                konfliktlarni hal qilish (last-write-wins) shunga tayanadi.
//   deletedAt  - "yumshoq o'chirish" (soft delete). Yozuv bazadan
//                o'chirilmaydi, faqat belgi qo'yiladi. Aks holda boshqa
//                qurilma "bu yozuv o'chirilgan"ligini bilolmaydi.
// =============================================================================

/// Sync qilinadigan har bir entity shu interfeysni amalga oshiradi.
//
// `abstract interface class` - faqat `implements` qilish mumkin (TS'dagi
// `interface`). Ichida implementatsiya yo'q, faqat shartnoma.
abstract interface class Syncable {
  String get id;
  DateTime get createdAt;
  DateTime get updatedAt;
  DateTime? get deletedAt;
}

/// Hamma `Syncable`lar uchun umumiy yordamchi getter.
//
// `extension` - mavjud tipga metod qo'shish (C#'dagi extension method).
// Interfeysni buzmasdan, har bir class'da takrorlamasdan logika beradi.
extension SyncableX on Syncable {
  bool get isDeleted => deletedAt != null;
}
