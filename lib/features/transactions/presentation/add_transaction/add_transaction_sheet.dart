// =============================================================================
// add_transaction_sheet.dart - OPERATSIYA FORMASI (qo'shish va tahrirlash)
// =============================================================================
// Telefonda iOS sheet (pastdan chiqadi, pastga surib yopiladi), keng ekranda
// markazdagi oyna (`showAppSheet`). Natijani qaytaradi: saqlangan operatsiya
// ID'si yoki `null` (bekor qilindi / o'chirildi).
//
//   final id = await showAddTransactionSheet(
//     context,
//     type: TransactionType.expense,
//   );
//   await showEditTransactionSheet(context, transaction);
//
// React'da `const result = await openModal(<TransactionForm />)`
// ko'rinishidagi "promise qaytaradigan modal" pattern'iga o'xshaydi.
// Bitta forma ikki rejimda: `editing == null` - yangi, aks holda tahrirlash
// (React'da `<TransactionForm initialValues={tx} />`).
// =============================================================================

import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
// `HapticFeedback` - telefon tebranishi (web/desktop'da jim o'tib ketadi).
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hamyon/core/design_system/design_system.dart';
import 'package:hamyon/core/domain/money.dart';
import 'package:hamyon/core/formatting/amount_input.dart';
import 'package:hamyon/core/formatting/date_format.dart';
import 'package:hamyon/core/formatting/money_format.dart';
import 'package:hamyon/core/providers/core_providers.dart';
import 'package:hamyon/features/transactions/domain/entities/transaction.dart';
import 'package:hamyon/features/transactions/domain/entities/transaction_type.dart';
import 'package:hamyon/features/transactions/presentation/add_transaction/category_picker.dart';
import 'package:hamyon/features/transactions/presentation/add_transaction/transaction_draft.dart';
import 'package:hamyon/features/transactions/presentation/add_transaction/transaction_form_controller.dart';
import 'package:hamyon/features/transactions/presentation/providers/transactions_controller.dart';

/// Yangi operatsiya. Saqlansa - uning ID'si, aks holda `null`.
Future<String?> showAddTransactionSheet(
  BuildContext context, {
  required TransactionType type,
}) => _showSheet(context, initialType: type);

/// Mavjud operatsiyani tahrirlash (yoki o'chirish).
Future<String?> showEditTransactionSheet(
  BuildContext context,
  Transaction transaction,
) => _showSheet(context, initialType: transaction.type, editing: transaction);

Future<String?> _showSheet(
  BuildContext context, {
  required TransactionType initialType,
  Transaction? editing,
}) => showAppSheet<String>(
  context: context,
  // `scrollController` - sheet ichidagi ro'yxat scroll'i va "pastga surib
  // yopish" imo-ishorasi bir-biriga xalaqit bermasligi uchun (faqat
  // telefonda; desktop oynasida `null`).
  builder: (context, scrollController) => TransactionSheet(
    initialType: initialType,
    editing: editing,
    scrollController: scrollController,
  ),
);

// `ConsumerStatefulWidget` - o'z ichki holati bor + Riverpod'ni o'qiy oladi.
// Ichki holat bu yerda `TextEditingController`lar: ular yaratiladi va
// albatta `dispose` qilinishi kerak. React'dagi `useRef` + `useEffect`
// cleanup'iga o'xshaydi.
class TransactionSheet extends ConsumerStatefulWidget {
  const new({
    required this.initialType,
    this.editing,
    this.scrollController,
    super.key,
  });

  final TransactionType initialType;
  final Transaction? editing;
  final ScrollController? scrollController;

  @override
  ConsumerState<TransactionSheet> createState() => _TransactionSheetState();
}

class _TransactionSheetState extends ConsumerState<TransactionSheet> {
  // `TextEditingController` - maydon matnini boshqaradi.
  // React'dagi controlled input'ning `value` + `ref`i birga.
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  // `widget.initialType` - StatefulWidget'da prop'larga `widget.` orqali
  // murojaat qilinadi (React class component'dagi `this.props`).
  TransactionFormProvider get _form => transactionFormProvider(
    initialType: widget.initialType,
    editing: widget.editing,
  );

  bool get _isEditing => widget.editing != null;

  // `initState` - widget birinchi marta yaratilganda bir marta ishlaydi.
  // React'dagi `useEffect(() => {...}, [])` (yoki useState'ning
  // boshlang'ich qiymati). Tahrirlashda maydonlarni to'ldiramiz.
  @override
  void initState() {
    super.initState();
    final editing = widget.editing;
    if (editing != null) {
      _amountController.text = groupDigits(
        editing.amount.minorUnits ~/ Money.minorPerMajor,
      );
      _noteController.text = editing.note ?? '';
    }
  }

