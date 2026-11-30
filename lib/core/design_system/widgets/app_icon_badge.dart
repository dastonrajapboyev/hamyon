// =============================================================================
// app_icon_badge.dart - RANGLI IKONKA
// =============================================================================
// Ikki uslub:
//   filled - to'q rangli kvadrat, oq ikonka (iOS Settings: Til, Valyuta)
//   tinted - och rangli fon, rangli ikonka (kategoriyalar, operatsiyalar)
// Tinted ro'yxatda "yumshoqroq" ko'rinadi: o'nlab yorqin kvadrat ko'zni
// charchatadi, rang esa baribir tanib olinadi.
// =============================================================================

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:hamyon/core/design_system/tokens/app_colors.dart';

enum AppIconBadgeStyle { filled, tinted }

class AppIconBadge extends StatelessWidget {
  const new({
    required this.icon,
    required this.color,
    this.size = 28,
    this.style = AppIconBadgeStyle.filled,
    super.key,
  });

  final IconData icon;

  /// Asosiy rang. Dinamik rang bo'lsa ham bo'ladi, o'zimiz resolve qilamiz.
  final Color color;

  /// iOS'da `CupertinoListTile` leading o'lchami 28.
  final double size;
  final AppIconBadgeStyle style;

  @override
  Widget build(BuildContext context) {
    // `CupertinoDynamicColor.resolve` - oddiy `Color` kelsa o'zini,
    // dinamik rang kelsa hozirgi rejimga mosini qaytaradi.
    final base = CupertinoDynamicColor.resolve(color, context);
    final isDark = CupertinoTheme.brightnessOf(context) == Brightness.dark;

    final (background, foreground) = switch (style) {
      AppIconBadgeStyle.filled => (base, AppColors.onAccent),
      // `withValues(alpha:)` - shaffoflik (CSS'dagi `rgb(... / 0.16)`).
      // Dark fonda och rang ko'proq "yonib" ketadi, shuning uchun biroz
      // kuchliroq fon.
      AppIconBadgeStyle.tinted => (
        base.withValues(alpha: isDark ? 0.22 : 0.14),
        base,
      ),
    };

    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: background,
          // Radius o'lchamga proporsional: 28 -> 7, 44 -> 11
          // (iOS ikonka shakli).
          borderRadius: BorderRadius.all(Radius.circular(size * 0.25)),
        ),
        child: Icon(icon, size: size * 0.56, color: foreground),
      ),
    );
  }
}
