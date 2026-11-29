// =============================================================================
// app.dart - ROOT WIDGET
// =============================================================================
// React'dagi <App /> komponenti. Ilova darajasidagi narsalar shu yerda:
// tema (ranglar), til, router. 2-darsda tema ulandi, router 3-darsda.
// =============================================================================

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:hamyon/core/design_system/design_system.dart';
import 'package:hamyon/features/home/presentation/home_screen.dart';

/// Ilovaning root widget'i.
//
// `StatelessWidget` - o'z ichki state'i yo'q widget.
// React'dagi oddiy function component bilan bir xil:
//   const HamyonApp = () => <CupertinoApp ... />
//
// Dart'da komponentlar CLASS ko'rinishida yoziladi.
class HamyonApp extends StatelessWidget {
  // Konstruktor (Dart 3.14+ yangi sintaksis).
  // Eskicha:  const HamyonApp({super.key});
  // Yangicha: const new({super.key});
  // Class nomini takrorlash shart emas. Eski darsliklarda eski
  // ko'rinishni ko'rasiz, ikkalasi ham bir xil ishlaydi.
  //
  // `super.key` - React'dagi `key` prop'i bilan bir xil:
  // Flutter widget'larni ro'yxatda farqlash uchun ishlatadi.
  const new({super.key});

  // `build` - React'dagi `return (<JSX />)` qismi.
  // Har safar UI qayta chizilishi kerak bo'lganda chaqiriladi.
  //
  // `@override` - ota class'dagi (StatelessWidget) metodni qayta
  // yozayotganimizni bildiradi.
  //
  // `BuildContext` - widget daraxtdagi "manzil". U orqali tepadagi
  // narsalarga (tema, til, navigator) murojaat qilinadi. React'dagi
  // `useContext` ning manbasiga o'xshaydi.
  @override
  Widget build(BuildContext context) {
    // CupertinoApp - iOS uslubidagi ilova "qobig'i".
    // Material'dagi MaterialApp'ning iOS versiyasi.
    // Biz uni HAMMA platformada (Android, Web, Windows...) ishlatamiz,
    // shuning uchun ilova hamma joyda bir xil iOS ko'rinishida bo'ladi.
    return const CupertinoApp(
      title: 'Hamyon',

      // O'ng yuqoridagi qizil "DEBUG" yozuvini yashiradi.
      debugShowCheckedModeBanner: false,

      // Design system temasi: brend rangi, fon. Pastdagi hamma
      // Cupertino widget'lar shu temani oladi (React'dagi ThemeProvider).
      theme: AppTheme.theme,

      // Vaqtinchalik: router 3-darsda qo'shiladi.
      home: HomeScreen(),
    );
  }
}
