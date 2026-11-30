// =============================================================================
// app_frame.dart - NAVIGATOR ORTIDAGI FON
// =============================================================================
// Telefonda sheet ochilganda orqadagi ekran kichrayadi va uning ORTI
// ko'rinadi. U yerda hech narsa chizilmasa, web'da HTML sahifaning oq foni
// chiqadi (dark rejimda ayniqsa yomon). Shuning uchun `AppColors.backdrop`.
//
// Avval 600px cheklov ham shu yerda edi: butun Navigator 600px ustunga
// solingan edi. Natijada desktop'da sheet ochilsa, kulrang sahifa o'rtasida
// QORA to'rtburchak paydo bo'lardi, dialog xiralashtirishi esa ekranning
// faqat o'rtasini qoplardi. Endi cheklov sahifalarning o'zida
// (`AppShell` -> `AppMaxWidth`), Navigator esa butun oynani egallaydi.
// =============================================================================

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:hamyon/core/design_system/design_system.dart';

class AppFrame extends StatelessWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.backdrop.resolveFrom(context),
      child: child,
    );
  }
}
