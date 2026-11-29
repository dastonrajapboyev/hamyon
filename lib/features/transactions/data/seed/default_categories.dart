// =============================================================================
// default_categories.dart - BOSHLANG'ICH KATEGORIYALAR
// =============================================================================
// Baza birinchi marta yaratilganda shu kategoriyalar qo'shiladi.
//
// MUHIM: ID'lar QAT'IY (UUID v7 emas). Nega?
// Foydalanuvchi telefon va web'da ilovani ochsa, ikkala qurilma ham
// default kategoriyalarni yaratadi. ID'lar tasodifiy bo'lsa, sync'dan
// keyin har bir kategoriya IKKITADAN bo'lib qolardi. Qat'iy ID bilan
// ikkala qurilmadagi "Oziq-ovqat" bitta yozuv hisoblanadi.
// =============================================================================

import 'package:hamyon/features/transactions/domain/entities/category.dart';
import 'package:hamyon/features/transactions/domain/entities/transaction_type.dart';

// Dart 3 RECORD tipi: `(String, String, int)` - nomsiz kortej.
// TS'dagi tuple `[string, string, number]` ga o'xshaydi, lekin nomli
// maydonlar ham bo'lishi mumkin: `({String id, String name})`.
typedef _Seed = ({String id, String name, String iconKey, int colorArgb});

const _expense = <_Seed>[
  (
    id: 'default-food',
    name: 'Oziq-ovqat',
    iconKey: 'cart',
    colorArgb: 0xFFFF9500,
  ),
  (
    id: 'default-transport',
    name: 'Transport',
    iconKey: 'car',
    colorArgb: 0xFF007AFF,
  ),
  (id: 'default-home', name: 'Uy-joy', iconKey: 'house', colorArgb: 0xFF5856D6),
  (
    id: 'default-utilities',
    name: 'Kommunal',
    iconKey: 'bolt',
    colorArgb: 0xFF30B0C7,
  ),
  (
    id: 'default-health',
    name: "Sog'liq",
    iconKey: 'heart',
    colorArgb: 0xFFFF2D55,
  ),
  (id: 'default-clothes', name: 'Kiyim', iconKey: 'bag', colorArgb: 0xFFAF52DE),
  (
    id: 'default-fun',
    name: "Ko'ngilochar",
    iconKey: 'gamepad',
    colorArgb: 0xFFFF3B30,
  ),
  (
    id: 'default-education',
    name: "Ta'lim",
    iconKey: 'book',
    colorArgb: 0xFF34C759,
  ),
  (
    id: 'default-other-expense',
    name: 'Boshqa',
    iconKey: 'ellipsis',
    colorArgb: 0xFF8E8E93,
  ),
];

const _income = <_Seed>[
  (
    id: 'default-salary',
    name: 'Maosh',
    iconKey: 'briefcase',
    colorArgb: 0xFF34C759,
  ),
  (id: 'default-gift', name: "Sovg'a", iconKey: 'gift', colorArgb: 0xFFFF9500),
  (
    id: 'default-other-income',
    name: 'Boshqa',
    iconKey: 'ellipsis',
    colorArgb: 0xFF8E8E93,
  ),
];

/// Default kategoriyalar ro'yxati.
//
// `now` tashqaridan beriladi (domain'dagi kabi: deterministik testlar).
List<Category> buildDefaultCategories(DateTime now) {
  final utcNow = now.toUtc();

  // `List<Category> build(...)` - ichki (local) funksiya.
  // `indexed` - (index, element) juftliklarini beradi, JS'dagi
  // `array.entries()` ga o'xshaydi. `for (final (i, seed) in ...)` -
  // record'ni "destructuring" (TS'dagi `const [i, seed] = ...`).
  List<Category> build(List<_Seed> seeds, TransactionType type) => [
    for (final (i, seed) in seeds.indexed)
      Category(
        id: seed.id,
        name: seed.name,
        type: type,
        iconKey: seed.iconKey,
        colorArgb: seed.colorArgb,
        sortOrder: i,
        createdAt: utcNow,
        updatedAt: utcNow,
      ),
  ];

  return [
    ...build(_expense, TransactionType.expense),
    ...build(_income, TransactionType.income),
  ];
}
