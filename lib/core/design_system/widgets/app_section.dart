// =============================================================================
// app_section.dart - GURUHLANGAN RO'YXAT (iOS "inset grouped")
// =============================================================================
// iOS Settings ilovasidagi yumaloq burchakli bloklar. Ichida
// `CupertinoListTile`lar turadi, ular orasidagi chiziqlarni
// `CupertinoListSection` o'zi chizadi.
// =============================================================================

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:hamyon/core/design_system/tokens/app_colors.dart';

class AppSection extends StatelessWidget {
  const new({required this.children, this.header, this.footer, super.key});

  /// Odatda `CupertinoListTile`lar.
  //
  // `List<Widget>` - React'dagi `children: ReactNode[]`.
  final List<Widget> children;

  /// Blok ustidagi kichik sarlavha.
  final String? header;

  /// Blok ostidagi izoh matni.
  final String? footer;

  @override
  Widget build(BuildContext context) {
    // Field'ni lokal o'zgaruvchiga olamiz: Dart field'lar uchun
    // "null emas" degan xulosani (type promotion) qilmaydi, lokal
    // o'zgaruvchi uchun esa qiladi. TS'dagi narrowing bilan bir xil.
    final header = this.header;
    final footer = this.footer;

    return CupertinoListSection.insetGrouped(
      header: header == null ? null : Text(header),
      footer: footer == null
          ? null
          : Text(
              footer,
              style: TextStyle(
                color: AppColors.textSecondary.resolveFrom(context),
              ),
            ),
      children: children,
    );
  }
}
