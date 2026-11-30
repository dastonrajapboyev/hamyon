// =============================================================================
// app_shell.dart - TAB BAR'LI "LAYOUT"
// =============================================================================
// Hamma tablar uchun umumiy qobiq: tepada joriy tab kontenti, pastda
// iOS tab bar. Next.js'dagi `layout.tsx` ga o'xshaydi: sahifa
// almashganda layout qayta yaratilmaydi, faqat `children` o'zgaradi.
// =============================================================================

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:hamyon/core/design_system/design_system.dart';

class AppShell extends StatelessWidget {
  const new({required this.navigationShell, super.key});

  /// go_router bergan joriy tab kontenti (React'dagi `<Outlet />`).
  final StatefulNavigationShell navigationShell;

  // Tab tartibi router'dagi `branches` tartibi bilan bir xil bo'lishi shart.
  static const _items = [
    BottomNavigationBarItem(
      icon: Icon(CupertinoIcons.house),
      activeIcon: Icon(CupertinoIcons.house_fill),
      label: 'Bosh',
    ),
    BottomNavigationBarItem(
      icon: Icon(CupertinoIcons.chart_pie),
      activeIcon: Icon(CupertinoIcons.chart_pie_fill),
      label: 'Statistika',
    ),
    BottomNavigationBarItem(
      icon: Icon(CupertinoIcons.settings),
      activeIcon: Icon(CupertinoIcons.settings_solid),
      label: 'Sozlamalar',
    ),
  ];

  void _onTap(int index) {
    // iOS odati: aktiv tabni qayta bossangiz, u tabning boshiga qaytadi
    // (masalan, "Ilova haqida"dan "Sozlamalar"ga). Boshqa tabga o'tganda
    // esa o'sha tabning oxirgi holati tiklanadi.
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final tabBar = CupertinoTabBar(
      currentIndex: navigationShell.currentIndex,
      onTap: _onTap,
      items: _items,
    );

    // iOS'da kontent tab bar OSTIDAN o'tadi va tab bar xira (blur) ko'rinadi.
    // Buning uchun `Column` emas, `Stack` ishlatamiz: kontent butun ekranni
    // egallaydi, tab bar uning ustida pastga yopishadi.
    // CSS'dagi `position: fixed; bottom: 0` bilan bir xil.
    final mediaQuery = MediaQuery.of(context);

    // `AppMaxWidth` - keng ekranda tablar va kontent 600px ustunda.
    return AppMaxWidth(
      child: Stack(
        children: [
          // Kontentga "pastda tab bar balandligicha joy band" deb aytamiz.
          // Shunda ro'yxatning oxirgi qatori tab bar ostida qolib ketmaydi,
          // lekin scroll qilganda kontent tab bar orqasidan ko'rinadi.
          // CupertinoTabScaffold ichida ham aynan shunday qilingan.
          MediaQuery(
            data: mediaQuery.copyWith(
              padding: mediaQuery.padding.copyWith(
                bottom: tabBar.preferredSize.height + mediaQuery.padding.bottom,
              ),
            ),
            child: navigationShell,
          ),
          Align(alignment: Alignment.bottomCenter, child: tabBar),
        ],
      ),
    );
  }
}
