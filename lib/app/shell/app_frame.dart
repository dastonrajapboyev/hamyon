// =============================================================================
// app_frame.dart - ILOVANING TASHQI "RAMKASI"
// =============================================================================
// 1) Keng ekran (web desktop, planshet): kontent 600px dan kengaymaydi va
//    markazda turadi. Aks holda 1920px ekranda ro'yxat qatorlari va
//    tugmalar butun kenglikka cho'zilib ketadi. CSS'dagi
//      .app { max-width: 600px; margin: 0 auto; }
//
// 2) Sheet ochilganda orqadagi ekran kichrayadi va uning ORTI ko'rinadi.
//    U yerda hech narsa chizilmasa, web'da HTML sahifaning oq foni chiqadi
//    (dark rejimda ayniqsa yomon). iOS'dagidek qora fon qo'yamiz.
// =============================================================================

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:hamyon/core/design_system/design_system.dart';

class AppFrame extends StatelessWidget {
  const new({required this.child, super.key});

  final Widget child;

  /// Telefon kengligidan biroz katta: planshet/desktop'da ham ilova "ilova"
  /// bo'lib ko'rinadi, ro'yxatlar o'qish uchun qulay kenglikda qoladi.
  static const double maxContentWidth = 600;

  @override
  Widget build(BuildContext context) {
    // Ramka atrofidagi joy ilova foni bilan bir xil: chegara ko'rinmaydi.
    return ColoredBox(
      color: AppColors.background.resolveFrom(context),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: maxContentWidth),
          child: ColoredBox(color: AppColors.backdrop, child: child),
        ),
      ),
    );
  }
}
