// =============================================================================
// app_colors.dart - RANG TOKENLARI
// =============================================================================
// Ilovadagi BARCHA ranglar shu yerdan olinadi. Widget ichida hech qachon
// `Color(0xFF...)` yozilmaydi. React'dagi `theme.colors.primary` yoki
// Tailwind'dagi `bg-primary` bilan bir xil g'oya.
//
// Har bir rang `CupertinoDynamicColor`: light va dark rejim uchun ikki xil
// qiymat. Ishlatishda har doim `.resolveFrom(context)` chaqiriladi.
//
// Palitra (2-dars, 8-darsdan keyin yangilandi):
//   brend      - ishonchli moliyaviy ko'k
//   fon        - light'da iliq kulrang, dark'da sof qora emas
//                (ko'zni kamroq charchatadi)
//   semantika  - daromad yashil, xarajat marjon-qizil (agressiv emas)
// =============================================================================

import 'package:cupertino_ui/cupertino_ui.dart';

/// Semantik rang tokenlari.
//
// `abstract final class` - bu class'dan obyekt yaratib ham, meros olib ham
// bo'lmaydi. Faqat "namespace" sifatida ishlatiladi.
// TS'dagi `export const AppColors = { ... } as const` ga o'xshaydi.
abstract final class AppColors {
  // --- Brend ----------------------------------------------------------------

  /// Asosiy brend rangi (tugmalar, aktiv tab, tanlangan elementlar).
  //
  // Dark rejimda rang biroz yorqinroq: aks holda qora fonda xira ko'rinadi.
  static const CupertinoDynamicColor primary =
      CupertinoDynamicColor.withBrightness(
        color: Color(0xFF2F6BFF),
        darkColor: Color(0xFF5B8CFF),
      );

  /// Balans kartochkasi gradienti (yuqori-chap -> pastki-o'ng).
  static const CupertinoDynamicColor heroStart =
      CupertinoDynamicColor.withBrightness(
        color: Color(0xFF3D7BFF),
        darkColor: Color(0xFF2B5BE0),
      );
  static const CupertinoDynamicColor heroEnd =
      CupertinoDynamicColor.withBrightness(
        color: Color(0xFF5B3DF5),
        darkColor: Color(0xFF4A2FC9),
      );

  // --- Moliyaviy semantika ---------------------------------------------
  // Nomlar "nima uchun"ni bildiradi, "qanday rang"ni emas: `income`, `green`
  // emas. Ertaga dizayner daromad rangini o'zgartirsa, faqat shu qator
  // o'zgaradi.

  /// Daromad summalari.
  static const CupertinoDynamicColor income =
      CupertinoDynamicColor.withBrightness(
        color: Color(0xFF13A36B),
        darkColor: Color(0xFF34D399),
      );

  /// Xarajat (ogohlantiruvchi joylarda: manfiy balans, o'chirish).
  static const CupertinoDynamicColor expense =
      CupertinoDynamicColor.withBrightness(
        color: Color(0xFFE5484D),
        darkColor: Color(0xFFFF6B6B),
      );

  // --- Fon va sirtlar ---------------------------------------------------

  /// Ekran foni.
  static const CupertinoDynamicColor background =
      CupertinoDynamicColor.withBrightness(
        color: Color(0xFFF3F4F8),
        darkColor: Color(0xFF0B0B10),
      );

  /// Fon ustidagi kartochka va ro'yxat foni.
  static const CupertinoDynamicColor surface =
      CupertinoDynamicColor.withBrightness(
        color: Color(0xFFFFFFFF),
        darkColor: Color(0xFF17171E),
      );

  /// Bosilgan qator foni (dark'da ham to'q, oq "chaqnash" bo'lmasin).
  static const CupertinoDynamicColor surfacePressed =
      CupertinoDynamicColor.withBrightness(
        color: Color(0xFFE6E8EF),
        darkColor: Color(0xFF262630),
      );

  /// Nav bar va tab bar foni: yarim shaffof, orqasida blur (iOS uslubi).
  static const CupertinoDynamicColor bar = CupertinoDynamicColor.withBrightness(
    color: Color(0xE6F3F4F8),
    darkColor: Color(0xE60B0B10),
  );

  /// Web uchun NOSHAFFOF bar foni. Fon to'liq noshaffof bo'lsa, Cupertino
  /// bar'lari blur'ni (BackdropFilter) umuman chizmaydi. Web'da blur har
  /// kadrda orqadagi tasvirni qayta ishlaydi va scroll'ni qotiradi.
  static const CupertinoDynamicColor barOpaque = background;

  // --- Matn ---------------------------------------------------------------

  /// Asosiy matn.
  static const CupertinoDynamicColor textPrimary =
      CupertinoDynamicColor.withBrightness(
        color: Color(0xFF111118),
        darkColor: Color(0xFFF4F4F7),
      );

  /// Ikkinchi darajali matn (izoh, sana, sarlavha ostidagi yozuv).
  static const CupertinoDynamicColor textSecondary =
      CupertinoDynamicColor.withBrightness(
        color: Color(0xFF6B6F80),
        darkColor: Color(0xFF9A9DAE),
      );

  /// Ajratuvchi chiziqlar.
  static const CupertinoDynamicColor separator =
      CupertinoDynamicColor.withBrightness(
        color: Color(0xFFE3E5EC),
        darkColor: Color(0xFF2A2A34),
      );

  /// Rangli fon ustidagi matn/ikonka (gradient kartochka, filled badge).
  static const Color onAccent = Color(0xFFFFFFFF);

  /// Sheet ochilganda orqadagi ekran kichrayadi: uning ORTIDAGI fon.
  //
  // iOS'da ikkala rejimda ham qora, lekin light rejimda qora "teshik"
  // keskin ko'rinadi. Light'da to'qroq kulrang-ko'k: kichraygan ekran
  // (ustiga 10% qoralik tushadi) undan baribir ajralib turadi.
  static const CupertinoDynamicColor backdrop =
      CupertinoDynamicColor.withBrightness(
        color: Color(0xFFC3C7D4),
        darkColor: Color(0xFF000000),
      );

  /// Keng ekranda oyna (dialog) ortidagi xiralashtiruvchi qatlam.
  static const Color scrim = Color(0x66000000);

  /// Pastdagi qisqa xabar (toast) foni: har ikki rejimda to'q, kontentdan
  /// keskin ajralib tursin (iOS/Android "snackbar" uslubi).
  static const CupertinoDynamicColor toast =
      CupertinoDynamicColor.withBrightness(
        color: Color(0xFF1C1D24),
        darkColor: Color(0xFF2E2F3A),
      );

  /// Toast ichidagi amal tugmasi (to'q fonda o'qiladigan och ko'k).
  static const Color toastAction = Color(0xFF8FB0FF);

  /// Suzib turgan oynalar soyasi.
  static const Color shadow = Color(0x40000000);
}