  @override
  void dispose() {
    // Xotira oqib ketmasin (memory leak). React'dagi cleanup funksiyasi.
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    try {
      final id = await ref.read(_form.notifier).submit();
      // Muvaffaqiyat "his qilinsin": yengil tebranish (iOS odati).
      // Natijasini KUTMAYMIZ: tebranish platformaga xabar, unga javob
      // kelmasligi mumkin (testda kelmaydi) - forma osilib qolmasin.
      unawaited(HapticFeedback.lightImpact());
      // `await`dan keyin widget hali ekrandami? (`mounted` - State'ning
      // o'z xususiyati; context.mounted bilan bir xil ma'no).
      if (!mounted) return;
      Navigator.of(context).pop(id);
    } on Object catch (error) {
      if (!mounted) return;
      await showCupertinoDialog<void>(
        context: context,
        builder: (context) => CupertinoAlertDialog(
          title: const Text("Saqlab bo'lmadi"),
          content: Text('$error'),
          actions: [
            CupertinoDialogAction(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  /// Klaviaturadagi "Tayyor"/Enter: forma to'liq bo'lsa - saqlash.
  /// Desktop'da sichqonchaga qo'l cho'zmasdan ishlash uchun.
  void _submitIfReady() {
    final canSubmit = ref.read(_form).canSubmit;
    final isSaving = ref.read(transactionsControllerProvider).isLoading;
    // `unawaited` - natijani kutmaymiz (onSubmitted void kutadi), lekin
    // bu ataylab ekanini linter va o'quvchiga aytamiz.
    if (canSubmit && !isSaving) unawaited(_submit());
  }

  Future<void> _delete() async {
    final editing = widget.editing;
    if (editing == null) return;

    // Qaytarib bo'lmaydigan amal - avval so'raymiz. iOS'da buning uchun
    // pastdan chiqadigan "action sheet" ishlatiladi.
    final confirmed = await showCupertinoModalPopup<bool>(
      context: context,
      builder: (context) => _NarrowPopup(
        child: CupertinoActionSheet(
          title: const Text("Operatsiya o'chirilsinmi?"),
          message: const Text("Bu amalni ortga qaytarib bo'lmaydi."),
          actions: [
            CupertinoActionSheetAction(
              isDestructiveAction: true,
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text("O'chirish"),
            ),
          ],
          cancelButton: CupertinoActionSheetAction(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Bekor qilish'),
          ),
        ),
      ),
    );
    if (confirmed != true || !mounted) return;

    await ref.read(transactionsControllerProvider.notifier).delete(editing.id);
    unawaited(HapticFeedback.mediumImpact());
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _pickDate(DateTime current) {
    final now = ref.read(clockProvider)();
    // `showCupertinoModalPopup` - pastdan chiqadigan kichik panel
    // (iOS'dagi g'ildirakli sana tanlagich uchun standart joy).
    return showCupertinoModalPopup<void>(
      context: context,
      builder: (context) => _NarrowPopup(
        child: ClipRRect(
          borderRadius: AppRadius.sheetTop,
          child: ColoredBox(
            color: AppColors.surface.resolveFrom(context),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Yuqorida "Tayyor": g'ildirak aylantirilgach, qayerni
                  // bosib yopishni izlab o'tirmaslik uchun.
                  Align(
                    alignment: Alignment.centerRight,
                    child: CupertinoButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text(
                        'Tayyor',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 216,
                    child: CupertinoDatePicker(
                      mode: CupertinoDatePickerMode.date,
                      initialDateTime: current,
                      // Kelajakdagi sanani tanlab bo'lmaydi.
                      maximumDate: now,
                      onDateTimeChanged: ref.read(_form.notifier).setDate,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(_form);
    final isSaving = ref.watch(transactionsControllerProvider).isLoading;
    final today = ref.watch(clockProvider)();
    final amountError = draft.amountError;

    return CupertinoPageScaffold(
      backgroundColor: AppColors.background.resolveFrom(context),
      navigationBar: CupertinoNavigationBar(
        automaticallyImplyLeading: false,
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: isSaving ? null : () => Navigator.of(context).pop(),
          child: const Text('Bekor qilish'),
        ),
        // Record bo'yicha `switch`: ikki qiymatni birga tekshiramiz.
        middle: Text(switch ((_isEditing, draft.type)) {
          (true, _) => 'Tahrirlash',
          (false, TransactionType.expense) => 'Yangi xarajat',
          (false, TransactionType.income) => 'Yangi daromad',
        }),
        trailing: isSaving
            ? const CupertinoActivityIndicator()
            : CupertinoButton(
                padding: EdgeInsets.zero,
                // Forma to'liq bo'lmaguncha tugma o'chiq (iOS odati).
                onPressed: draft.canSubmit ? _submit : null,
                child: const Text(
                  'Saqlash',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
      ),
      child: ListView(
        controller: widget.scrollController,
        // ⚠️ `padding` ATAYLAB berilmagan. Xira nav bar ostidan kontent
        // o'tishi uchun CupertinoPageScaffold yuqori joyni (nav bar
        // balandligi) `MediaQuery.padding` orqali bildiradi va ListView uni
        // faqat `padding: null` bo'lsa o'zi qo'shadi. `padding` yozilsa,
        // birinchi element nav bar ORTIDA yashirinib qoladi. Bu yerdagi
        // `context` scaffold'dan yuqorida, unda padding hali 0, shuning
        // uchun `MediaQuery.paddingOf(context)` ham yordam bermaydi.
        // (8-darsda widget testi aynan shu xatoni ushladi.)
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenHorizontal,
              AppSpacing.lg,
              AppSpacing.screenHorizontal,
              0,
            ),
            // iOS segmented control. `<TransactionType>` - generic: qiymatlar
            // enum, String emas (xato yozib bo'lmaydi).
            child: CupertinoSlidingSegmentedControl<TransactionType>(
              groupValue: draft.type,
              children: const {
                TransactionType.expense: Text('Xarajat'),
                TransactionType.income: Text('Daromad'),
              },
              onValueChanged: (type) {
                if (type != null) ref.read(_form.notifier).setType(type);
              },
            ),
          ),
          _AmountField(
            controller: _amountController,
            error: amountError,
            // Tahrirlashda klaviatura o'zi chiqmasin: odatda kategoriya yoki
            // sanani tuzatish uchun ochiladi.
            autofocus: !_isEditing,
            onSubmitted: _submitIfReady,
            onChanged: (text) =>
                ref.read(_form.notifier).setAmount(parseAmount(text)),
          ),
          AppSection(
            header: 'Kategoriya',
            children: [
              CategoryPicker(
                type: draft.type,
                selectedId: draft.categoryId,
                onSelected: ref.read(_form.notifier).setCategory,
              ),
            ],
          ),
          AppSection(
            children: [
              CupertinoListTile(
                leading: const Icon(CupertinoIcons.calendar),
                title: const Text('Sana'),
                additionalInfo: Text(
                  formatDayLabel(draft.occurredAt, today: today),
                ),
                trailing: const CupertinoListTileChevron(),
                onTap: () => _pickDate(draft.occurredAt),
              ),
              CupertinoListTile(
                leading: const Icon(CupertinoIcons.text_bubble),
                title: CupertinoTextField(
                  controller: _noteController,
                  placeholder: 'Izoh (ixtiyoriy)',
                  maxLength: maxNoteLength,
                  // Ro'yxat qatori ichida ramkasiz maydon (iOS Settings kabi).
                  decoration: null,
                  padding: EdgeInsets.zero,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.done,
                  onChanged: ref.read(_form.notifier).setNote,
                  onSubmitted: (_) => _submitIfReady(),
                ),
              ),
            ],
          ),
          if (_isEditing)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenHorizontal,
                AppSpacing.lg,
                AppSpacing.screenHorizontal,
                0,
              ),
              child: AppButton(
                label: "O'chirish",
                icon: CupertinoIcons.trash,
                variant: AppButtonVariant.destructive,
                expand: true,
                onPressed: isSaving ? null : _delete,
              ),
            ),
          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
    );
  }
}

class _AmountField extends StatelessWidget {
  const new({
    required this.controller,
    required this.error,
    required this.onChanged,
    required this.onSubmitted,
    this.autofocus = true,
  });

  final TextEditingController controller;
  final String? error;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmitted;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final error = this.error;
    final secondary = AppColors.textSecondary.resolveFrom(context);

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenHorizontal,
        vertical: AppSpacing.xl,
      ),
      child: Column(
        spacing: AppSpacing.xs,
        children: [
          CupertinoTextField(
            controller: controller,
            // Sheet ochilishi bilan klaviatura chiqadi: asosiy harakat - summa.
            autofocus: autofocus,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => onSubmitted(),
            // Har bir o'zgarishda formatter ishlaydi: faqat raqam + guruhlash.
            inputFormatters: [AmountInputFormatter()],
            textAlign: TextAlign.center,
            style: AppTypography.amount,
            placeholder: '0',
            placeholderStyle: AppTypography.amount.copyWith(color: secondary),
            suffix: Padding(
              padding: const EdgeInsets.only(right: AppSpacing.sm),
              child: Text(
                "so'm",
                style: AppTypography.title2.copyWith(color: secondary),
              ),
            ),
            decoration: null,
            onChanged: onChanged,
          ),
          if (error != null)
            Text(
              error,
              style: AppTypography.footnote.copyWith(
                color: AppColors.expense.resolveFrom(context),
              ),
            ),
        ],
      ),
    );
  }
}

/// Pastdan chiqadigan kichik panellar (sana, tasdiqlash) keng ekranda
/// butun oyna bo'ylab cho'zilmasin: markazda, forma kengligida turadi.
class _NarrowPopup extends StatelessWidget {
  const new({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppLayout.dialogMaxWidth),
        child: child,
      ),
    );
  }
}
