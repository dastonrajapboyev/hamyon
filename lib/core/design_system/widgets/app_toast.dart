// =============================================================================
// app_toast.dart - PASTDAGI QISQA XABAR ("O'chirildi  ·  Qaytarish")
// =============================================================================
// Qaytarib bo'ladigan amaldan keyin "Ishonchingiz komilmi?" deb so'rash
// o'rniga amalni darhol bajarib, bir necha soniya "Qaytarish" imkonini
// berish - zamonaviy UX (Gmail, iOS Mail). Foydalanuvchi kamroq bosadi,
// xato qilsa esa tuzatadi.
//
// Cupertino'da tayyor snackbar yo'q, shuning uchun `Overlay` bilan
// o'zimiz chizamiz. `Overlay` - butun ilova ustidagi qatlam, React'dagi
// `createPortal(toast, document.body)` ga o'xshaydi.
//
//   showAppToast(
//     context,
//     message: "Operatsiya o'chirildi",
//     actionLabel: 'Qaytarish',
//     onAction: () => controller.restore(tx),
//   );
// =============================================================================

import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:hamyon/core/design_system/tokens/app_colors.dart';
import 'package:hamyon/core/design_system/tokens/app_spacing.dart';
import 'package:hamyon/core/design_system/tokens/app_typography.dart';

/// Bir vaqtda bitta toast: yangisi chiqsa, eskisi darhol yo'qoladi.
OverlayEntry? _current;

void showAppToast(
  BuildContext context, {
  required String message,
  String? actionLabel,
  VoidCallback? onAction,
  Duration duration = const Duration(seconds: 4),
}) {
  // `mounted` - entry hali biror Overlay'da turibdimi (ilova qayta
  // qurilgan bo'lsa, eski entry'ni olib tashlashga urinmaymiz).
  final previous = _current;
  if (previous != null && previous.mounted) previous.remove();

  // `rootOverlay: true` - sheet ichidan chaqirilsa ham toast sheet bilan
  // birga yopilib ketmasin, ilova darajasida qolsin.
  final overlay = Overlay.of(context, rootOverlay: true);

  late final OverlayEntry entry;
  void remove() {
    if (_current == entry) _current = null;
    if (entry.mounted) entry.remove();
  }

  entry = OverlayEntry(
    builder: (context) => _Toast(
      message: message,
      actionLabel: actionLabel,
      onAction: onAction,
      duration: duration,
      onDismissed: remove,
    ),
  );
  _current = entry;
  overlay.insert(entry);
}

class _Toast extends StatefulWidget {
  const new({
    required this.message,
    required this.actionLabel,
    required this.onAction,
    required this.duration,
    required this.onDismissed,
  });

  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Duration duration;
  final VoidCallback onDismissed;

  @override
  State<_Toast> createState() => _ToastState();
}

// `SingleTickerProviderStateMixin` - animatsiya uchun kadr "soati".
// CSS'dagi `transition` ni qo'lda boshqarish (Framer Motion'ning
// `animate` controller'iga o'xshaydi).
class _ToastState extends State<_Toast> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
  );
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller.forward();
    _timer = Timer(widget.duration, _hide);
  }

  @override
  void dispose() {
    // Timer va controller tozalanmasa - xotira oqishi, testda esa
    // "Timer is still pending" xatosi.
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _hide() async {
    _timer?.cancel();
    if (!mounted) return;
    await _controller.reverse();
    widget.onDismissed();
  }

  void _onAction() {
    widget.onAction?.call();
    unawaited(_hide());
  }

  @override
  Widget build(BuildContext context) {
    final actionLabel = widget.actionLabel;
    final media = MediaQuery.of(context);
    final curved = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );

    return Positioned(
      left: AppSpacing.lg,
      right: AppSpacing.lg,
      // Tab bar (50) ustida turadi, telefonning pastki "home" chizig'i ham
      // hisobga olinadi.
      bottom: media.viewPadding.bottom + 50 + AppSpacing.md,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppLayout.maxContentWidth - 2 * AppSpacing.lg,
          ),
          child: FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween(
                begin: const Offset(0, 0.4),
                end: Offset.zero,
              ).animate(curved),
              // `Semantics(liveRegion)` - ekran o'quvchi xabarni o'zi
              // o'qiydi (HTML'dagi `aria-live="polite"`).
              child: Semantics(
                liveRegion: true,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.toast.resolveFrom(context),
                    borderRadius: AppRadius.button,
                    boxShadow: const [
                      BoxShadow(
                        color: AppColors.shadow,
                        blurRadius: 24,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.only(left: AppSpacing.lg),
                    child: Row(
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSpacing.md,
                            ),
                            child: Text(
                              widget.message,
                              style: AppTypography.subheadline.copyWith(
                                color: AppColors.onAccent,
                              ),
                            ),
                          ),
                        ),
                        if (actionLabel != null)
                          CupertinoButton(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.lg,
                            ),
                            onPressed: _onAction,
                            child: Text(
                              actionLabel,
                              style: AppTypography.subheadline.copyWith(
                                color: AppColors.toastAction,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          )
                        else
                          const SizedBox(width: AppSpacing.lg),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
