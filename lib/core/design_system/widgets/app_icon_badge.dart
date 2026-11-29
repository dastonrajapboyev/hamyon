// =============================================================================
// app_icon_badge.dart - RANGLI IKONKA
// =============================================================================
// iOS Settings'dagi kabi: rangli yumaloq kvadrat ichida oq ikonka.
// Ro'yxat qatorlarida (kategoriyalar, sozlamalar) `leading` sifatida.
// =============================================================================

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:hamyon/core/design_system/tokens/app_colors.dart';
import 'package:hamyon/core/design_system/tokens/app_spacing.dart';

class AppIconBadge extends StatelessWidget {
  const new({
    required this.icon,
    required this.color,
    this.size = 28,
    super.key,
  });

  final IconData icon;

  /// Fon rangi. Dinamik rang bo'lsa ham bo'ladi, o'zimiz resolve qilamiz.
  final Color color;

  /// iOS'da `CupertinoListTile` leading o'lchami 28.
  final double size;

  @override
  Widget build(BuildContext context) {
    // `CupertinoDynamicColor.resolve` - oddiy `Color` kelsa o'zini,
    // dinamik rang kelsa hozirgi rejimga mosini qaytaradi.
    final background = CupertinoDynamicColor.resolve(color, context);

    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: background,
          borderRadius: AppRadius.badge,
        ),
        child: Icon(icon, size: size * 0.64, color: AppColors.onAccent),
      ),
    );
  }
}
