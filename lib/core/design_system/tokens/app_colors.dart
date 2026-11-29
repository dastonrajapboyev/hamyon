// =============================================================================
// app_colors.dart - RANG TOKENLARI
// =============================================================================
// Ilovadagi BARCHA ranglar shu yerdan olinadi. Widget ichida hech qachon
// `Color(0xFF...)` yozilmaydi. React'dagi `theme.colors.primary` yoki
// Tailwind'dagi `bg-primary` bilan bir xil g'oya.
//
// Har bir rang `CupertinoDynamicColor`: light va dark rejim uchun ikki xil
// qiymat. Ishlatishda har doim `.resolveFrom(context)` chaqiriladi.
// =============================================================================

import 'package:cupertino_ui/cupertino_ui.dart';

/// Semantik rang tokenlari.
//
// `abstract final class` - bu class'dan obyekt yaratib ham, meros olib ham
// bo'lmaydi. Faqat "namespace" sifatida ishlatiladi.
// TS'dagi `export const AppColors = { ... } as const` ga o'xshaydi.
abstract final class AppColors {
  // --- Brend ----------------------------------------------------------------

  /// Asosiy brend rangi (tugmalar, aktiv elementlar).
  //
  // `withBrightness` - light va dark uchun alohida qiymat.
  // Dark rejimda rang biroz yorqinroq bo'ladi, aks holda qora fonda
  // xira ko'rinadi (Apple ham o'z ranglarini shunday qiladi).
  static const CupertinoDynamicColor primary =
      CupertinoDynamicColor.withBrightness(
        color: Color(0xFF5856D6),
        darkColor: Color(0xFF7D7AFF),
      );

  // --- Moliyaviy semantika ---------------------------------------------
  // Nomlar "nima uchun"ni bildiradi, "qanday rang"ni emas: `income`, `green`
  // emas. Ertaga dizayner daromad rangini o'zgartirsa, faqat shu qator
  // o'zgaradi.

  /// Daromad summalari.
  static const CupertinoDynamicColor income =
      CupertinoDynamicColor.withBrightness(
        color: Color(0xFF248A3D),
        darkColor: Color(0xFF30D158),
      );

  /// Xarajat summalari.
  static const CupertinoDynamicColor expense =
      CupertinoDynamicColor.withBrightness(
        color: Color(0xFFD70015),
        darkColor: Color(0xFFFF453A),
      );

  // --- Fon va matn -----------------------------------------------------
  // iOS'ning tayyor tizim ranglariga semantik nom (alias) beramiz.
  // Ular allaqachon light/dark va yuqori kontrast rejimlarini qo'llaydi.

  /// Ekran foni (iOS Settings'dagi kulrang fon).
  static const CupertinoDynamicColor background =
      CupertinoColors.systemGroupedBackground;

  /// Fon ustidagi kartochka va ro'yxat foni.
  static const CupertinoDynamicColor surface =
      CupertinoColors.secondarySystemGroupedBackground;

  /// Asosiy matn.
  static const CupertinoDynamicColor textPrimary = CupertinoColors.label;

  /// Ikkinchi darajali matn (izoh, sana).
  static const CupertinoDynamicColor textSecondary =
      CupertinoColors.secondaryLabel;

  /// Ajratuvchi chiziqlar.
  static const CupertinoDynamicColor separator = CupertinoColors.separator;

  /// Rangli fon ustidagi matn/ikonka (masalan, ikonka badge ichida).
  static const Color onAccent = CupertinoColors.white;
}
