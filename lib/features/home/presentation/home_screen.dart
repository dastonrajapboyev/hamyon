// =============================================================================
// home_screen.dart - BOSH EKRAN (vaqtinchalik)
// =============================================================================
// Papka yo'li: features/home/presentation/
//   features/home  -> "home" feature moduli
//   presentation   -> UI qatlami (ekranlar, widget'lar)
//
// Hozircha bu oddiy "salom" ekrani. 7-darsda haqiqiy bosh ekranga
// (balans, oxirgi xarajatlar) aylanadi.
// =============================================================================

import 'package:cupertino_ui/cupertino_ui.dart';

class HomeScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    // CupertinoPageScaffold - iOS ekranining asosiy "skeleti":
    // fon rangi, navigatsiya paneli va kontent joyi.
    return CupertinoPageScaffold(
      // `CustomScrollView` + "sliver"lar - Flutter'da murakkab scroll
      // effektlari uchun. iOS Settings ilovasidagi kabi katta sarlavha
      // scroll qilganda kichrayishi aynan shu bilan qilinadi.
      child: CustomScrollView(
        // `slivers: [...]` - ro'yxat. React'dagi children massivi.
        slivers: [
          // iOS'ning mashhur katta sarlavhasi ("Large Title").
          // Pastga scroll qilsangiz, avtomatik kichrayadi.
          const CupertinoSliverNavigationBar(largeTitle: Text('Hamyon')),

          // Qolgan bo'sh joyni to'ldiradi va ichidagini markazlaydi.
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              // Column - elementlarni VERTIKAL joylashtiradi.
              // CSS'dagi `display: flex; flex-direction: column`.
              child: Column(
                // `mainAxisSize.min` - Column faqat kerakli joyni oladi.
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Tayyor iOS ikonkalari: CupertinoIcons.*
                  const Icon(
                    CupertinoIcons.money_dollar_circle_fill,
                    size: 72,
                    color: CupertinoColors.activeBlue,
                  ),

                  // SizedBox - bo'sh joy (spacer). CSS'dagi `gap`/`margin`
                  // o'rniga Flutter'da shunday qilinadi.
                  const SizedBox(height: 16),

                  Text(
                    'Xush kelibsiz!',
                    // `CupertinoTheme.of(context)` - tepadagi temadan
                    // tayyor iOS shrift uslubini olamiz.
                    // React'dagi `const theme = useTheme()` ga o'xshash.
                    style: CupertinoTheme.of(context)
                        .textTheme
                        .navTitleTextStyle,
                  ),

                  const SizedBox(height: 8),

                  Text(
                    'Xarajatlaringizni oson boshqaring',
                    style: TextStyle(
                      // `secondaryLabel` - "dinamik" rang: light va dark
                      // rejim uchun ikki xil qiymati bor.
                      // `.resolveFrom(context)` hozirgi rejimga mosini
                      // tanlaydi. Busiz rang dark rejimda o'zgarmaydi!
                      color: CupertinoColors.secondaryLabel.resolveFrom(
                        context,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
