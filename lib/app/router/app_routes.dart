// =============================================================================
// app_routes.dart - MARSHRUT (ROUTE) YO'LLARI
// =============================================================================
// Hamma URL yo'llari bitta joyda. Kod ichida `'/settings/about'` kabi
// "sehrli string" yozilmaydi: xato yozilsa kompilyator ushlamaydi.
// Next.js'da `routes.ts` faylida `export const ROUTES = {...}` qilgandek.
// =============================================================================

abstract final class AppRoutes {
  static const String home = '/';
  static const String statistics = '/statistics';
  static const String settings = '/settings';

  /// `settings` ichidagi ichki (nested) sahifa.
  //
  // To'liq yo'l navigatsiya uchun (`context.go(AppRoutes.about)`),
  // nisbiy segment esa router konfiguratsiyasi uchun kerak.
  static const String about = '$settings/$aboutSegment';
  static const String aboutSegment = 'about';
}
