// =============================================================================
// category_picker.dart - KATEGORIYA TANLASH (ikonkalar to'ri)
// =============================================================================

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hamyon/core/design_system/design_system.dart';
import 'package:hamyon/features/transactions/domain/entities/category.dart';
import 'package:hamyon/features/transactions/domain/entities/transaction_type.dart';
import 'package:hamyon/features/transactions/presentation/category_visuals.dart';
import 'package:hamyon/features/transactions/presentation/providers/transaction_providers.dart';

class CategoryPicker extends ConsumerWidget {
  const new({
    required this.type,
    required this.selectedId,
    required this.onSelected,
    super.key,
  });

  final TransactionType type;
  final String? selectedId;

  // `ValueChanged<String>` = `void Function(String)`
  // (TS: `onSelected: (id: string) => void`).
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoriesProvider(type: type));

    return switch (categories) {
      AsyncData(:final value) => Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        // `Wrap` - elementlar sig'masa keyingi qatorga o'tadi.
        // CSS'dagi `display: flex; flex-wrap: wrap; gap: ...`.
        child: Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.md,
          children: [
            for (final category in value)
              _CategoryChip(
                category: category,
                selected: category.id == selectedId,
                onTap: () => onSelected(category.id),
              ),
          ],
        ),
      ),
      AsyncError(:final error) => Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Text("Kategoriyalarni yuklab bo'lmadi: $error"),
      ),
      _ => const Padding(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: CupertinoActivityIndicator(),
      ),
    };
  }
}

class _CategoryChip extends StatelessWidget {
  const new({
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final Category category;
  final bool selected;
  final VoidCallback onTap;

  static const double _width = 72;
  static const double _badge = 44;

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.primary.resolveFrom(context);

    // `Semantics` - ekran o'quvchi (VoiceOver/TalkBack) uchun ma'lumot.
    // HTML'dagi `role="button" aria-pressed="true"` ga o'xshaydi.
    return Semantics(
      button: true,
      selected: selected,
      label: category.name,
      // `CupertinoButton` bosilganda xiralashadi (iOS'dagi "highlight").
      child: CupertinoButton(
        padding: EdgeInsets.zero,
        minimumSize: Size.zero,
        onPressed: onTap,
        child: SizedBox(
          width: _width,
          child: Column(
            spacing: AppSpacing.xs,
            children: [
              // Tanlangan bo'lsa - atrofida brend rangidagi halqa.
              // `AnimatedContainer` - xususiyatlar o'zgarganda o'zi animatsiya
              // qiladi (CSS'dagi `transition: border 150ms`).
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.all(Radius.circular(14)),
                  border: Border.all(
                    color: selected ? primary : const Color(0x00000000),
                    width: 2,
                  ),
                ),
                // Tanlanmagan - och (tinted), tanlangan - to'q (filled):
                // tanlov rang orqali ham, halqa orqali ham ko'rinadi.
                child: AppIconBadge(
                  icon: category.icon,
                  color: category.color,
                  size: _badge,
                  style: selected
                      ? AppIconBadgeStyle.filled
                      : AppIconBadgeStyle.tinted,
                ),
              ),
              Text(
                category.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: AppTypography.caption.copyWith(
                  color: selected
                      ? primary
                      : AppColors.textPrimary.resolveFrom(context),
                  fontWeight: selected ? FontWeight.w600 : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
