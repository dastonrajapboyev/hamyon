// =============================================================================
// category_visuals.dart - DOMAIN KALITLARINI UI'GA AYLANTIRISH
// =============================================================================
// Domain'da kategoriya ikonkasi string (`'cart'`), rangi int
// (`0xFFFF9500`). Domain Flutter'ni bilmaydi (4-dars). Ularni `IconData`
// va `Color`ga aylantirish - presentation qatlamining ishi.
// =============================================================================

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:hamyon/features/transactions/domain/entities/category.dart';

// `Map<String, IconData>` - TS'dagi `Record<string, IconData>`.
const _icons = <String, IconData>{
  'cart': CupertinoIcons.cart_fill,
  'car': CupertinoIcons.car_fill,
  'house': CupertinoIcons.house_fill,
  'bolt': CupertinoIcons.bolt_fill,
  'heart': CupertinoIcons.heart_fill,
  'bag': CupertinoIcons.bag_fill,
  'gamepad': CupertinoIcons.gamecontroller_fill,
  'book': CupertinoIcons.book_fill,
  'briefcase': CupertinoIcons.briefcase_fill,
  'gift': CupertinoIcons.gift_fill,
  'ellipsis': CupertinoIcons.ellipsis,
};

// `extension` - domain class'ini o'zgartirmasdan unga UI getter'lari
// qo'shamiz. Ular faqat shu faylni import qilgan joyda ko'rinadi.
extension CategoryVisuals on Category {
  /// Noma'lum kalit bo'lsa (masalan, server yangi ikonka qo'shgan, ilova
  /// esa eski versiyada) - umumiy ikonka. Ilova yiqilmaydi.
  IconData get icon => _icons[iconKey] ?? CupertinoIcons.tag_fill;

  Color get color => Color(colorArgb);
}
