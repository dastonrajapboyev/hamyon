// =============================================================================
// settings_screen.dart - SOZLAMALAR
// =============================================================================
// Hozircha faqat navigatsiyani ko'rsatadi: "Ilova haqida" ichki sahifasi.
// Til, valyuta va mavzu sozlamalari 14-darsda ishlaydigan bo'ladi.
// =============================================================================

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:hamyon/app/router/app_routes.dart';
import 'package:hamyon/core/design_system/design_system.dart';

class SettingsScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          const CupertinoSliverNavigationBar(largeTitle: Text('Sozlamalar')),
          const SliverToBoxAdapter(
            child: AppSection(
              header: 'Umumiy',
              footer: 'Bu sozlamalar 14-darsda ishga tushadi.',
              children: [
                CupertinoListTile(
                  leading: AppIconBadge(
                    icon: CupertinoIcons.globe,
                    color: CupertinoColors.systemBlue,
                  ),
                  title: Text('Til'),
                  additionalInfo: Text("O'zbekcha"),
                ),
                CupertinoListTile(
                  leading: AppIconBadge(
                    icon: CupertinoIcons.money_dollar_circle,
                    color: CupertinoColors.systemGreen,
                  ),
                  title: Text('Valyuta'),
                  additionalInfo: Text('UZS'),
                ),
              ],
            ),
          ),
          SliverToBoxAdapter(
            child: AppSection(
              children: [
                CupertinoListTile(
                  leading: const AppIconBadge(
                    icon: CupertinoIcons.info_circle_fill,
                    color: CupertinoColors.systemGrey,
                  ),
                  title: const Text('Ilova haqida'),
                  trailing: const CupertinoListTileChevron(),
                  // `context.go` - go_router'ning extension metodi
                  // (React Router'dagi `navigate('/settings/about')`).
                  // URL o'zgaradi va router shu URL'ga mos stekni quradi:
                  // [Sozlamalar, Ilova haqida]. Shuning uchun orqaga
                  // tugmasi avtomatik chiqadi.
                  onTap: () => context.go(AppRoutes.about),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
