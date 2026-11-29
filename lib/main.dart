// =============================================================================
// main.dart - ilovaning KIRISH NUQTASI
// =============================================================================
// React'dagi `index.tsx` / `main.tsx` bilan bir xil vazifa:
//   ReactDOM.createRoot(root).render(<Provider><App /></Provider>)
//
// Bu faylda imkon qadar KAM kod bo'lishi kerak. Faqat:
//   1) ilovani ishga tushirishdan oldingi sozlamalar
//   2) root widget'ni (HamyonApp) ishga tushirish
// =============================================================================

// `package:` - loyiha yoki tashqi paketdan import.
// React'dagi `import { App } from '@/app/app'` ga o'xshaydi.
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hamyon/app/app.dart';

// Dart'da har bir dastur `main()` funksiyasidan boshlanadi.
// `void` - hech narsa qaytarmaydi (TS'dagi `: void`).
void main() {
  // Flutter "dvigateli"ni tayyorlaydi. Keyingi darslarda `main` ichida
  // database ochish kabi async ishlar bo'ladi, ular uchun bu majburiy.
  WidgetsFlutterBinding.ensureInitialized();

  // `runApp` - widget daraxtining ildizini ekranga chiqaradi.
  runApp(
    // ProviderScope - Riverpod'ning "konteyneri". Barcha state shu yerda
    // saqlanadi. React'dagi <Provider store={store}> yoki
    // <QueryClientProvider> bilan bir xil g'oya: ilovaning ENG tepasida
    // turishi shart.
    //
    // `const` - widget compile-time'da yaratiladi va qayta build'da
    // qayta yaratilmaydi. Bu performance uchun muhim: Dart'da imkoni
    // bo'lgan joyda doim `const` yozing (linter o'zi eslatadi).
    const ProviderScope(child: HamyonApp()),
  );
}
